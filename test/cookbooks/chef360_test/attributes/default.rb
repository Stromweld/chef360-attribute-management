# frozen_string_literal: true

# Everything below is fake test data. The mock API accepts exactly these
# credentials, so no real Chef 360 key is ever needed.
default['chef360_test']['dir'] = platform?('windows') ? 'C:/chef360-mock' : '/var/lib/chef360-mock'
default['chef360_test']['api_port'] = 18080
default['chef360_test']['node_id'] = 'c0ffee00-0000-4000-8000-000000000360'
default['chef360_test']['access_key'] = 'test-access-key'
default['chef360_test']['secret_key'] = 'test-secret-key'

# Values mapped by the map/put suites. Deliberately not all strings so the
# resource's stringification is exercised.
default['chef360_test']['environment'] = 'ci'
default['chef360_test']['service_port'] = 8080
default['chef360_test']['tags'] = %w(alpha beta)
