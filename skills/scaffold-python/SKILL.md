---
name: scaffold-python
description: Scaffold a new Python project with the user's conventions (uv with exact pins, ruff, pytest, bandit, pre-commit). Use when starting a new Python project, or when adding this tooling to a folder that has no pyproject.toml yet.
---

# Scaffold a Python project

The project is assembled from per-tool pieces in the dotfiles repo's `python/`
folder. Find it from this skill's real location (the skill is symlinked):

```bash
PY="$(readlink -f <this skill's base directory>)/../../python"
```

Each `python/<tool>/` folder may hold:

- `pyproject.toml`: a fragment to merge into the project's `pyproject.toml`.
- `pre-commit.yaml`: hooks to add under the `repo: local` entry of
  `.pre-commit-config.yaml`.
- Any other file: copied to the project root under the same name, except
  `gitignore`, which becomes `.gitignore`.

A `# dev-deps: <pkg> ...` line at the top of a tool's files lists the dev
dependencies that tool needs. Drop that line from what you write.

These files are the source of truth. Copy their contents; do not retype,
reword or "improve" them.

## Before you start

Find out, asking only for what the request leaves open:

1. **Where**: the target folder (default: the current directory).
2. **Name**: the project name (default: the folder name, kebab-case).
3. **Kind**: application (default), Django application, or library.
4. **Python**: default 3.13.
5. **Tools**: default every folder in `python/`. The user may leave some out;
   `uv` and `gitignore` are always used.
6. **Dependencies** the user already knows they need.

If the target already has a `pyproject.toml` or `.pre-commit-config.yaml`,
stop and ask. Never overwrite them.

## Steps

1. Build `pyproject.toml`: `python/uv/pyproject.toml` first, then the other
   chosen tools' fragments in alphabetical order, separated by a blank line.
   Replace `PROJECT_NAME` with the project name. If the Python version is not
   3.13, set `requires-python = "==3.X.*"`.
2. Build `.pre-commit-config.yaml` from `python/pre-commit/`, putting each
   chosen tool's `pre-commit.yaml` hooks into the `repo: local` entry (remove
   that entry if no tool adds hooks).
3. Copy the other files (`.gitignore`, ...).
4. `git init` unless the folder is already inside a git repository.
5. Add every chosen tool's dev-deps in one command. Let uv pick the versions:
   it pins them exactly and skips releases younger than 7 days.
   ```bash
   uv add --dev <all dev-deps>
   ```
6. Add runtime dependencies the same way: `uv add <pkg> ...`.
7. Create the code layout for the kind of project (below) and a `tests/`
   folder with at least one real test.
8. Check it all works:
   ```bash
   uv run pre-commit install
   git add -A && uv run pre-commit run --all-files
   uv run pytest
   ```
9. Report what you created and anything you left for the user to decide.
   Do not commit unless asked.

## Kinds of project

**Application** (default): code in a package at the project root
(`<package_name>/__init__.py`), no build system. `package = false` stays.

**Django application**:
- `uv add django` and `uv add --dev pytest-django`.
- Create the project with `uv run django-admin startproject app .`
- In `[tool.pytest.ini_options]` add `DJANGO_SETTINGS_MODULE = "app.settings"`
  and append ` --reuse-db` to `addopts`.

**Library** (to be published or installed elsewhere):
- Exact pins break the projects that install a library. Remove `add-bounds`
  and `package = false` from `[tool.uv]`, and use a lower bound for
  `requires-python` (`">=3.13"`).
- Use a `src/<package_name>/` layout. Copy the `[build-system]` table from
  what `uv init --lib` generates in a scratch folder, so the backend version
  is current.

## Rules

- Do not change a tool's settings while scaffolding. If the user wants
  different settings everywhere, edit the fragment in `python/<tool>/`.
- Leave the pins exact for applications. Upgrades are deliberate edits.
- Set `known-first-party` under `[tool.ruff.lint.isort]` only if ruff sorts
  the project's own imports wrongly.
