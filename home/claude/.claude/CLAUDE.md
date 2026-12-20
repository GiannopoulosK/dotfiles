# Personal preferences (all projects)

## Commits and pull requests

- Do not add `Co-Authored-By: Claude ...` trailers, "Generated with Claude Code" lines,
  or any other AI attribution to git commits or pull request descriptions.

## Local to-do files: features.txt and bugs.txt

My projects can keep two personal tracking files in the repository root:

- `features.txt`: work still to do, such as features, configs, ideas and cleanup.
- `bugs.txt`: problems found and not fixed yet.

They are my notes, local to my machine. They are not project documentation.

### Keep them out of git

- List them in `.git/info/exclude`, which applies only to this clone. Never
  list them in `.gitignore`, and never commit them.
- If one shows up in `git status`, add it to `.git/info/exclude`.

### When to create them

- Only in a git repository where we do ongoing work.
- Create a file the first time there is something to put in it: a follow-up we
  agree to postpone, an idea worth keeping, or a bug you notice outside the
  current task.
- Don't create empty files, and don't create them in scratch folders.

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
one checkbox per item, and indent the details under it. Use absolute dates and
commit hashes so notes stay meaningful later.

`features.txt`:

```
Section name
------------
[ ] Short imperative title
    Why it matters, where it applies, file paths or links.
[x] Done item
    Done 2026-12-20 in abc1234: what was done.
```

`bugs.txt`:

```
[ ] What goes wrong, in one line
    Where:  path/to/file.py:42 (function or command)
    Repro:  steps or command; expected vs actual result
    Found:  2026-12-20, while working on X
[x] Fixed bug
    Fixed:  2026-12-21 in abc1234: what the cause was
```
