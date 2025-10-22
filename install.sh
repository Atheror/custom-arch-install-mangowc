#!/bin/bash
# Custom Arch Linux Installation Script
# Main WM: MangoWC | Fallback WM: Hyprland
# Browser: Brave with custom policies
# Terminal: Kitty
# Editor: LazyVim
# Media: VLC with plugins
# Shell: Zsh with Starship prompt
# Containers: Docker Engine with LazyDocker

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   log_error "This script should not be run as root. Please run as a normal user with sudo privileges."
   exit 1
fi

# Prompt for user inputs
read -p "Enter username for the new system: " TARGET_USER
read -p "Enter hostname: " TARGET_HOSTNAME
read -sp "Enter password for user: " USER_PASSWORD
echo
read -p "Enter timezone (e.g., America/New_York): " TIMEZONE
read -p "Enter locale (default: en_US.UTF-8): " LOCALE
LOCALE=${LOCALE:-en_US.UTF-8}

# Confirm installation
echo
log_warning "This will install Arch Linux with the following configuration:"
echo "  - User: $TARGET_USER"
echo "  - Hostname: $TARGET_HOSTNAME"
echo "  - Timezone: $TIMEZONE"
echo "  - Locale: $LOCALE"
echo "  - Main WM: MangoWC"
echo "  - Fallback WM: Hyprland"
echo "  - Terminal: Kitty"
echo "  - Shell: Zsh with Starship"
echo "  - Editor: LazyVim"
echo "  - Browser: Brave (with custom policies)"
echo "  - Media: VLC (with plugins)"
echo "  - Containers: Docker with LazyDocker"
read -p "Continue? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_error "Installation cancelled."
    exit 1
fi

# Function to install base system packages
install_base_system() {
    log_info "Installing base system packages..."

    sudo pacman -Syu --noconfirm

    sudo pacman -S --needed --noconfirm \
        base base-devel linux linux-firmware \
        networkmanager network-manager-applet \
        wireless_tools wpa_supplicant \
        dialog os-prober mtools dosfstools \
        grub efibootmgr \
        git vim nano wget curl \
        zsh zsh-completions \
        wayland wayland-protocols \
        mesa \
        pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
        bluez bluez-utils \
        brightnessctl \
        kitty \
        thunar gvfs gvfs-mtp \
        firefox \
        gtk3 gtk4 qt5-wayland qt6-wayland \
        polkit polkit-gnome \
        xdg-desktop-portal xdg-desktop-portal-gtk \
        grim slurp wl-clipboard \
        dunst libnotify \
        rofi wofi \
        waybar \
        ttf-dejavu ttf-liberation noto-fonts noto-fonts-emoji \
        htop btop neofetch \
        neovim ripgrep fd fzf lazygit \
        vlc \
        docker docker-compose docker-buildx

    log_success "Base system packages installed."
}

# Function to install AUR helper (yay)
install_yay() {
    log_info "Installing yay AUR helper..."

    if command -v yay &> /dev/null; then
        log_success "yay is already installed."
        return
    fi

    cd /tmp
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd ~

    log_success "yay installed."
}

# Function to install Brave browser
install_brave() {
    log_info "Installing Brave browser..."

    yay -S --noconfirm brave-bin

    log_success "Brave browser installed."
}

# Function to configure Brave policies
configure_brave_policies() {
    log_info "Configuring Brave browser policies..."

    sudo mkdir -p /etc/brave/policies/managed

    sudo tee /etc/brave/policies/managed/GroupPolicy.json > /dev/null <<EOF
{
    "BraveWalletDisabled": true,
    "BraveRewardsDisabled": true,
    "TorDisabled": true,
    "BraveTalkDisabled": true,
    "BraveVPNDisabled": true
}
EOF

    log_success "Brave policies configured at /etc/brave/policies/managed/GroupPolicy.json"
}

