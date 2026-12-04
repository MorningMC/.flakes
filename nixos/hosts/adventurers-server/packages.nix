{ config, pkgs, ... }: {
    # Declare encrypted secrets used
    age.secrets.nix-serve-private-key.file = ./_secrets/nix-serve-private-key.age;

    services = {
        # Enable OpenSSH daemon to allow remote control
        openssh.enable = true;
        openssh.settings.PasswordAuthentication = false; # Do not allow password login

        # Expose Nix store as a cache server to accelerate builds on remote development
        nix-serve = {
            enable = true;

            # Replace `nix-serve` package with the Haskell alternative. Nix 2.35+ removed the Perl bindings, making the
            # original package unusable.
            package = pkgs.nix-serve-ng;

            # Open firewall ports
            openFirewall = true;

            # Declare the secret key used for signing derivation data
            secretKeyFile = config.age.secrets.nix-serve-private-key.path;
        };
    };

    # Allow NH to diff Nix store closure on remote deployments
    environment.systemPackages = [ pkgs.dix ];
}
