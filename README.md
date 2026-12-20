# dotfiles

My machine configs, Python tooling configs and agent skills.

```
home/              one folder per app, mirrored into $HOME by GNU Stow
  claude/          ~/.claude/CLAUDE.md       (global agent instructions)
  git/             ~/.config/git/config, ~/.config/git/ignore
  ruff/            ~/.config/ruff/pyproject.toml -> python/ruff/pyproject.toml
  zsh/             ~/.zshrc, ~/.p10k.zsh
python/            one folder per Python tool; new projects are built from these
  uv/              [project], dependency groups, [tool.uv]  (always used)
  ruff/            [tool.ruff] + pre-commit hooks
  bandit/          [tool.bandit] + pre-commit hook
  pytest/          [tool.pytest.ini_options]
  pre-commit/      base .pre-commit-config.yaml
  gitignore/       project .gitignore
skills/            agent skills, one folder each, linked into ~/.claude/skills/
  scaffold-python/ puts a project together from python/
install.sh         links home/* into $HOME and skills/* into the agents' folders
.gitleaks.toml     secret scanning rules (default rules + IP addresses)
```

**This repo is public.** A pre-commit hook runs gitleaks on every commit and
blocks secrets and IP addresses, and a GitHub Action scans the whole history on
every push. Turn the hook on once per clone:

```bash
pre-commit install
```

## Install on a machine

```bash
sudo dnf install stow
git clone <this repo> ~/dotfiles
cd ~/dotfiles
./install.sh -n      # dry run first
./install.sh         # everything; or ./install.sh ruff git / ./install.sh skills
```

The zsh config expects these; anything else it uses is skipped when missing:

```bash
sudo dnf install zsh fzf zoxide zsh-autosuggestions zsh-syntax-highlighting
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    ~/.oh-my-zsh/custom/themes/powerlevel10k
```

Git uses your work email in Azure DevOps repos. That email lives in
`~/.config/git/azure`, which is not in this repo; create it on each work machine:

```ini
[user]
    email = <work email>
```

If the installer reports a conflict, a real file already exists at that path.
Move it into the matching folder here (that's how you adopt it), then rerun.

## Add a machine config

Mirror its path under `$HOME` inside a new package folder:

```bash
mkdir -p home/nvim/.config
mv ~/.config/nvim home/nvim/.config/
./install.sh nvim
```

**Never commit secrets.** Leave files holding tokens out of the repo
(`gh/hosts.yml`, `rclone.conf`, cloud CLI credentials). The root `.gitignore`
blocks the common ones.

## New Python project

In an empty folder, ask your agent to scaffold a project, or run
`/scaffold-python`. It merges the `python/<tool>/` pieces into one
`pyproject.toml` and `.pre-commit-config.yaml`, adds the dev tools with
`uv add --dev` (exact pins, 7-day cooldown), and runs every check once.

Conventions inside `python/<tool>/`:

- `pyproject.toml`: a fragment merged into the project's `pyproject.toml`.
  Fragments must own different tables: two of them can't both define
  `[tool.pytest.ini_options]`.
- `pre-commit.yaml`: hooks added under the `repo: local` entry.
- Any other file is copied to the project root (`gitignore` becomes
  `.gitignore`).
- A first line `# dev-deps: <pkg> ...` lists the dev dependencies the tool
  needs.

To add a tool, add a folder. Every folder is used by default.

Projects get a copy of the config, not a link to this repo, so they lint the
same in CI and on other people's machines. Changing a fragment here does not
touch existing projects.

## Add an agent skill

Create `skills/<name>/SKILL.md` (plus any files it needs), then
`./install.sh skills`. Each skill gets its own symlink, so skills that live
only on one machine or come from plugins can sit next to these.