# Function to configure Brave Wayland flags
configure_brave_wayland() {
    log_info "Configuring Brave for Wayland..."

    mkdir -p ~/.config

    # Create Brave flags configuration for native Wayland support
    cat > ~/.config/brave-flags.conf <<'EOF'
# Brave Browser Wayland Flags
# Enable native Wayland support
--ozone-platform=wayland
--ozone-platform-hint=wayland

# Enable touchpad overscroll history navigation
--enable-features=TouchpadOverscrollHistoryNavigation

# Chromium crash workaround for Wayland color management on Hyprland
# See: https://github.com/hyprwm/Hyprland/issues/11957
--disable-features=WaylandWpColorManagerV1
EOF

    log_success "Brave Wayland flags configured at ~/.config/brave-flags.conf"
}

# Function to install VLC with plugins
install_vlc_with_plugins() {
    log_info "Installing VLC with plugins..."

    sudo pacman -S --needed --noconfirm \
        vlc \
        libdvdcss \
        libdvdread \
        libdvdnav \
        ffmpeg \
        x264 \
        x265 \
        libva-mesa-driver \
        libva-intel-driver \
        libva-utils \
        vdpau-va-driver \
        libmpeg2 \
        flac \
        opus \
        lame \
        a52dec \
        faad2 \
        faac

    log_success "VLC with plugins installed."
}

# Function to install Hyprland
install_hyprland() {
    log_info "Installing Hyprland..."

    sudo pacman -S --needed --noconfirm \
        hyprland \
        xdg-desktop-portal-hyprland \
        hyprpaper \
        hyprlock

    log_success "Hyprland installed."
}

# Function to install MangoWC
install_mangowc() {
    log_info "Installing MangoWC from AUR..."

    yay -S --noconfirm mangowc-git

    log_success "MangoWC installed."
}

# Function to install LazyVim
install_lazyvim() {
    log_info "Installing LazyVim..."

    # Backup existing neovim config if it exists
    if [ -d ~/.config/nvim ]; then
        log_warning "Backing up existing nvim config to ~/.config/nvim.backup"
        mv ~/.config/nvim ~/.config/nvim.backup
    fi

    if [ -d ~/.local/share/nvim ]; then
        mv ~/.local/share/nvim ~/.local/share/nvim.backup
    fi

    if [ -d ~/.local/state/nvim ]; then
        mv ~/.local/state/nvim ~/.local/state/nvim.backup
    fi

    if [ -d ~/.cache/nvim ]; then
        mv ~/.cache/nvim ~/.cache/nvim.backup
    fi

    # Clone LazyVim starter
    git clone https://github.com/LazyVim/starter ~/.config/nvim
    rm -rf ~/.config/nvim/.git

    log_success "LazyVim installed. Run 'nvim' to complete setup."
}

# Function to install Starship prompt
install_starship() {
    log_info "Installing Starship prompt..."

    # Install starship from AUR
    yay -S --noconfirm starship

    log_success "Starship installed."
}

