
profile_lumen() {
    profile_standard

    profile_abbrev="lumen"
    title="Lumen"
    desc="Lumen: Alpine + Sway, escuro e minimalista"
    arch="x86_64"
    kernel_flavors="lts"
    kernel_cmdline="console=tty1 quiet loglevel=3"
    hostname="lumen"
    apkovl="genapkovl-lumen.sh"

    apks="$apks
        eudev udev-init-scripts udev-init-scripts-openrc
        seatd dbus agetty
        sway swaybg swayidle swaylock foot waybar wofi mako
        grim slurp wl-clipboard
        mesa-dri-gallium mesa-egl mesa-gbm libinput
        pipewire pipewire-pulse wireplumber pipewire-alsa
        networkmanager networkmanager-wifi networkmanager-tui
        font-inter font-jetbrains-mono font-awesome
        nano htop
        nodejs npm libgcc libstdc++ ripgrep git
    "
}
