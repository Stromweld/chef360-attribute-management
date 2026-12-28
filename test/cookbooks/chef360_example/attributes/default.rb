# frozen_string_literal: true

# Placeholders only. Supply real values from an encrypted source (Chef Vault,
# a secrets manager, or policy-group attributes), never from source control.
default['access_key'] = '<enter_your_access_key_from_chef_360>'
default['secret_key'] = '<enter_your_secret_key_from_chef_360>'
default['api_url'] = '<enter_your_chef_360_url>'
