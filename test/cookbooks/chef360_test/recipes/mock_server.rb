# frozen_string_literal: true

# Starts the mock Chef 360 API on 127.0.0.1 and writes the node GUID file the
# mapping resource reads. Every resource here is idempotent so a second converge
# reports 0 updated resources.

require 'socket'
require 'json'

cfg = node['chef360_test']
dir = cfg['dir']
port = cfg['api_port']
server = "#{dir}/mock_server.rb"
ruby = RbConfig.ruby

port_open = lambda do
  Socket.tcp('127.0.0.1', port, connect_timeout: 1) { true }
rescue StandardError
  false
end

directory dir do
  recursive true
end

cookbook_file server do
  source 'mock_server.rb'
end

file "#{dir}/node_guid" do
  content "#{cfg['node_id']}\n"
end

# Pre-existing server-side state used by the put and remove suites.
file "#{dir}/seed.json" do
  content JSON.pretty_generate(
    'chef360_put' => [{ 'name' => 'obsolete', 'value' => 'old' }],
    'chef360_remove' => [{ 'name' => 'stale', 'value' => 'old' }]
  )
end

service_args = [server, dir, port, cfg['node_id'], cfg['access_key'], cfg['secret_key']]

if platform?('windows')
  # Detached background process; skipped once the port answers.
  powershell_script 'start chef360 mock api' do
    code <<~PS
      $procArgs = @(#{service_args.map { |a| "'#{a}'" }.join(', ')})
      Start-Process -FilePath '#{ruby}' -ArgumentList $procArgs -WindowStyle Hidden
    PS
    not_if { port_open.call }
  end
elsif platform?('mac_os_x')
  # Local-only fallback (no systemd on macOS): detached background process.
  ruby_block 'start chef360 mock api' do
    block do
      log = ::File.join(dir, 'mock_server.log')
      pid = Process.spawn(*service_args.map(&:to_s).unshift(ruby), %i(out err) => [log, 'a'], pgroup: true)
      Process.detach(pid)
    end
    not_if { port_open.call }
  end
else
  systemd_unit 'chef360-mock-api.service' do
    content(
      Unit: { Description: 'Mock Chef 360 Node Management API (test fixture)' },
      Service: {
        ExecStart: ([ruby] + service_args).join(' '),
        Restart: 'on-failure',
      },
      Install: { WantedBy: 'multi-user.target' }
    )
    action [:create, :enable, :start]
  end
end

ruby_block 'wait for chef360 mock api' do
  block do
    30.times do
      break if port_open.call

      sleep 1
    end
    raise "mock API did not start on 127.0.0.1:#{port}" unless port_open.call
  end
  not_if { port_open.call }
end
