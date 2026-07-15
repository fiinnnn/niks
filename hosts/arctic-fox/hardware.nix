{
  flake.modules.nixos.host_arctic-fox = {
    lib,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/profiles/qemu-guest.nix")
    ];

    boot = {
      initrd = {
        availableKernelModules = ["ahci" "xhci_pci" "virtio_pci" "virtio_scsi" "sd_mod" "sr_mod"];
        kernelModules = ["dm-snapshot"];
      };
      kernelModules = [];
      extraModulePackages = [];
    };

    networking.useDHCP = lib.mkDefault true;
  };
}
