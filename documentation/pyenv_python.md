# `pyenv_python`

Installs Python.

| Name         | Type            | Default | Description                   |
| ------------ | --------------- | ------- | ----------------------------- |
| version      | `String`        |         | Version of Python to install  |
| version_file | `String`        |         |                               |
| user         | `String`        |         | User to install the Python to |
| environment  | `Hash`          |         |                               |
| verbose      | `[true, false]` | `false` |                               |

## Examples

```ruby
pyenv_python '3.6.1'
```

Install a Python for a user install

```ruby
pyenv_python version do
  user 'vagrant'
end
```

Set `version_file` to a project file to manage the listed interpreters instead of
the resource name. Both actions accept multiple versions. Blank lines, comments,
duplicates and the special `system` selection are ignored. With `:uninstall`, only
list versions you intend to remove from this pyenv installation.

Set `timeout` in seconds to override the default build timeout per interpreter.

```ruby
pyenv_python 'project interpreters' do
  version_file '/srv/project/.python-version'
  timeout 3600
end
```
