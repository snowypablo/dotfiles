# Public dotfiles

## Fresh Mac setup

Run this in Terminal.

```sh
curl -fsSL https://raw.githubusercontent.com/snowypablo/dotfiles/v1.0.8/install.sh | sh
```

The script opens the Apple Command Line Tools installer if needed, clones
the public repo into `$HOME/.local/share/chezmoi`, checks out the pinned release
on a local `main` branch that tracks `origin/main`, then starts the interactive
installer. The macOS setup may ask you to approve Apple or Homebrew prompts.
The installer loads Homebrew as soon as it is ready, so setup continues in the
same Terminal session. It does not require a GitHub sign-in.

The defaults install the terminal tools, Zinit, tmux, Zed, Nix, Rust, uv,
OrbStack, Ghostty and its font, Rectangle, Bitwarden Desktop, Claude Desktop and
CLI, and ChatGPT Desktop with the Codex CLI. Node, Foundry, and WebAssembly tools
are optional.

## Package layout

Each directory under [packages](packages) owns one component. `macos.txt` lists
Homebrew formulas and casks, and `ubuntu.txt` lists APT packages. A macOS cask
can optionally name an existing app or executable to reuse.

A component can also have an `install.sh` with its native installer, version
pins, or platform-specific checks. For example, [Bitwarden](packages/bitwarden)
owns both manifests and the Ubuntu Snap setup. The installer loads these
modules and runs the selected components after confirmation.

The [Zed package](packages/zed/config) seeds settings and keybindings on a fresh
profile and keeps any existing files. The same directory has a separate
[Zed Review settings file](packages/zed/config/review-settings.json) for the fork.

The [Nix package](packages/nix) includes nix-your-shell for Zsh and nix-direnv
when terminal utilities are selected. It puts missing helpers in a dedicated
Nix profile under `$XDG_DATA_HOME/dotfiles` (`~/.local/share/dotfiles` by default).
The [terminal utilities](packages/terminal-tools) include an htop preset for
new profiles.

## Rerun or use an existing checkout

The command above can also reconnect a clean checkout from an earlier bootstrap
that is still on a detached release tag. After setup, `chezmoi update` pulls
changes from `origin/main` and applies the updated dotfiles.

Run `/bin/sh ./install.sh` in the checkout to change your selections. The installer
shows a plan before applying your choices with chezmoi. To automate it, pass
`--answers FILE --yes` with the required keys in [the component list](scripts/components.sh).
Include `rectangle=true` to install Rectangle in an unattended run.

On Ubuntu, clone the public repository over HTTPS and run `/bin/sh ./install.sh`.
The one-line command above is for macOS.

Machine-specific shell settings can go in `~/.config/zsh/local.zsh`.
