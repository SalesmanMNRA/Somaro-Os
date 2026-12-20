#!/usr/bin/env bash
# SoMaro OS 1.00.1 Early Access - archiso profile
# shellcheck disable=SC2034

iso_name="somaro"
iso_label="SOMARO_1001_EA"
iso_publisher="SoMaro OS <https://github.com/SalesmanMNRA/Somaro-Os>"
iso_application="SoMaro OS 1.00.1 Early Access Installer"
iso_version="1.00.1"
install_dir="somaro"
buildmodes=('iso')
# BIOS: syslinux (isohybrid MBR + El Torito, boot-info-table)
# UEFI: GRUB standalone in appended EFI system partition (El Torito + isohybrid GPT)
bootmodes=('bios.syslinux'
           'uefi.grub')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# zstd level 3, noappend is added by mkarchiso
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')
bootstrap_tarball_compression=()
# quiet + plymouth splash for the SoMaro boot screen
kernel_params_x86_64="quiet splash loglevel=3 nowatchdog console=ttyS0,115200"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-somaro"]="0:0:440"
  ["/etc/sudoers.d/90-live-nopasswd"]="0:0:440"
  ["/etc/polkit-1/rules.d/49-somaro-live.rules"]="0:0:644"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/local/bin"]="0:0:755"
  ["/opt/somaro-repo"]="0:0:755"
  ["/etc/sddm.conf.d"]="0:0:755"
)