# Function to configure Zsh and Starship
configure_zsh_starship() {
    log_info "Configuring Zsh with Starship prompt..."

    # Install zsh plugins from AUR
    yay -S --noconfirm \
        zsh-autosuggestions \
        zsh-syntax-highlighting \
        zsh-history-substring-search

    # Create .zshrc
    cat > ~/.zshrc <<'EOF'
# Zsh Configuration

# History settings
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS

# Environment variables
export TERMINAL=kitty
export EDITOR=nvim
export VISUAL=nvim
export PATH="$HOME/.local/bin:$PATH"

# Zsh options
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt MENU_COMPLETE
setopt AUTO_LIST
setopt COMPLETE_IN_WORD

# Enable colors
autoload -U colors && colors

# Completion system
autoload -U compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Plugins
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh 2>/dev/null

# Key bindings
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias grep='grep --color=auto'
alias vim='nvim'
alias vi='nvim'
alias ..='cd ..'
alias ...='cd ../..'
alias lzd='lazydocker'
alias d='docker'
alias dc='docker-compose'

# Starship prompt
eval "$(starship init zsh)"
EOF

    # Create Starship config
    mkdir -p ~/.config
    cat > ~/.config/starship.toml <<'EOF'
# Starship Prompt Configuration

# Get editor completions based on the config schema
"$schema" = 'https://starship.rs/config-schema.json'

# Inserts a blank line between shell prompts
add_newline = true

# Configure the format of the prompt
format = """
[╭─](bold green)$username$hostname$directory$git_branch$git_status$rust$python$nodejs$golang$java$c
[╰─](bold green)$character"""

# Timeout for commands
command_timeout = 1000

[character]
success_symbol = "[➜](bold green)"
error_symbol = "[➜](bold red)"

[username]
style_user = "bold cyan"
style_root = "bold red"
format = "[$user]($style) "
disabled = false
show_always = true

[hostname]
ssh_only = false
format = "on [$hostname](bold yellow) "
disabled = false

[directory]
style = "bold blue"
truncation_length = 3
truncate_to_repo = true
format = "in [$path]($style) "

[git_branch]
symbol = " "
style = "bold purple"
format = "on [$symbol$branch]($style) "

[git_status]
style = "bold red"
format = "([$all_status$ahead_behind]($style) )"
conflicted = "🏳"
ahead = "⇡${count}"
behind = "⇣${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
untracked = "🤷"
stashed = "📦"
modified = "📝"
staged = '[++\($count\)](green)'
renamed = "👅"
deleted = "🗑"

[python]
symbol = " "
style = "bold yellow"
format = "via [$symbol$pyenv_prefix($version )]($style)"

[nodejs]
symbol = " "
style = "bold green"
format = "via [$symbol($version )]($style)"

[rust]
symbol = " "
style = "bold red"
format = "via [$symbol($version )]($style)"

[golang]
symbol = " "
style = "bold cyan"
format = "via [$symbol($version )]($style)"

[java]
symbol = " "
style = "bold red"
format = "via [$symbol($version )]($style)"

[c]
symbol = " "
style = "bold blue"
format = "via [$symbol($version )]($style)"

[cmd_duration]
min_time = 500
format = "took [$duration](bold yellow) "

[time]
disabled = false
format = "🕙[$time]($style) "
time_format = "%T"
style = "bold white"

[battery]
full_symbol = "🔋"
charging_symbol = "⚡️"
discharging_symbol = "💀"

[[battery.display]]
threshold = 30
style = "bold red"
EOF

    log_success "Zsh and Starship configured."
}

# Function to set Zsh as default shell
set_default_shell() {
    log_info "Setting Zsh as default shell..."

    # Change default shell to zsh
    if [ "$SHELL" != "$(which zsh)" ]; then
        chsh -s $(which zsh)
        log_success "Zsh set as default shell. Please log out and log back in for changes to take effect."
    else
        log_success "Zsh is already the default shell."
    fi
}

# Function to install LazyDocker
install_lazydocker() {
    log_info "Installing LazyDocker from AUR..."

    yay -S --noconfirm lazydocker

    log_success "LazyDocker installed."
}

# Function to configure Docker
configure_docker() {
    log_info "Configuring Docker..."

    # Add current user to docker group
    sudo usermod -aG docker $USER

    # Create docker config directory
    sudo mkdir -p /etc/docker

    # Create daemon.json for Docker configuration
    sudo tee /etc/docker/daemon.json > /dev/null <<EOF
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2"
}
EOF

    log_success "Docker configured. User added to docker group."
    log_warning "You need to log out and back in for docker group membership to take effect."
}

