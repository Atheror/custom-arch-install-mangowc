# Arch Linux Custom Installation Script

A comprehensive automated installation script for Arch Linux with a modern development environment focused on Wayland, tiling window managers, and containerization.

## Features

### Window Managers
- **MangoWC** (mangowc-git) - Primary tiling window manager
- **Hyprland** - Safe fallback Wayland compositor
- WM selector for easy switching between environments

### Core Applications
- **Kitty** - Default terminal emulator with GPU acceleration
- **Brave Browser** - Privacy-focused browser with custom policies
  - Disabled: Wallet, Rewards, Tor, Talk, VPN
  - Native Wayland support with optimized flags
  - Touchpad gesture navigation enabled
- **VLC Media Player** - Full codec support including DVD playback
- **LazyVim** - Modern Neovim distribution with IDE features

### Shell Environment
- **Zsh** - Default shell with advanced features
- **Starship** - Beautiful, fast prompt with Git integration
- Zsh plugins:
  - zsh-autosuggestions
  - zsh-syntax-highlighting
  - zsh-history-substring-search

### Container Platform
- **Docker Engine** - Latest containerization platform
- **Docker Compose** - Multi-container orchestration
- **LazyDocker** - Terminal UI for Docker management

### Display Server
- **Wayland** - Modern display server protocol
- Native Wayland support for all applications
- Proper environment variables for Qt, GTK, and Mozilla apps

### Additional Tools
- **waybar** - Highly customizable status bar
- **rofi/wofi** - Application launchers
- **grim/slurp** - Screenshot utilities
- **dunst** - Notification daemon
- **thunar** - File manager
- **htop/btop** - System monitors
- **lazygit** - Terminal UI for Git
- **neofetch** - System information tool

## Prerequisites

- Arch Linux base system installed
- Active internet connection
- User account with sudo privileges
- **Do NOT run as root**

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd arch_install_jl
```

2. Make the script executable:
```bash
chmod +x install.sh
```

3. Run the installation script:
```bash
./install.sh
```

4. Follow the prompts to configure:
   - Username
   - Hostname
   - Timezone
   - Locale (default: en_US.UTF-8)

## What Gets Installed

### System Packages
- Base system with kernel and firmware
- NetworkManager for network connectivity
- Bluetooth support
- Audio system (PipeWire with full stack)
- Graphics drivers (Mesa)

### Development Tools
- Git, curl, wget
- Build essentials (base-devel)
- Neovim with LazyVim
- Docker with compose and buildx

### Fonts
- DejaVu Sans
- Liberation fonts
- Noto fonts with emoji support

## Post-Installation

After the script completes:

1. **Reboot your system**
```bash
reboot
```

2. **Log in to your user account**
   - Wayland session will auto-start on TTY1

3. **Launch window manager**
   - Run: `~/.config/wm-selector.sh`
   - Or start directly: `mangowc` or `Hyprland`

4. **Complete Neovim setup**
   - First run of `nvim` will install all LazyVim plugins

5. **Test Docker**
   - Run: `lazydocker` or `lzd`
   - Docker commands work without sudo after logout/login

## Configuration Files

All configuration files are automatically created:

| Application | Configuration Path |
|------------|-------------------|
| Brave Policies | `/etc/brave/policies/managed/GroupPolicy.json` |
| Brave Wayland Flags | `~/.config/brave-flags.conf` |
| Hyprland | `~/.config/hypr/hyprland.conf` |
| MangoWC | `~/.config/mangowc/config` |
| Kitty | `~/.config/kitty/kitty.conf` |
| LazyVim | `~/.config/nvim/` |
| Zsh | `~/.zshrc` |
| Starship | `~/.config/starship.toml` |
| Waybar | `~/.config/waybar/config` |
| Docker | `/etc/docker/daemon.json` |

## Key Bindings (Hyprland)

| Key Combination | Action |
|----------------|--------|
| `Super + Return` | Launch Kitty terminal |
| `Super + Q` | Close active window |
| `Super + B` | Launch Brave browser |
| `Super + M` | Launch VLC media player |
| `Super + D` | Application launcher (rofi) |
| `Super + E` | File manager (Thunar) |
| `Super + F` | Toggle fullscreen |
| `Super + V` | Toggle floating |
| `Super + 1-9` | Switch workspaces |
| `Super + Shift + 1-9` | Move window to workspace |
| `Print` | Screenshot (selection) |
| `Shift + Print` | Screenshot (fullscreen) |

## Shell Aliases

Pre-configured aliases for convenience:

```bash
ll      # ls -lah (detailed list)
la      # ls -A (show hidden)
vim     # nvim (use Neovim)
vi      # nvim
lzd     # lazydocker (Docker TUI)
d       # docker
dc      # docker-compose
```

## Brave Browser Configuration

The script configures Brave Browser for optimal Wayland performance:

### Wayland Flags (`~/.config/brave-flags.conf`)
- `--ozone-platform=wayland` - Enable native Wayland support
- `--ozone-platform-hint=wayland` - Hint to use Wayland
- `--enable-features=TouchpadOverscrollHistoryNavigation` - Touchpad gestures for back/forward
- `--disable-features=WaylandWpColorManagerV1` - Workaround for Hyprland color management crash

### Disabled Features (via Group Policy)
- Brave Wallet
- Brave Rewards
- Brave Tor
- Brave Talk
- Brave VPN

These configurations ensure a minimal, privacy-focused browser experience optimized for Wayland.

## Services Enabled

The following services are enabled at startup:
- NetworkManager
- Bluetooth
- Docker

## Environment Variables

Set automatically in shell configuration:
- `TERMINAL=kitty`
- `EDITOR=nvim`
- `VISUAL=nvim`
- `XDG_SESSION_TYPE=wayland`
- `QT_QPA_PLATFORM=wayland`
- `GDK_BACKEND=wayland`
- `MOZ_ENABLE_WAYLAND=1`

## Troubleshooting

### MangoWC not found
If MangoWC (mangowc-git) fails to install from AUR, the system will automatically fall back to Hyprland.

### Docker permission denied
Log out and log back in after installation for docker group membership to take effect.

### Wayland not starting
Ensure you're on TTY1 when logging in. The auto-start is configured only for TTY1.

### Qt apps using XWayland
Make sure `QT_QPA_PLATFORM=wayland` is set in your environment.

## Customization

All configuration files can be customized after installation:

- Edit `~/.zshrc` for shell behavior
- Edit `~/.config/starship.toml` for prompt customization
- Edit `~/.config/hypr/hyprland.conf` for keybindings and appearance
- Edit `~/.config/kitty/kitty.conf` for terminal settings
- Edit `~/.config/nvim/` for Neovim/LazyVim configuration

## Author

Created for automated Arch Linux deployment with a focus on modern Wayland desktop environments and development workflows.

## License

This script is provided as-is for personal use and customization.
