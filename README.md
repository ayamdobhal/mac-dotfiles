# dotfiles

Reproducible macOS setup managed with **Nix** — standalone home-manager + flakes. No nix-darwin, so a rebuild never needs sudo:

```bash
nrs    # home-manager switch --flake ~/.config/nix-config
```

## Architecture

```
nix-config/
├── flake.nix               # entry point: one homeConfiguration per Mac
├── home.nix                # shared by both Macs
├── hosts/
│   ├── work.nix            # work-only package list
│   └── personal.nix        # personal-only package list
└── modules/                # shell, packages, git, neovim, macOS defaults,
                            # brew casks, aerospace, caffeinate, ...
```

- **home-manager** manages CLI tools, shell, git, dotfile symlinks, launch agents, macOS preferences and brew casks
- **Both Macs share one config.** A host file is only a package list, so nothing else can differ between them
- **Layering:** another flake can add modules on top with `lib.mkHome { host = "work"; modules = [ ... ]; }` (see `flake.nix`); `dotfiles.rebuild` points `nrs` at that flake. `~/.config/private/` is ignored for this purpose
- **Existing configs** (nvim, ghostty, etc.) stay as native files — not rewritten in Nix, and edits apply without a rebuild
- **Window management** is [AeroSpace](https://github.com/nikitabobko/AeroSpace), configured in `modules/aerospace.nix` (workspaces, gaps and every key binding); a change applies with `nrs`. The bar is the native macOS menu bar

## What's inside

| Directory | Description |
|-----------|-------------|
| **nix-config** | Nix flake — home-manager config |
| **nvim** | Neovim setup with Lazy plugin manager |
| **ghostty** | Ghostty terminal config |
| **fastfetch** | System info fetch with custom logo |
| **ccstatusline** | Claude Code status line settings |

## Managed by Nix

| Layer | Tool |
|-------|------|
| CLI tools | home-manager (`bat`, `fd`, `rg`, `lazygit`, `gh`, `neovim`, etc.) |
| Shell | home-manager (zsh + starship + fzf + direnv) |
| Git | home-manager (`programs.git`) |
| Dev runtimes | nix devShells + direnv (per-project Node, Python, etc.) |
| GUI apps | Homebrew casks, declared in `modules/homebrew.nix` and applied with `brew bundle` on every switch (Arc, Ghostty, Discord, Spotify, etc.) |
| macOS services | home-manager launch agents (aerospace, caffeinate) |
| macOS preferences | home-manager `targets.darwin.defaults` (dock, finder, keyboard, trackpad) |
| Fonts | nix + brew casks |

## Setup on a new Mac

1. Install [Determinate Nix](https://install.determinate.systems/nix) and [Homebrew](https://brew.sh)
2. Clone this repo to `~/.config`
3. Name the machine `ayam-magbog-work` or `ayam-magbog-personal`; the flake picks the config by host name. The `.local` suffix on HostName is needed for Erlang long names (`iex --name`):
   ```bash
   sudo scutil --set LocalHostName ayam-magbog-work
   sudo scutil --set ComputerName ayam-magbog-work
   sudo scutil --set HostName ayam-magbog-work.local
   ```
4. First switch (afterwards just `nrs`):
   ```bash
   nix run home-manager -- switch --flake ~/.config/nix-config -b backup
   ```
5. Grant AeroSpace Accessibility when macOS asks (System Settings → Privacy & Security → Accessibility), and again after an update changes its nix store path. SIP stays fully enabled
