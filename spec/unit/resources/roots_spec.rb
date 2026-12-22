# frozen_string_literal: true

require 'spec_helper'

describe 'isolated pyenv installations' do
  platform 'ubuntu', '22.04'
  step_into :pyenv_install, :pyenv_script, :pyenv_global, :pyenv_plugin

  context 'with shell setup disabled' do
    recipe { pyenv_install('system') { manage_profile false } }

    it 'installs pyenv without changing the profile' do
      expect(chef_run).to checkout_git('/usr/local/pyenv')
      expect(chef_run).not_to create_template('/etc/profile.d/pyenv.sh')
      expect(chef_run).not_to create_file('/etc/pyenv/system')
    end
  end

  context 'with two users' do
    recipe do
      %w(alice bob).each do |account|
        pyenv_install "install #{account}" do
          prefix_type 'user'
          user account
          prefix "/srv/#{account}"
        end
      end

      pyenv_script 'check bob' do
        user 'bob'
        code 'python -V'
      end
      pyenv_plugin 'extension' do
        user 'alice'
        git_url 'https://example.org/plugin.git'
      end
    end

    before do
      allow(File).to receive(:expand_path).and_call_original
      allow(File).to receive(:expand_path).with('~bob').and_return('/home/bob')
    end

    it 'keeps user profiles and nested commands separate' do
      expect(chef_run).to create_file('/etc/pyenv/user-alice').with(content: "/srv/alice\n")
      expect(chef_run).to create_file('/etc/pyenv/user-bob').with(content: "/srv/bob\n")
      expect(chef_run.execute('check bob').environment['PYENV_ROOT']).to eq('/srv/bob')
      expect(chef_run).to sync_git('Install extension plugin').with(destination: '/srv/alice/plugins/extension')
      expect(chef_run).not_to run_ruby_block('Add pyenv to PATH')
    end
  end

  context 'with a custom global prefix' do
    recipe do
      pyenv_install 'system'
      pyenv_global '3.12.16' do
        prefix '/srv/other'
      end
    end

    it 'uses the requested root in the script' do
      expect(chef_run.execute('globals').environment['PYENV_ROOT']).to eq('/srv/other')
      expect(chef_run.execute('globals').command).to include('PYENV_ROOT="/srv/other"')
    end

    it 'checks the requested prefix when deciding whether to update' do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('/srv/other/version').and_return(true)
      allow(IO).to receive(:read).and_call_original
      allow(IO).to receive(:read).with('/srv/other/version').and_return("3.12.16\n")
      expect(chef_run).not_to run_pyenv_script('globals')
    end
  end
end
