# frozen_string_literal: true

require 'shellwords'

provides :pyenv_local
unified_mode true

property :python_version,
          [String, Array],
          callbacks: { 'must contain versions' => proc { |v| Array(v).any? && Array(v).all? { |s| s.is_a?(String) && !s.strip.empty? } } },
          name_property: true
property :path,
          String,
          required: true

property :user,
          String

action :create do
  pyenv_script 'local' do
    code Shellwords.join(['pyenv', 'local', *local_versions])
    cwd new_resource.path
    user new_resource.user if new_resource.user
    action :run
    not_if { current_local_version_correct? }
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers

  def local_versions
    Array(new_resource.python_version).flat_map(&:split)
  end

  def current_local_version_correct?
    current_local_version == local_versions
  end

  def current_local_version
    version_file = ::File.join(new_resource.path, '.python-version')

    ::File.exist?(version_file) && ::IO.read(version_file).split
  end
end
