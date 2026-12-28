# frozen_string_literal: true

include_recipe 'chef360_test::mock_server'

cfg = node['chef360_test']

# 'chef360_remove' is seeded server-side by the mock API (see mock_server.rb).
mapping 'chef360_remove' do
  api_url "http://127.0.0.1:#{cfg['api_port']}"
  access_key cfg['access_key']
  secret_key cfg['secret_key']
  node_guid_path "#{cfg['dir']}/node_guid"
  action :remove
end
