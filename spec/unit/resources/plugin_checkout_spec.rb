# frozen_string_literal: true

require 'spec_helper'

describe 'plugin checkout management' do
  platform 'ubuntu', '22.04'
  step_into :pyenv_plugin

  context 'installing into a private root' do
    recipe do
      pyenv_plugin 'virtualenv' do
        git_url 'https://github.com/pyenv/pyenv-virtualenv'
        prefix '/srv/private'
        user 'alice'
        group 'developers'
        update_plugin false
      end
    end

    it 'prepares the checkout as its owner before Git initialises it' do
      path = '/srv/private/plugins/virtualenv'
      expect(chef_run).to create_directory(path).with(owner: 'alice', group: 'developers')
      expect(chef_run).to checkout_git('Install virtualenv plugin').with(destination: path, user: 'alice', group: 'developers')
      resources = chef_run.resource_collection.to_a
      expect(resources.index(chef_run.directory(path))).to be < resources.index(chef_run.git('Install virtualenv plugin'))
    end
  end

  context 'removing from an explicit root' do
    recipe do
      pyenv_plugin 'extension' do
        prefix '/srv/private'
        action :remove
      end
    end
    it { is_expected.to delete_directory('/srv/private/plugins/extension') }
  end

  context 'installing an invalid plugin path' do
    recipe { pyenv_plugin('../extension') { git_url 'https://example.org/extension' } }
    it { expect { chef_run }.to raise_error(Chef::Exceptions::ValidationFailed, /plugin directory/) }
  end
end
