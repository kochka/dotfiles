# dotfiles

Shell, prompt and command-line tools, the same on every machine, Arch or
Debian, whatever the distribution's versions: the tools come from mise, pinned
here. Applied with [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html),
on the machine you are on or over SSH. The machine itself (services,
firewall, users) is not this repo's business.

## Install

You choose what a machine gets with a list of names: one **scope**, `system`
(every account, root included, needs sudo) or `user` (your account only, no
sudo), then any **profiles** (`workstation`). They are described
[below](#scopes-and-profiles).

### On the machine you are on

With [mise](https://mise.jdx.dev/installing-mise.html) installed, the
official build rather than a distribution's package (it is the one the other
machines get, and it runs on all of them):

```bash
curl -fsSL https://mise.run | MISE_INSTALL_PATH=/tmp/mise sh
sudo install -m 0755 /tmp/mise /usr/local/bin/mise   # for every account
```

Then:

```bash
git clone <this repo> ~/dotfiles && cd ~/dotfiles
mise trust
cp .miserc.toml.example .miserc.toml          # what this machine gets
cp mise.local.toml.example mise.local.toml    # your git identity, your hosts
mise run plan     # what would change
mise run apply
```

Open a new terminal. `.miserc.toml` and `mise.local.toml` are yours, not
versioned.

### On another machine, over SSH

From a machine set up as above; the other one needs nothing but SSH (and
curl, when it has no mise yet: it then installs the official one in your
home there).

```bash
mise run remote:plan me@example.com     # what would change
mise run remote:apply me@example.com
```

That gives it the `user` scope: nothing outside your home, no sudo, and a
mise already there, however it was installed, is used as it is and left
alone. For something else, say so:

```bash
mise run remote:apply me@example.com --remote-env system
```

A machine you come back to gets a name in `mise.local.toml`, with what it
gets (`mise_env`), and is then applied by that name:

```toml
[bootstrap.remote.hosts.myserver]
host = "myserver.example.com"
user = "me"
mise_env = ["system"]
```

```bash
mise run remote:apply myserver          # several names, or --all
```

## Update

Nothing updates by itself on the machines: they get new versions when the
repo changes and is applied again.

On the machine you work on, one command does everything:

```bash
mise run update
```

It updates the system's packages (paru, pacman or apt) and mise itself, moves the repo's tools to their latest versions and applies them
here, then updates the machine's own mise tools (node, ruby…). The new tool
versions are left uncommitted: try them, commit, then apply to the other
machines with `mise run remote:apply`.

In detail:

- **After any change to the repo** (a config, an alias): `mise run apply`
  here, `mise run remote:apply <host>` elsewhere. A second run changes
  nothing; only the neovim plugin restore runs every time.
- **Tools**: `mise run tools:outdated` lists what is behind, `mise run
  tools:bump` moves the two lists (`share/mise/`, `workstation/mise/`) to the
  new versions and refreshes their lockfiles. Machines install from the
  lockfiles: same files, checksums verified. Old versions stay on the
  machines: `mise prune` (`mise prune --system`) removes them.
- **Neovim plugins**: `:Lazy update` where you work, copy the resulting
  `~/.config/nvim/lazy-lock.json` to `workstation/nvim/`, commit, apply.
- **mise itself**: `mise self-update`, with `sudo` when it lives in
  `/usr/local/bin`. A distribution's package is updated by its package
  manager instead. Only `mise run update` does it, on the machine you are
  on: applying to a remote machine never installs, replaces or updates a
  mise that is already there.

## Scopes and profiles

What a machine gets is a list of mise config environments: one **scope**,
then any **profiles**.

| Environment | File | What it does |
|---|---|---|
| `system` (scope) | `mise.system.toml` | One copy for every account, root included: configs in `/etc/dotfiles`, tools in `/usr/local/share/mise`, a block in `/etc/bash.bashrc`. Needs sudo. |
| `user` (scope) | `mise.user.toml` | Your account only: configs in `~/.config/dotfiles`, tools in `~/.local/share/mise`, a block in `~/.bashrc`. No sudo, nothing outside your home. |
| `workstation` (profile) | `mise.workstation.toml` | A machine you develop on, for your account: LazyVim with its plugins, lazygit, git settings and identity. Installs git, gcc and unzip (sudo). |

Both scopes deploy the same files, from `share/`:

| What | Source |
|---|---|
| The [tools](#tools) | `share/mise/config.toml` |
| Bash: mise, prompt, zoxide, fzf keys, history, completion, aliases | `share/bashrc.sh` |
| Prompt (Monokai, user in red when root) | `share/starship.toml` |
| git through delta (Monokai), included from the git config | `share/gitconfig` |
| eza, procs and btop colours (Monokai) | `share/eza/`, `share/procs.toml`, `share/btop/` |

The bash file finds the configs next to itself (`STARSHIP_CONFIG`,
`EZA_CONFIG_DIR`, aliases for procs and btop), so nothing differs between
the scopes but the directory. With `system`, root has nothing of its own:
`sudo -i` gives the same shell, in a red prompt, with a bare neovim. Edit
system files with `sudoedit`: it opens your own neovim.

A new profile (a kind of server, a work machine) is a new
`mise.<name>.toml`, added to a machine's list: `.miserc.toml` for the one
you are on, `mise_env` or `--remote-env` for a remote one.

On a machine, `~/.config/bash/local.sh` is yours: sourced last, never
applied over.

## Tools

On every machine (`share/mise/config.toml`):

| Tool | Command | What it is |
|---|---|---|
| [neovim](https://neovim.io) | `nvim`, `vi` | Editor (`EDITOR`); LazyVim with the workstation profile |
| [starship](https://starship.rs) | | The prompt |
| [eza](https://eza.rocks) | `l`, `ll`, `lt` | `ls` with colours, icons and git status |
| [bat](https://github.com/sharkdp/bat) | `bat` | `cat` with syntax highlighting; also colours `man` |
| [fd](https://github.com/sharkdp/fd) | `fd` | `find`, simpler and faster |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `rg` | Recursive `grep`, fast, follows `.gitignore` |
| [fzf](https://github.com/junegunn/fzf) | Ctrl-R, Ctrl-T, Alt-C | Fuzzy finder: history, files, directories |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `cd`, `cdi` | `cd` that remembers where you go |
| [delta](https://github.com/dandavison/delta) | `delta` | Pager of git diffs, side numbers and syntax colours |
| [dust](https://github.com/bootandy/dust) | `dust` | `du` as a tree: what takes the space |
| [procs](https://github.com/dalance/procs) | `procs` | `ps` with colours and search |
| [btop](https://github.com/aristocratos/btop) | `btop` | Resource monitor: CPU, memory, disks, network, processes |
| [jq](https://jqlang.org) | `jq` | Query and reshape JSON |
| [sd](https://github.com/chmln/sd) | `sd` | Search and replace, a simpler `sed` |
| [glow](https://github.com/charmbracelet/glow) | `glow` | Markdown rendered in the terminal |

With the workstation profile (`workstation/mise/config.toml`):

| Tool | Command | What it is |
|---|---|---|
| [lazygit](https://github.com/jesseduffield/lazygit) | `lg` | Terminal UI for git |
| [tree-sitter](https://tree-sitter.github.io) | | Compiles the parsers of neovim's syntax highlighting |

## Removing

Deleting an entry from the repo leaves its file on the machines. To undo an
environment on a machine, while its file still declares what to remove:

```bash
mise bootstrap unapply workstation --dry-run
```

Tools and packages are not removed: `mise prune`, and your package manager.

## Notes

- Copies, not symlinks: a remote target only has a temporary copy of the
  repo. Edits made on a machine are overwritten by the next apply.
- btop keeps its settings per account, saved from its UI:
  `share/btop/btop.conf` is only what an account without settings starts
  from. The theme always comes from the repo.
- Language extras of LazyVim (json, ruby, rust, sql, tailwind, vue, yaml)
  load only where their toolchain exists: see
  `workstation/nvim/lua/config/lazy.lua`. Add extras there, not through
  `:LazyExtras`.
