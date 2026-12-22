# `pyenv_install`

Installs pyenv to either a user or system location.

Install PyEnv under the vagrant home directory

```ruby
pyenv_install 'user' do
  user 'vagrant'
end
```

Install PyEnv globally

```ruby
pyenv_install 'system'
```

| Name         | Type            | Allowed Options                            | Default                              | Description                                            |
| ------------ | --------------- | ------------------------------------------ | ------------------------------------ | ------------------------------------------------------ |
| prefix_type  | String          | user system                                |                                      | Whether to install pyenv to a user or system directory |
| user         | String          |                                            | `root`                               | User directory to install pyenv to                     |
| group        | String,         |                                            | `user`                               | Group for the pyenv directories and files              |
| git_url      | String          |                                            | `https://github.com/pyenv/pyenv.git` |                                                        |
| git_ref      | String,         |                                            |                                      | `master`                                               |
| home_dir     | String          |                                            | user home                            |                                                        |
| prefix       | String          | `/usr/local/pyenv` or users home directory | Path to install pyenv to             |                                                        |
| environment  | Hash            |                                            |                                      |                                                        |
| update_pyenv | `true`, `false` |                                            | false                                |                                                        |

## Shell setup and multiple users

Set `manage_profile false` to install pyenv without writing login shell
configuration. Existing profile files are left in place. The default is
`true`. Chef commands initialise their own environment without changing the
Chef process PATH.

Declare a separate installation for each account. The shared login script
selects the current account's prefix from `/etc/pyenv/user-USERNAME`, then a
local `~/.pyenv` installation, then the system prefix from `/etc/pyenv/system`.

```ruby
%w(alice bob).each do |account|
  pyenv_install "install for #{account}" do
    prefix_type 'user'
    user account
  end

  pyenv_python '3.12.16' do
    user account
  end
end
```

A resource with no user selects the system installation or a single user
installation when it is the only one declared. With multiple user installations
and no system root, specify the user on dependent resources.
