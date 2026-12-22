# frozen_string_literal: true

class PyEnv
  module Cookbook
    module ScriptHelpers
      require 'chef/mixin/shell_out'

      include Chef::Mixin::ShellOut
      def root_path(account = nil)
        roots = node.run_state.dig('sous-chefs', 'pyenv', 'root_path') || {}
        users = roots.fetch('users', {})
        account ||= new_resource.user if respond_to?(:new_resource)
        return users[account] if users.key?(account)
        return roots['prefix'] if roots['prefix']
        return users.values.first if account.nil? && users.size == 1

        raise Chef::Exceptions::ValidationFailed, 'Declare pyenv_install before using other pyenv resources and select a matching user'
      end

      def script_root
        new_resource.prefix || root_path
      end

      def script_code
        script = []
        script << %(export PYENV_ROOT="#{script_root}")
        script << %(export PATH="${PYENV_ROOT}/bin:${PYENV_ROOT}/shims:$PATH")
        script << %{eval "$(pyenv init -)"}
        if new_resource.pyenv_version
          script << %(export PYENV_VERSION="#{new_resource.pyenv_version}")
        end
        script << new_resource.code
        script.join("\n").concat("\n")
      end

      def script_environment
        script_env = { 'PYENV_ROOT' => script_root }
        script_env.merge!(new_resource.environment) if new_resource.environment

        if new_resource.path
          script_env['PATH'] = "#{new_resource.path.join(':')}:#{ENV['PATH']}"
        end

        if new_resource.user
          script_env['USER'] = new_resource.user
          script_env['HOME'] = ::File.expand_path("~#{new_resource.user}")
        end

        script_env
      end

      def pip_executable
        new_resource.virtualenv ? "#{new_resource.virtualenv}/bin/pip" : 'pip'
      end

      def pip_command(*arguments)
        shell_out(pip_executable, *arguments,
                  environment: {
                    'PYENV_ROOT' => root_path,
                    'PATH' => "#{root_path}/bin:#{root_path}/shims:#{ENV['PATH']}",
                  },
                  user: new_resource.user)
      end

      def pyenv_prerequisites
        value_for_platform_family(
        'debian' => %w(make libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm libncurses-dev xz-utils tk-dev libffi-dev liblzma-dev git tar gzip patch),
        %w(rhel fedora amazon) => %w(git zlib-devel bzip2 bzip2-devel readline-devel sqlite sqlite-devel openssl-devel xz xz-devel libffi-devel findutils tar gzip patch),
        'suse' => %w(git git-core bzip2 libbz2-devel libopenssl-devel readline-devel sqlite3 sqlite3-devel xz xz-devel tar gzip patch) << value_for_platform(
          'opensuseleap' => { '>= 16.0' => 'zlib-ng-compat-devel', 'default' => 'zlib-devel' },
          'default' => 'zlib-devel'
        ),
        'mac_os_x' => %w(git readline xz)
      )
      end
    end
  end
end
