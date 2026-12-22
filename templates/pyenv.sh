#!/bin/sh

pyenv_profile="/etc/pyenv/user-$(id -un)"
pyenv_root=
if [ -r "$pyenv_profile" ]; then
    IFS= read -r pyenv_root < "$pyenv_profile"
    pyenv_init="pyenv init -"
elif [ -d "$HOME/.pyenv/bin" ]; then
    pyenv_root="$HOME/.pyenv"
    pyenv_init="pyenv init -"
elif [ -r /etc/pyenv/system ]; then
    IFS= read -r pyenv_root < /etc/pyenv/system
    # Rehashing will fail in a system install
    pyenv_init="pyenv init - --no-rehash"
fi

if [ -n "$pyenv_root" ] && [ -d "$pyenv_root/bin" ]; then
    export PYENV_ROOT="$pyenv_root"
    export PATH="${pyenv_root}/bin:$PATH"
    eval "$($pyenv_init)"
fi
unset pyenv_profile pyenv_root pyenv_init
