{ ... }:
{
  # Virtual machines with QEMU/KVM, managed through virt-manager. UEFI firmware
  # is included. Enable the default network once per machine:
  #   virsh --connect qemu:///system net-autostart default
  #   virsh --connect qemu:///system net-start default
  programs.virt-manager.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    # Virtual TPM, which Windows 11 requires.
    qemu.swtpm.enable = true;
    # Running VMs are saved at shutdown; do not start them again at boot.
    onBoot = "ignore";
  };

  # Manage VMs without a password. Members effectively have root access.
  users.users.stefan.extraGroups = [ "libvirtd" ];
}
