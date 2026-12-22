# frozen_string_literal: true

provides :pyenv_plugin
unified_mode true

property :git_url,
          String

property :git_ref,
          String,
          default: 'master'

property :environment,
          Hash

property :user,
         String

# https://github.com/pyenv/pyenv/wiki/Plugins
action :install do
  raise Chef::Exceptions::ValidationFailed, 'git_url is required to install a plugin' unless new_resource.git_url

  git "Install #{new_resource.name} plugin" do
    checkout_branch 'deploy'
    destination ::File.join(root_path, 'plugins', new_resource.name)
    repository  new_resource.git_url
    reference   new_resource.git_ref
    user        new_resource.user
    action      :sync
    environment(new_resource.environment)
  end
end

action :remove do
  name = new_resource.name
  if name.empty? || name.include?('/') || %w(. ..).include?(name)
    raise Chef::Exceptions::ValidationFailed, 'Expected a single plugin directory name'
  end

  directory ::File.join(root_path, 'plugins', name) do
    recursive true
    action :delete
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers
end
