# dotfiles

My personal config files: shell, git, Python tooling and agent skills.

## Set up a machine

On a fresh Fedora install:

```sh
git clone https://github.com/GiannopoulosK/dotfiles ~/Projects/personal/dotfiles
cd ~/Projects/personal/dotfiles
./bootstrap.sh -n   # see what it would do
./bootstrap.sh
```

`bootstrap.sh` adds the third-party repos, installs the packages listed in
`packages/`, and runs `install.sh`, which links the configs in `home/` into
`$HOME` with GNU Stow. It is safe to rerun. On a machine that already has the
packages, run `./install.sh` alone.

## Use them with an agent

Scaffold a new Python project, from an empty folder:

> Scaffold a Python project here by following skills/scaffold-python/SKILL.md
> from https://github.com/GiannopoulosK/dotfiles.

Copy configs into an existing project:

> Merge the ruff and pytest configs from python/ in
> https://github.com/GiannopoulosK/dotfiles into this project's pyproject.toml.

Each folder in `python/` holds one tool's config, so name the ones you want.