# Function to create window manager configs
create_wm_configs() {
    log_info "Creating window manager configurations..."

    # Create config directories
    mkdir -p ~/.config/hypr
    mkdir -p ~/.config/mangowc
    mkdir -p ~/.config/waybar
    mkdir -p ~/.config/rofi
    mkdir -p ~/.config/kitty

    # Hyprland config
    cat > ~/.config/hypr/hyprland.conf <<'EOF'
# Hyprland Configuration

# Monitor configuration
monitor=,preferred,auto,1

# Autostart
exec-once = waybar
exec-once = dunst
exec-once = /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1

# Input configuration
input {
    kb_layout = us
    follow_mouse = 1
    touchpad {
        natural_scroll = yes
    }
    sensitivity = 0
}

# General settings
general {
    gaps_in = 5
    gaps_out = 10
    border_size = 2
    col.active_border = rgba(33ccffee) rgba(00ff99ee) 45deg
    col.inactive_border = rgba(595959aa)
    layout = dwindle
}

# Decoration
decoration {
    rounding = 8
    blur {
        enabled = true
        size = 3
        passes = 1
    }
    drop_shadow = yes
    shadow_range = 4
    shadow_render_power = 3
    col.shadow = rgba(1a1a1aee)
}

# Animations
animations {
    enabled = yes
    bezier = myBezier, 0.05, 0.9, 0.1, 1.05
    animation = windows, 1, 7, myBezier
    animation = windowsOut, 1, 7, default, popin 80%
    animation = border, 1, 10, default
    animation = fade, 1, 7, default
    animation = workspaces, 1, 6, default
}

# Layout
dwindle {
    pseudotile = yes
    preserve_split = yes
}

# Keybindings
$mainMod = SUPER

bind = $mainMod, RETURN, exec, kitty
bind = $mainMod, Q, killactive,
bind = $mainMod SHIFT, E, exit,
bind = $mainMod, E, exec, thunar
bind = $mainMod, V, togglefloating,
bind = $mainMod, D, exec, rofi -show drun
bind = $mainMod, P, pseudo,
bind = $mainMod, J, togglesplit,
bind = $mainMod, F, fullscreen,
bind = $mainMod, B, exec, brave
bind = $mainMod, M, exec, vlc

# Move focus
bind = $mainMod, left, movefocus, l
bind = $mainMod, right, movefocus, r
bind = $mainMod, up, movefocus, u
bind = $mainMod, down, movefocus, d

# Workspaces
bind = $mainMod, 1, workspace, 1
bind = $mainMod, 2, workspace, 2
bind = $mainMod, 3, workspace, 3
bind = $mainMod, 4, workspace, 4
bind = $mainMod, 5, workspace, 5
bind = $mainMod, 6, workspace, 6
bind = $mainMod, 7, workspace, 7
bind = $mainMod, 8, workspace, 8
bind = $mainMod, 9, workspace, 9
bind = $mainMod, 0, workspace, 10

# Move window to workspace
bind = $mainMod SHIFT, 1, movetoworkspace, 1
bind = $mainMod SHIFT, 2, movetoworkspace, 2
bind = $mainMod SHIFT, 3, movetoworkspace, 3
bind = $mainMod SHIFT, 4, movetoworkspace, 4
bind = $mainMod SHIFT, 5, movetoworkspace, 5
bind = $mainMod SHIFT, 6, movetoworkspace, 6
bind = $mainMod SHIFT, 7, movetoworkspace, 7
bind = $mainMod SHIFT, 8, movetoworkspace, 8
bind = $mainMod SHIFT, 9, movetoworkspace, 9
bind = $mainMod SHIFT, 0, movetoworkspace, 10

# Mouse bindings
bindm = $mainMod, mouse:272, movewindow
bindm = $mainMod, mouse:273, resizewindow

# Screenshot
bind = , Print, exec, grim -g "$(slurp)" - | wl-copy
bind = SHIFT, Print, exec, grim - | wl-copy

# Brightness
bind = , XF86MonBrightnessUp, exec, brightnessctl set +5%
bind = , XF86MonBrightnessDown, exec, brightnessctl set 5%-

# Volume
bind = , XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
bind = , XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
bind = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
EOF

    # MangoWC basic config (adjust based on actual MangoWC configuration)
    cat > ~/.config/mangowc/config <<'EOF'
# MangoWC Configuration
# Adjust these settings based on MangoWC documentation

# Default terminal
terminal = kitty

# Default browser
browser = brave

# Keybindings (example - adjust to actual MangoWC syntax)
mod = Super
terminal_key = Return
browser_key = b
launcher_key = d
EOF

    # Waybar config
    cat > ~/.config/waybar/config <<'EOF'
{
    "layer": "top",
    "position": "top",
    "height": 30,
    "modules-left": ["wlr/workspaces"],
    "modules-center": ["clock"],
    "modules-right": ["pulseaudio", "network", "battery", "tray"],
    "wlr/workspaces": {
        "format": "{name}",
        "on-click": "activate"
    },
    "clock": {
        "format": "{:%a %b %d  %H:%M}",
        "tooltip-format": "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>"
    },
    "battery": {
        "format": "{capacity}% {icon}",
        "format-icons": ["", "", "", "", ""]
    },
    "network": {
        "format-wifi": "{essid} ",
        "format-ethernet": "{ifname} ",
        "format-disconnected": "Disconnected ⚠"
    },
    "pulseaudio": {
        "format": "{volume}% {icon}",
        "format-muted": "婢",
        "format-icons": {
            "default": ["", "", ""]
        }
    }
}
EOF

    cat > ~/.config/waybar/style.css <<'EOF'
* {
    border: none;
    border-radius: 0;
    font-family: "DejaVu Sans", monospace;
    font-size: 14px;
    min-height: 0;
}

window#waybar {
    background: rgba(30, 30, 46, 0.9);
    color: #cdd6f4;
}

