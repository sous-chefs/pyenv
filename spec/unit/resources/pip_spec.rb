# frozen_string_literal: true

require 'spec_helper'
require 'ostruct'
require 'shellwords'

describe 'pyenv_pip resolution' do
  platform 'ubuntu', '22.04'
  step_into :pyenv_pip
  let(:plan) { '{"install":[]}' }
  let(:status) { 0 }
  let(:calls) { [] }

  stubs_for_resource do |r|
    r.node.run_state['sous-chefs'] = { 'pyenv' => { 'root_path' => { 'prefix' => '/srv/python' } } }
  end

  stubs_for_provider do |p|
    next unless p.new_resource.resource_name == :pyenv_pip

    allow(p).to receive(:shell_out) do |*args|
      calls << args
      OpenStruct.new(stdout: plan, exitstatus: status)
    end
  end

  context 'when upgrading an unpinned package' do
    recipe { pyenv_pip('requests') { action :upgrade } }

    it 'skips an already current package' do
      expect(chef_run).not_to run_pyenv_script('requests')
      expect(calls.first).to include('install', '--upgrade', '--dry-run', 'requests')
    end

    context 'with a newer candidate' do
      let(:plan) { '{"install":[{"metadata":{"version":"2.32.3"}}]}' }
      it { is_expected.to run_pyenv_script('requests').with(code: 'pip install --upgrade requests') }
    end

    context 'with an older pip without report support' do
      let(:status) { 2 }
      it { is_expected.to run_pyenv_script('requests') }
    end
  end

  context 'with satisfied requirements' do
    recipe { pyenv_pip('requirements.txt') { requirement true } }
    it { is_expected.not_to run_pyenv_script('requirements.txt') }
  end

  context 'with requirements upgrades' do
    let(:plan) { '{"install":[{}]}' }
    recipe do
      pyenv_pip '/tmp/project requirements.txt' do
        requirement true
        virtualenv '/srv/env'
        action :upgrade
      end
    end

    it 'uses the same target and virtual environment to plan and upgrade' do
      args = ['/srv/env/bin/pip', 'install', '--upgrade', '--requirement', '/tmp/project requirements.txt']
      expect(chef_run).to run_pyenv_script(args.last).with(code: Shellwords.join(args))
      expect(calls.first.take(args.length)).to eq(args)
    end
  end

  context 'when upgrading an editable project' do
    recipe do
      pyenv_pip('/tmp/project') do
        editable true
        action :upgrade
      end
    end
    it { is_expected.to run_pyenv_script('/tmp/project').with(code: 'pip install --upgrade --editable /tmp/project') }
  end
end
