{ config, pkgs, ... }: {
    # Enable Git
    home-manager.users.morningmc.programs.git = {
        enable = true;
        lfs.enable = true; # Enable Large File Support

        # Use full version of Git to include libsecret credential helper
        package = pkgs.gitFull;

        # Configure Git to sign commits & tags
        signing = {
            # Use SSH keys for signatures
            format = "ssh";

            # Declare the default signing key
            key = "~/.ssh/git_sign.pub";

            # Sign commits & tags by default
            signByDefault = true;

            # Declare the SSH public keys trusted when verifying signed commits & tags
            allowedSigners = builtins.readFile ./git-allowed-signers;
        };

        # Manage Git config with Home Manager
        settings = {
            # Specify user identity information
            user.name = "MorningMC";
            user.email = "git@morningmc.link";

            # Repository-related settings
            init.defaultBranch = "main";
            pull.rebase = true; # Maintain a linear commit history

            # Use libsecret as the Git credential helper
            credential.helper = "libsecret";

            # Register global hooks
            core.hooksPath = config.home-manager.users.morningmc.xdg.configHome + "/scripts/githooks";
        };
    };
}