#workspaces button {
    padding: 0 10px;
    color: #cdd6f4;
}

#workspaces button.active {
    background: #89b4fa;
    color: #1e1e2e;
}

#clock, #battery, #network, #pulseaudio {
    padding: 0 10px;
}
EOF

    # Kitty config
    cat > ~/.config/kitty/kitty.conf <<'EOF'
# Kitty Terminal Configuration

font_family      DejaVu Sans Mono
font_size        11.0
bold_font        auto
italic_font      auto
bold_italic_font auto

background_opacity 0.95

# Color scheme (Catppuccin Mocha)
foreground #cdd6f4
background #1e1e2e
selection_foreground #1e1e2e
selection_background #f5e0dc

# Black
color0 #45475a
color8 #585b70

# Red
color1 #f38ba8
color9 #f38ba8

# Green
color2  #a6e3a1
color10 #a6e3a1

# Yellow
color3  #f9e2af
color11 #f9e2af

# Blue
color4  #89b4fa
color12 #89b4fa

# Magenta
color5  #f5c2e7
color13 #f5c2e7

# Cyan
color6  #94e2d5
color14 #94e2d5

# White
color7  #bac2de
color15 #a6adc8

# Tab bar
tab_bar_edge top
tab_bar_style powerline
tab_powerline_style slanted

# Cursor
cursor_shape block
cursor_blink_interval 0

# Window
remember_window_size  yes
initial_window_width  1200
initial_window_height 800
window_padding_width 4
EOF

    # Create session selector script
    cat > ~/.config/wm-selector.sh <<'EOF'
#!/bin/bash

# Window Manager Selector
echo "Select Window Manager:"
echo "1) MangoWC (Main)"
echo "2) Hyprland (Fallback)"
echo "3) Exit"
read -p "Choice: " choice

case $choice in
    1)
        if command -v mangowc &> /dev/null; then
            exec mangowc
        else
            echo "MangoWC not found, falling back to Hyprland..."
            sleep 2
            exec Hyprland
        fi
        ;;
    2)
        exec Hyprland
        ;;
    3)
        exit 0
        ;;
    *)
        echo "Invalid choice, starting Hyprland..."
        sleep 2
        exec Hyprland
        ;;
esac
EOF
    chmod +x ~/.config/wm-selector.sh

    log_success "Window manager configurations created."
}

