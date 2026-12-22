# Install Python system wide
# and make it the global default

version = platform_family?('fedora') && node['platform_version'].to_i >= 45 ? '3.15.2' : '3.12.16'
local_folder = '/opt/pyenv_test'

directory local_folder

pyenv_install 'system'

# Minimal Leap images need a distro interpreter for pyenv's system selection.
package 'python3' if platform_family?('suse')

file '/opt/pyenv-versions' do
  content "#{version}\nsystem\n"
end

pyenv_python 'project' do
  version_file '/opt/pyenv-versions'
  timeout 3600
end

pyenv_local 'project' do
  python_version [version, 'system']
  path local_folder
  user 'root'
end

pyenv_global version

pyenv_plugin 'virtualenv' do
  git_url 'https://github.com/pyenv/pyenv-virtualenv'
end

pyenv_pip 'requests' do
  version '2.32.3'
end
