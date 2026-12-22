# frozen_string_literal: true

provides :pyenv_python
unified_mode true

property :version,
          String,
          name_property: true

property :version_file,
          String

property :user,
          String

property :environment,
          Hash

property :verbose,
          [true, false],
          default: false

property :timeout, Integer

action :install do
  versions.each do |version|
    command = %(pyenv install #{verbose} #{version})
    pyenv_script command do
      code command
      user new_resource.user
      environment new_resource.environment
      timeout new_resource.timeout if new_resource.timeout
      live_stream new_resource.verbose
      not_if { python_installed?(version) }
    end
  end
end

action :uninstall do
  versions.each do |version|
    command = %(pyenv uninstall -f #{version})
    pyenv_script command do
      code command
      user new_resource.user
      environment new_resource.environment
      live_stream new_resource.verbose
      only_if { python_installed?(version) }
    end
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers

  def versions
    return [new_resource.version] unless new_resource.version_file

    entries = ::File.read(new_resource.version_file).lines.flat_map { |line| line.split('#', 2).first.to_s.split }.uniq
    unless entries.any? && entries.all? { |entry| entry.match?(/\A[[:alnum:]][[:alnum:].+_-]*\z/) }
      raise Chef::Exceptions::ValidationFailed, "Invalid Python version file #{new_resource.version_file}"
    end
    entries - ['system']
  end

  def python_installed?(version)
    ::File.directory?(::File.join(root_path, 'versions', version))
  end

  def verbose
    '-v' if new_resource.verbose
  end
end
