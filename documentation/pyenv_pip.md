# `pyenv_pip`

Used to install a Python package into the selected pyenv environment.

```ruby
pyenv_pip 'requests' do
  virtualenv
  version
  user
  umask
  options
  requirement
  editable
end
```

## Actions

- `:install` - Default. Install a python package. If a version is specified, install the specified version of the python package.
- `:upgrade` - Install/upgrade a python package. Call `install` command with `--upgrade` flag. If version is not specified, latest version will be installed.
- `:uninstall` - Uninstall a python package.

| Name         | Type              | Default        | Description |
| ------------ | ----------------- | -------------- | ----------- |
| package_name | String            | true           |             |
| virtualenv   | String            |                |             |
| version      | String            |                |             |
| user         | String            |                |             |
| umask        | [String, Integer] |                |             |
| options      | String            |                |             |
| requirement  | [true, false]     | false          |             |
| editable     | [true, false]     | default: false |             |

Requirements files and unpinned upgrades use pip's dry-run report to skip
work when the environment already satisfies the request. This check uses the
same virtual environment and package options as the install. If pip cannot
return a report, Chef runs the install so pip can report any errors.

Use `requirement true` with a requirements file or `editable true` with a
project path. Both modes support `:upgrade`. Editable upgrades always run
because local source changes may leave the version unchanged.
