# Hypercube

> Cloud-native development environment with vim keybindings

[![Build](https://github.com/binarypie-dev/hypercube/actions/workflows/build.yml/badge.svg)](https://github.com/binarypie-dev/hypercube/actions/workflows/build.yml)
[![devcube](https://github.com/binarypie-dev/hypercube/actions/workflows/build-devcube.yml/badge.svg)](https://github.com/binarypie-dev/hypercube/actions/workflows/build-devcube.yml)
[![Copr](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/datacube/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/)
[![GHCR](https://img.shields.io/badge/GHCR-ghcr.io%2Fbinarypie--dev%2Fhypercube-blue)](https://ghcr.io/binarypie-dev/hypercube)

<details>
<summary><strong>COPR Package Build Status</strong></summary>

#### CLI Tools
| Package | Status |
|---------|--------|
| eza | [![eza](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/eza/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/eza/) |
| starship | [![starship](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/starship/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/starship/) |
| lazygit | [![lazygit](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/lazygit/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/lazygit/) |
| wifitui | [![wifitui](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/wifitui/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/wifitui/) |

#### Other
| Package | Status |
|---------|--------|
| quickshell | [![quickshell](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/quickshell/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/quickshell/) |
| livesys-scripts | [![livesys-scripts](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/livesys-scripts/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/binarypie/hypercube/package/livesys-scripts/) |

</details>

Hypercube is an opinionated, ready-to-use development environment built on [BlueBuild's fedora-base](https://github.com/blue-build/base-images) image with Fedora 45, with kernel and NVIDIA drivers from [Universal Blue](https://github.com/ublue-os/akmods). It provides a complete niri-based workflow with consistent vim keybindings across all tools and Tokyo Night theming throughout.

## Features

### Keyboard-First Workflow

Every tool is configured with vim keybindings out of the box:

- **Fish shell** with vi mode enabled
- **niri** window management via `hjkl` keys
- **Ghostty terminal** with vim-style pane navigation
- **Neovim** with LazyVim as the primary editor

### Desktop Environment

- **niri** - Scrollable-tiling Wayland compositor for keyboard-driven efficiency
- **Quickshell** - Custom shell with notifications, app launcher, system controls, and a temperature dashboard

### Development Tools

Pre-configured and ready to use:

- **Neovim** (nightly) with LazyVim, LSP, and language support
- **Lazygit** for interactive Git operations
- **Fish** shell with Starship prompt
- **Ghostty** GPU-accelerated terminal
- **Distrobox** and **Podman** for containerized development environments

### Consistent Theming

Tokyo Night color scheme everywhere:

- GTK and Qt applications
- Terminal emulators
- Neovim and all CLI tools
- Plymouth boot animation
- Hypercube greeter
- System-wide dark mode enforced

## Screenshots

<!-- TODO: Add screenshots
![Desktop](screenshots/desktop.png)
![Neovim Editing](screenshots/neovim.png)
![Terminal with Starship](screenshots/terminal.png)
-->

*Screenshots coming soon*

## Installation

### Prerequisites

- A system running Fedora Atomic (Silverblue, Kinoite, Bazzite, Bluefin, Aurora, etc.)
- Basic familiarity with image-based operating systems

### Switch to Hypercube

From your existing Fedora Atomic system:

```bash
rpm-ostree rebase ostree-unverified-registry:ghcr.io/binarypie-dev/hypercube:latest
systemctl reboot
```

After the first reboot, you can switch to signed images for additional security:

```bash
rpm-ostree rebase ostree-image-signed:docker://ghcr.io/binarypie-dev/hypercube:latest
systemctl reboot
```

NVIDIA drivers are included in the unified image.

### Fresh Install (ISO)

Bootable ISOs are available from the [GitHub Releases](https://github.com/binarypie-dev/hypercube/releases) page or can be built locally with `just build-iso`.

### Switching Back

```bash
rpm-ostree rebase <your-previous-image>
systemctl reboot
```

### Resetting Configuration

Hypercube ships default configurations in `/usr/share/hypercube/config/`. Use the built-in commands to safely reset configs (your existing configs are backed up automatically):

```bash
# List available configs
ujust config-list

# Reset a specific app's config (e.g., niri)
ujust config-reset niri

# Reset all Hypercube configs
ujust config-reset

# See differences between your config and defaults
ujust config-diff niri

# See all differences
ujust config-diff
```

Backups are saved to `~/.config/hypercube-backup-<timestamp>/`.

## What's Included

### Packages

Built on blue-build/base-images/fedora-base, Hypercube includes:

| Category | Packages |
|----------|----------|
| Compositor | niri, swaylock, swayidle, swaybg, mate-polkit (admin password prompts), GNOME Keyring |
| Browsers | Firefox, Brave Origin |
| Shell | Quickshell (notifications, launcher, system controls) |
| Terminals | Ghostty |
| Editor | Neovim (nightly) |
| Git Tools | Lazygit |
| Development | Distrobox, Podman |
| Gaming | Steam |
| Theming | Tokyo Night GTK/Qt themes |
| Drivers | NVIDIA (akmods), v4l2loopback |

### Configurations

All configurations live in `/usr/share/hypercube/config/` and are symlinked to `~/.config/` on first login:

- Fish shell with vim mode and Starship prompt
- niri with vim-style navigation
- Neovim with LazyVim distribution
- Ghostty with Tokyo Night colors
- GTK/Qt theming with dark mode

## Documentation

- **[Keybindings Reference](KEYBINDINGS.md)** - Complete keybinding guide for niri, Ghostty, and more
- **[Contributing Guide](CONTRIBUTING.md)** - Repository structure, build system, and development workflow

## Community & Support

- [Open an issue](https://github.com/binarypie-dev/hypercube/issues) for bugs or feature requests
- [Universal Blue Forums](https://universal-blue.discourse.group/) for general questions
- [Universal Blue Discord](https://discord.gg/WEu6BdFEtp) for community chat

## Acknowledgments

Hypercube is built on excellent open source projects:

- [Universal Blue](https://universal-blue.org/) - Image-based desktop platform
- [niri](https://github.com/niri-wm/niri) - Scrollable-tiling Wayland compositor
- [Quickshell](https://quickshell.outfoxxed.me/) - Qt6/QML shell toolkit
- [LazyVim](https://www.lazyvim.org/) - Neovim distribution
- [Tokyo Night](https://github.com/folke/tokyonight.nvim) - Color scheme

## License

This project follows Universal Blue licensing. See [LICENSE](LICENSE) for details.
