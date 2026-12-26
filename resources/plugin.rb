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

property :group, String
property :prefix, String
property :update_plugin, [true, false], default: true

action :install do
  raise Chef::Exceptions::ValidationFailed, 'git_url is required to install a plugin' unless new_resource.git_url

  plugin_path = plugin_directory
  directory plugin_path do
    owner new_resource.user
    group new_resource.group
  end

  git "Install #{new_resource.name} plugin" do
    checkout_branch 'deploy'
    destination plugin_path
    repository  new_resource.git_url
    reference   new_resource.git_ref
    user        new_resource.user
    group       new_resource.group
    action      new_resource.update_plugin ? :sync : :checkout
    environment(new_resource.environment)
  end
end

action :remove do
  directory plugin_directory do
    recursive true
    action :delete
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers

  def plugin_directory
    name = new_resource.name
    if name.empty? || name.include?('/') || %w(. ..).include?(name)
      raise Chef::Exceptions::ValidationFailed, 'Expected a single plugin directory name'
    end

    ::File.join(new_resource.prefix || root_path, 'plugins', name)
  end
end
