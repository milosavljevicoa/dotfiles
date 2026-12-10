# dotfiles

Personal config, symlinked into `~/.config`.

## What's managed

Only individual config files are tracked. Each `~/.config/<app>` directory
stays a real directory so the app keeps its own runtime state (sockets, logs,
sessions, installed plugins) out of git.

| App         | Tracked files                     |
|-------------|-----------------------------------|
| `herdr`     | `config.toml`                     |
| `herdr-app` | `settings.json`, `keys.json`      |
| `ghostty`   | `config.ghostty`                  |
| `tmux`      | `tmux.conf`                       |
| `starship`  | `starship.toml`                   |

**nvim** is intentionally *not* here — it's its own repo:
<https://github.com/milosavljevicoa/nvim>.

## Install

```sh
git clone <this-repo> .
cd dotfiles
install.sh
```

`install.sh` is idempotent:

- First run imports any existing live config files into the repo, then symlinks
  them back.
- If a file exists both here and in `~/.config`, the live one is backed up
  (`*.bak.<timestamp>`) and the repo version wins.
- Re-running only fixes missing or incorrect links.

## Adding a new file

1. Add its relative path (`<app>/<file>`) to the `FILES` array in `install.sh`.
2. Run `./install.sh` — it imports the file and links it.
3. Commit.

## Claude Code skills

Custom skills live in `.claude/skills/`. Each subdirectory is one skill.

To symlink a skill into Claude Code's search path:

```sh
install-skill.sh
```

The script prompts you to pick skills and a scope:

- **Personal** (`~/.claude/skills/`) — available in every project.
- **Project** (`<project>/.claude/skills/`) — available in one project only.

Files are symlinked, not copied, so edits in this repo take effect immediately.