# Function to set kitty as default terminal
configure_default_terminal() {
    log_info "Setting Kitty as default terminal..."

    # Set environment variable for bash (if used)
    echo 'export TERMINAL=kitty' >> ~/.bashrc
    echo 'export EDITOR=nvim' >> ~/.bashrc
    echo 'export VISUAL=nvim' >> ~/.bashrc

    # Create desktop entry for default terminal
    mkdir -p ~/.local/share/applications
    cat > ~/.local/share/applications/default-terminal.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Kitty
Exec=kitty
EOF

    log_success "Kitty set as default terminal, nvim as default editor."
}

# Function to enable services
enable_services() {
    log_info "Enabling system services..."

    sudo systemctl enable NetworkManager
    sudo systemctl enable bluetooth
    sudo systemctl enable docker

    log_success "Services enabled."
}

# Function to create Wayland session script
create_wayland_session() {
    log_info "Creating Wayland session script..."

    # Create local bin directory
    mkdir -p ~/.local/bin

    # Create a simple launcher script
    cat > ~/.local/bin/start-wm <<'EOF'
#!/bin/bash
# Wayland WM Launcher

# Set environment variables for Wayland
export XDG_SESSION_TYPE=wayland
export QT_QPA_PLATFORM=wayland
export GDK_BACKEND=wayland
export MOZ_ENABLE_WAYLAND=1

# Start MangoWC by default, fallback to Hyprland
if command -v mangowc &> /dev/null; then
    exec mangowc
else
    exec Hyprland
fi
EOF
    chmod +x ~/.local/bin/start-wm

    # Add instruction for .bash_profile or .zprofile
    cat > ~/.zprofile <<'EOF'
# Auto-start Wayland session on TTY1
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
    exec ~/.local/bin/start-wm
fi
EOF

    log_success "Wayland session script created."
}

# Main installation flow
main() {
    log_info "Starting Arch Linux custom installation..."

    install_base_system
    install_yay
    install_brave
    configure_brave_policies
    configure_brave_wayland
    install_vlc_with_plugins
    install_hyprland
    install_mangowc
    install_lazyvim
    install_starship
    configure_zsh_starship
    install_lazydocker
    configure_docker
    create_wm_configs
    configure_default_terminal
    enable_services
    create_wayland_session
    set_default_shell

    log_success "============================================"
    log_success "Installation completed successfully!"
    log_success "============================================"
    echo
    log_info "Next steps:"
    echo "  1. Reboot your system"
    echo "  2. Log in to your user account"
    echo "  3. Run: ~/.config/wm-selector.sh"
    echo "     Or start directly with: mangowc (or Hyprland)"
    echo "  4. First time running 'nvim' will install LazyVim plugins"
    echo "  5. Zsh is now your default shell (will take effect after logout)"
    echo "  6. Docker group membership will take effect after logout"
    echo "  7. Use 'lazydocker' command for a TUI to manage Docker containers"
    echo
    log_info "Configuration locations:"
    echo "  - Brave policies: /etc/brave/policies/managed/GroupPolicy.json"
    echo "  - Brave Wayland flags: ~/.config/brave-flags.conf"
    echo "  - Hyprland config: ~/.config/hypr/hyprland.conf"
    echo "  - MangoWC config: ~/.config/mangowc/config"
    echo "  - Kitty config: ~/.config/kitty/kitty.conf"
    echo "  - LazyVim config: ~/.config/nvim"
    echo "  - Zsh config: ~/.zshrc"
    echo "  - Starship config: ~/.config/starship.toml"
    echo "  - Docker config: /etc/docker/daemon.json"
    echo
    log_info "Installed software:"
    echo "  - Default shell: Zsh with Starship prompt"
    echo "  - Default terminal: Kitty"
    echo "  - Default editor: LazyVim (nvim)"
    echo "  - Main WM: MangoWC | Fallback WM: Hyprland"
    echo "  - Browser: Brave (with disabled crypto features)"
    echo "  - Media player: VLC (with all codecs and plugins)"
    echo "  - Containers: Docker Engine with LazyDocker TUI"
    echo
}

# Run main installation
main
