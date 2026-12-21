# Personal preferences (all projects)

## Commits and pull requests

- Do not add `Co-Authored-By: Claude ...` trailers, "Generated with Claude Code" lines,
  or any other AI attribution to git commits or pull request descriptions.

## Local to-do files: .repo_state/

My projects can keep personal tracking files in a `.repo_state/` folder at the
repository root:

- `.repo_state/features.txt`: work still to do, such as features, configs,
  ideas and cleanup.
- `.repo_state/bugs.txt`: problems found and not fixed yet.

They are my notes, local to my machine. They are not project documentation.

### Keep them out of git

- `.repo_state/` is in my global gitignore (`~/.config/git/ignore`), so every
  repo ignores it. Don't add it to a project's `.gitignore` or
  `.git/info/exclude`, and never commit it.
- If it shows up in `git status`, something is wrong with the global ignore
  (for example, it is not installed on this machine, or `core.excludesFile` points
  elsewhere). Tell me instead of working around it.
- `git clean -x` and `-X` delete ignored files, this folder included. Don't run
  them in a repo that has one without asking.

### When to create them

- Only in a git repository where we do ongoing work.
- Create a file the first time there is something to put in it: a follow-up we
  agree to postpone, an idea worth keeping, or a bug you notice outside the
  current task. Create `.repo_state/` along with its first file.
- Don't create empty files, and don't create them in scratch folders.
- If a repo still has `features.txt` or `bugs.txt` in its root (the old
  layout), move them into `.repo_state/` and remove their lines from
  `.git/info/exclude`.

### Keep them current

- Before starting a task in a project that has them, read them. The task may
  already be listed, with context.
- When you finish a listed item, tick it in the same turn, with a short note
  on what was done.
- When you notice a bug or a follow-up outside the current task, add it
  instead of fixing it silently or forgetting it. Say in your reply that you
  added it.
- I edit these files too. Read them again right before you write. Never
  delete or reword my entries; only tick, annotate or add. I delete done items
  myself.

### Format

Plain text that reads well without any tool. Group items under short headings,
one checkbox per item, and indent the details under it. Use commit hashes so
notes stay meaningful later.

Timestamps, in local time as `YYYY-MM-DD HH:MM`:

- The first line of each file is `Last Modified: <timestamp>`. A hook
  (`~/.claude/hooks/repo-state-stamp.sh`) sets it after every Edit or Write,
  so don't write or update it yourself. Change these files only with the
  Edit and Write tools, never through shell commands, or the hook won't run.
- Start every entry and every note you write with `[<timestamp>]`: a new
  item's title, and each note you add later under an item (done, fixed, more
  context). Lines that continue the same note, and detail lines written
  together with the item (Where, Repro), don't repeat it.
- Get the time from `date '+%Y-%m-%d %H:%M'` when you write. Don't guess it
  or reuse one from earlier in the session.
- Don't add timestamps to lines I wrote without one.

`features.txt`:

```
Last Modified: 2026-12-21 15:05

Section name
------------
[ ] [2026-12-20 10:12] Short imperative title
    Why it matters, where it applies, file paths or links.
[x] [2026-12-19 09:30] Done item
    Why it mattered.
    [2026-12-21 15:05] Done in abc1234: what was done.
```

`bugs.txt`:

```
Last Modified: 2026-12-21 15:05

[ ] [2026-12-20 11:02] What goes wrong, in one line
    Where:  path/to/file.py:42 (function or command)
    Repro:  steps or command; expected vs actual result
    Found:  while working on X
[x] [2026-12-18 17:45] Fixed bug
    Where:  path/to/file.py:42
    [2026-12-21 15:05] Fixed in abc1234: what the cause was
```
