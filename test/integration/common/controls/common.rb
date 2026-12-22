profile_user = input('pyenv_profile_user', value: 'root')

control 'Path' do
  impact 1
  title 'pyenv should be on the path'
  desc 'pyenv bin and shims should be on the path'

  describe bash("sudo -H -u #{profile_user} bash -c 'source /etc/profile.d/pyenv.sh && echo $PATH'") do
    its('stdout') { should match /shims/ }
  end
end

control 'Shims' do
  impact 1
  title 'Pyenv shims should contain the correct Python'
  desc 'When pyen shims is run we should have the correct version of Python shimmed'
  describe bash("sudo -H -u #{profile_user} bash -c 'source /etc/profile.d/pyenv.sh && pyenv shims'") do
    its('stdout') { should match /shims/ }
    its('stdout') { should match %r{shims/python3\.\d+} }
  end
end
