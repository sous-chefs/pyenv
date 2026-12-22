# frozen_string_literal: true

provides :pyenv_install
unified_mode true

property :prefix_type,
          String,
          equal_to: %w( user system ),
          name_property: true,
          description: 'Whether to install pyenv to a user or system directory.'

property :user,
          String,
          default: 'root',
          description: 'User directory to install pyenv to.'

property :group,
          String,
          default: lazy { user },
          description: 'Group for the pyenv directories and files.'

property :git_url,
          String,
          default: 'https://github.com/pyenv/pyenv.git'

property :git_ref,
          String,
          default: 'master'

property :home_dir,
          String,
          default: lazy { ::File.expand_path("~#{user}") }

property :prefix,
          String,
          default: lazy {
            if prefix_type == 'user'
              ::File.join(home_dir, '.pyenv')
            else
              '/usr/local/pyenv'
            end
          },
          description: 'Path to install pyenv to'

property :environment,
          Hash

property :update_pyenv,
          [true, false],
          default: false

property :manage_profile, [true, false], default: true

action :install do
  node.run_state['sous-chefs'] ||= {}
  node.run_state['sous-chefs']['pyenv'] ||= {}
  node.run_state['sous-chefs']['pyenv']['root_path'] ||= {}
  roots = node.run_state['sous-chefs']['pyenv']['root_path']
  if new_resource.prefix_type == 'user'
    roots['users'] ||= {}
    roots['users'][new_resource.user] = new_resource.prefix
  else
    roots['prefix'] = new_resource.prefix
  end

  build_essential 'build packages'
  package pyenv_prerequisites do
    flush_cache [:before] if platform_family?('fedora')
  end

  if new_resource.manage_profile
    %w(/etc/pyenv /etc/profile.d).each do |path|
      directory path do
        owner 'root'
        mode '0755'
      end
    end

    profile = new_resource.prefix_type == 'user' ? "user-#{new_resource.user}" : 'system'
    file "/etc/pyenv/#{profile}" do
      owner 'root'
      mode '0644'
      content "#{new_resource.prefix}\n"
    end

    template '/etc/profile.d/pyenv.sh' do
      cookbook 'pyenv'
      source 'pyenv.sh'
      owner 'root'
      mode '0755'
    end
  end

  directory new_resource.prefix do
    owner new_resource.user
    group new_resource.group
    mode '0755'
    recursive true
  end

  git new_resource.prefix do
    repository new_resource.git_url
    revision   new_resource.git_ref
    user       new_resource.user
    group      new_resource.group
    depth      1
    action     new_resource.update_pyenv ? :sync : :checkout
    environment(new_resource.environment)
  end

  %w(plugins shims versions).each do |dir|
    directory "#{new_resource.prefix}/#{dir}" do
      owner new_resource.user
      group new_resource.group
      mode '0755'
    end
  end
end

action_class do
  include PyEnv::Cookbook::ScriptHelpers
end
