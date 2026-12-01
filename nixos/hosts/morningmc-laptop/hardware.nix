{ config, lib, inputs, ... }: {
    imports = [
        # Import impermanence module
        inputs.impermanence.nixosModules.default
    ];

    # Declare host platform
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

    boot = {
        # Declare kernel modules included in the initial ramdisk
        initrd.availableKernelModules = [
            "xhci_pci"
            "thunderbolt"
            "nvme"
            "usbhid"
            "usb_storage"
            "sd_mod"
        ];

        # Declare kernel modules to be loaded in the second stage of the boot process
        kernelModules = [ "kvm-intel" "dm-snapshot" ];

        # Declare encrypted disks to be decrypted before the root filesystem is mounted
        initrd.luks.devices.cryptroot.device = "/dev/disk/by-uuid/3a0ea684-ed12-47e2-9321-61488980db12";
        initrd.luks.devices.cryptroot.allowDiscards = true; # Allow TRIM requests
    };

    # Enable hibernation
    powerManagement.enable = true;

    # Declare mount points
    fileSystems = {
        # Impermanent root setup
        "/".fsType = "tmpfs";
        "/".options = [ "mode=755" ];

        # Home directories
        "/home" = {
            device = "/dev/disk/by-uuid/8f9b8527-4c11-48bd-9044-f5a1d180687a";
            fsType = "btrfs";
            options = [ "subvol=@home" "compress-force=zstd" ];
        };

        # Nix store & profiles
        "/nix" = {
            device = "/dev/disk/by-uuid/8f9b8527-4c11-48bd-9044-f5a1d180687a";
            fsType = "btrfs";
            options = [ "subvol=@nix" "compress-force=zstd" "noatime" ];
        };

        # Persistent files across boots
        "/var" = {
            device = "/dev/disk/by-uuid/8f9b8527-4c11-48bd-9044-f5a1d180687a";
            fsType = "btrfs";
            options = [ "subvol=@var" "compress-force=zstd" ];
        };

        # UEFI partition
        "/boot" = {
            device = "/dev/disk/by-uuid/2C57-C59D";
            fsType = "vfat";
            options = [ "fmask=0077" "dmask=0077" ];
        };
    };

    # Declare swap devices mounted
    swapDevices = [
        { device = "/dev/disk/by-uuid/4156c2cb-fb7a-4c19-8e09-b3901cd2b36a"; }
    ];

    # Declare presistent files & directories outside mount points
    environment.persistence."/var/persistent".directories = [
        "/etc/NetworkManager/system-connections"
        "/etc/wpa_supplicant"
    ];
    environment.persistence."/var/persistent".files = [
        "/etc/machine-id"
    ];

    # Enable non-free firmware on devices not recognized by `nixos-generate-config`
    hardware.enableRedistributableFirmware = lib.mkDefault true;
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
