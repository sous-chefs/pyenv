# frozen_string_literal: true

require 'shellwords'
require 'json'

provides :pyenv_pip
unified_mode true

property :package_name,
          String,
          name_property: true

property :virtualenv,
          String

property :version,
          String

property :user,
          String

property :umask,
          [String, Integer]

property :options,
          String

property :requirement,
          [true, false],
          default: false

property :editable,
          [true, false],
          default: false

action :install do
  install_package
end

action :upgrade do
  install_package(upgrade: true)
end

action :uninstall do
  uninstall_mode = '--requirement' if new_resource.requirement

  pip_args = ['uninstall', '--yes', *Shellwords.split(new_resource.options.to_s), uninstall_mode, new_resource.package_name].compact

  # without virtualenv, uninstall package with system's pip
  command = Shellwords.join([pip_executable, *pip_args])

  pyenv_script new_resource.package_name do
    code command
    user new_resource.user
    umask new_resource.umask
    only_if { new_resource.requirement || !get_current_version.nil? }
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers

  def install_package(upgrade: false)
    args = ['install']
    args << '--upgrade' if upgrade
    args.concat(Shellwords.split(new_resource.options.to_s))
    if new_resource.requirement
      args.push('--requirement', new_resource.package_name)
    elsif new_resource.editable
      args.push('--editable', new_resource.package_name)
    elsif new_resource.version
      args << "#{new_resource.package_name}==#{new_resource.version}"
    else
      args << new_resource.package_name
    end

    command = Shellwords.join([pip_executable, *args])
    pyenv_script new_resource.package_name do
      code command
      user new_resource.user
      umask new_resource.umask
      only_if { require_install?(args, upgrade) }
    end
  end

  def require_install?(args, upgrade)
    return true if new_resource.editable && !new_resource.requirement
    return pending_changes?(args) if new_resource.requirement || (upgrade && !new_resource.version)

    current = get_current_version
    current.nil? || (new_resource.version && current != new_resource.version)
  end

  # Ask pip to resolve requirements, constraints and environment markers.
  # Older pip versions lack --report. Keep the original install in that case.
  def pending_changes?(args)
    result = pip_command(*args, '--dry-run', '--quiet', '--report', '-')
    return true unless result.exitstatus == 0

    JSON.parse(result.stdout)['install'] != []
  rescue JSON::ParserError
    true
  end

  def get_current_version
    current_version = nil
    show = pip_command('show', new_resource.package_name).stdout
    show.split(/\n+/).each do |line|
      current_version = line.split(/\s+/)[1] if line.start_with?('Version:')
    end
    Chef::Log.debug("current_version: #{new_resource.package_name} #{current_version}")
    unless current_version
      Chef::Log.debug("not installed: #{new_resource.package_name}")
    end
    current_version
  end
end
