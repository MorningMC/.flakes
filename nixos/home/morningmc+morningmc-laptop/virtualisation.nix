{ config, pkgs, ... }: {
    # Declare encrypted secrets used
    age.secrets.morningmc_container-windows.file = ./_secrets/container-windows.env.age;

    # Declare Windows VM container
    virtualisation.oci-containers.containers.windows = {
        # Declare the container image
        image = "dockurr/windows";
        imageFile = pkgs.dockerTools.pullImage {
            imageName = "dockurr/windows";
            imageDigest = "sha256:16fd7c39a3e48bb946d29c59dc6015942e5b900a1fa5d7e5552053bfc48ee2ea";
            hash = "sha256-2HoDRcvez4eE2u5+95+X5/FdY32vGMvo8uqDobbAQis=";
        };

        # Declare the environment variables
        environment = {
            VERSION = "11"; # Use Windows 11
            RAM_SIZE = "12G"; # Allocate 12 GiB memory maximum
            CPU_CORES = "8"; # Allocate 8 CPU cores maximum
            CPU_FLAGS = "-hypervisor"; # Unset CPU hypervisor flag
        };

        # Include secrets
        environmentFiles = [ config.age.secrets.morningmc_container-windows.path ];

        # Declare devices mapped to the container
        devices = [ "/dev/kvm" "/dev/net/tun" ];

        # Allow the container to access network devices & interfaces
        capabilities.NET_ADMIN = true;

        # Declare volumes mapped to the container
        volumes = [
            "${config.users.users.morningmc.home}/.container/windows/storage:/storage"
            "${config.users.users.morningmc.home}:/shared"
        ];

        # Declare network ports to publish from the container
        ports = [
            # Only publish to localhost to prevent remote access to the VM
            "127.0.0.1:8006:8006"
            "127.0.0.1:3389:3389/tcp"
            "127.0.0.1:3389:3389/udp"
        ];

        # Specify stop grace period
        extraOptions = [ "--stop-timeout=60" ]; # 1 min

        # Prevent starting on machine boot
        autoStart = false;
    };

    # Accept traffics in container bridge interface unconditionally. This is required for VMs inside the containers to
    # access the Internet normally.
    networking.firewall.trustedInterfaces = [
        (if config.virtualisation.oci-containers.backend == "docker" then "docker0" else "podman0")
    ];

    # Enable dynamic CDI configuration for NVIDIA devices
    hardware.nvidia-container-toolkit.enable = config.hardware.nvidia.enabled;
}
