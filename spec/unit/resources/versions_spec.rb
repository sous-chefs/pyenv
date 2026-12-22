# frozen_string_literal: true

require 'spec_helper'

describe 'pyenv interpreter lifecycle' do
  platform 'ubuntu', '22.04'
  step_into :pyenv_python, :pyenv_local, :pyenv_plugin

  stubs_for_resource do |r|
    r.node.run_state['sous-chefs'] = { 'pyenv' => { 'root_path' => { 'prefix' => '/srv/pyenv' } } }
  end

  before do
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with('/srv/project/.python-version').and_return(versions)
    allow(File).to receive(:directory?).and_call_original
    allow(File).to receive(:directory?).with('/srv/pyenv/versions/3.12.16').and_return(true)
  end

  let(:versions) { "# project\n3.12.16\n3.13.1\n3.13.1\nsystem\n" }

  context 'installing from a project file' do
    recipe do
      pyenv_python 'project' do
        version_file '/srv/project/.python-version'
        timeout 3600
      end
    end

    it 'builds only missing interpreters with the specified timeout' do
      expect(chef_run).to run_pyenv_script('pyenv install  3.13.1').with(timeout: 3600)
      expect(chef_run).not_to run_pyenv_script('pyenv install  3.12.16')
      expect(chef_run).not_to run_pyenv_script('pyenv install  system')
    end

    context 'with an invalid path' do
      let(:versions) { '../bad' }
      it { expect { chef_run }.to raise_error(Chef::Exceptions::ValidationFailed, /version/) }
    end
  end

  context 'uninstalling from a project file' do
    recipe do
      pyenv_python 'project' do
        version_file '/srv/project/.python-version'
        action :uninstall
      end
    end

    it 'removes only existing interpreters' do
      expect(chef_run).to run_pyenv_script('pyenv uninstall -f 3.12.16')
      expect(chef_run).not_to run_pyenv_script('pyenv uninstall -f 3.13.1')
    end
  end

  context 'managing multiple local versions' do
    recipe do
      pyenv_local 'project' do
        python_version %w(3.12.16 3.13.1)
        path '/srv/project'
      end
    end

    it 'sets all versions in priority order' do
      expect(chef_run).to run_pyenv_script('local').with(code: 'pyenv local 3.12.16 3.13.1')
    end

    it 'skips matching versions on the next converge' do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('/srv/project/.python-version').and_return(true)
      allow(IO).to receive(:read).and_call_original
      allow(IO).to receive(:read).with('/srv/project/.python-version').and_return("3.12.16\n3.13.1\n")
      expect(chef_run).not_to run_pyenv_script('local')
    end
  end

  context 'removing a plugin' do
    recipe { pyenv_plugin('virtualenv') { action :remove } }
    it { is_expected.to delete_directory('/srv/pyenv/plugins/virtualenv').with(recursive: true) }
  end

  context 'rejecting non-plugin paths' do
    recipe { pyenv_plugin('..') { action :remove } }
    it { expect { chef_run }.to raise_error(Chef::Exceptions::ValidationFailed, /plugin/) }
  end
end
