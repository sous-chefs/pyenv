# frozen_string_literal: true

provides :pyenv_global
unified_mode true
include PyEnv::Cookbook::ScriptHelpers

property :pyenv_version,
          String,
          name_property: true

property :user,
          String

property :prefix,
          String,
          default: lazy { root_path(user) }

action :create do
  pyenv_script 'globals' do
    code "pyenv global #{new_resource.pyenv_version}"
    prefix new_resource.prefix
    user new_resource.user
    action :run
    not_if { current_global_version_correct? }
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers

  def current_global_version_correct?
    current_global_version == new_resource.pyenv_version
  end

  def current_global_version
    version_file = ::File.join(new_resource.prefix, 'version')

    ::File.exist?(version_file) && ::IO.read(version_file).chomp
  end
end
