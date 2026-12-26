# `pyenv_plugin`

Installs a pyenv plugin.

```ruby
pyenv_plugin 'virtualenv' do
  git_url 'https://github.com/pyenv/pyenv-virtualenv'
end
```

| Name        | Type   | Default  | Description                                          |
| ----------- | ------ | -------- | ---------------------------------------------------- |
| git_url     | String |          | Git URL of the plugin                                |
| git_ref     | String | `master` | Git reference of the plugin                          |
| environment | Hash   |          | Optional: pass environment variables to git resource |
| user        | String |          | # Optional: if passed installs to the users pyenv.   |

Use `action :remove` with a plugin name to delete its directory recursively.
The Git URL is required only for installation. Removal skips absent directories.

Set `prefix` to select an explicit pyenv root for installation or removal.
Plugin names must identify a single directory. The resource prepares the
checkout directory with the requested `user` before invoking Git. Set `group`
to apply a shared group to both the directory and checkout.

Set `update_plugin false` to check out a missing plugin and retain an existing
checkout. By default the resource syncs the requested revision on every run.
