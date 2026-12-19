# SoMaro OS

**SoMaro OS 1.00.1 Early Access** is an x86_64 Arch Linux-based live and
installer project built with [Archiso](https://wiki.archlinux.org/title/Archiso).
The intended desktop environment is Hyprland with Waybar, Wofi, SDDM, and a
custom SoMaro visual theme.

> **Project status:** Early Access / work in progress. The repository currently
> contains the Archiso profile and configuration, while the GitHub Actions build
> workflow is still a placeholder. A bootable ISO cannot be produced from this
> repository yet.

## Features

- x86_64 live system and installer profile
- Arch Linux base
- Hyprland Wayland desktop
- SDDM graphical login
- Plymouth boot splash
- GRUB and Syslinux boot options
- BIOS and UEFI support
- NVIDIA legacy fallback and a nomodeset boot mode
- Gaming tools, including Steam, Lutris, RetroArch, and Prism Launcher
- Calamares installation framework
- Development tools for the web, Python, and Neovim workflows
- English interface with Persian font support planned in the package/profile assets

## Repository layout

```text
.github/workflows/    GitHub Actions workflow definitions
profile/
  grub/              GRUB configuration for UEFI and BIOS booting
  syslinux/          Syslinux configuration for BIOS booting
  packages.x86_64    Packages included in the live system
  pacman.conf        Pacman repositories used by the ISO build
  profiledef.sh      Archiso identity, boot, and image settings
LICENSE              MIT license
README.md            Project information
```

## Desktop and system stack

| Area | Components |
| --- | --- |
| Desktop | Hyprland, Waybar, Wofi, Mako |
| Session | SDDM, Hyprlock, Hypridle, Hyprpaper |
| Terminal | Kitty, Zsh, Starship, FZF |
| Graphics | Mesa, Intel VA-API, Vulkan Nouveau |
| Networking | NetworkManager, IWD, Bluetooth, OpenSSH |
| Installation | Calamares and SoMaro branding/configuration packages |
| Audio | PipeWire, WirePlumber, ALSA, Pavucontrol |
| Gaming | Steam, Lutris, RetroArch, Prism Launcher, MangoHud, Gamemode |

## Boot modes

The ISO menu provides separate modes for:

- normal SoMaro installation;
- safe graphics with `nomodeset` for hardware compatibility;
- verbose boot with additional kernel messages;
- UEFI firmware settings where supported;
- restarting or powering off the machine.

## Current development status

The repository includes the initial profile configuration, but the following
work is still required before a complete build is available:

- implement the custom `airootfs` and live-system assets;
- replace the placeholder GitHub Actions build job;
- build and publish the local SoMaro packages used by the profile;
- provide a repeatable local build and asset preparation process;
- test BIOS and UEFI boots on supported hardware.

## Building

Building is not ready until the live-root filesystem, local package repository,
and asset preparation are implemented.

The repository uses the standard Archiso profile format and an x86_64 package
list. On an Arch Linux host with Archiso installed, the intended entry point will
be:

```bash
mkarchiso -v -w work -o out profile
```

Do not use this command as a complete build instruction until the missing assets
and build automation described above are present.

## Contributing

Contributions are welcome. Before submitting a change:

1. keep the project x86_64/Arch Linux architecture and Archiso conventions;
2. avoid adding proprietary or secret package sources;
3. update this README and the relevant profile files when changing hardware,
   desktop, package, or boot requirements;
4. test the profile on an Arch Linux build host when possible.

## License

SoMaro OS configuration and source files in this repository are licensed under
the [MIT License](LICENSE).
