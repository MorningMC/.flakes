{ lib, pkgs, ... }: {
    users.users.morningmc.packages = with pkgs; [
        # Build tools
        gcc
        gnumake

        # JDK 21 & 17 (latest JDK should be enabled by program.java.enabled in Home Manager module)
        (lib.lowPrio jdk21)
        (lib.lowPrio jdk17)

        # Python runtimes
        python3

        # JetBrains IDEs
        jetbrains.idea
        jetbrains.webstorm
        jetbrains.clion

        # Embedded software SDKs
        arduino-cli

        # Utilities
        freerdp # RDP client
        android-tools # Android debugging bridge
        scrcpy # Android remote control
        commitlint # Git commit message style check
    ];

    # Allow the user to access serial TTYs
    users.users.morningmc.extraGroups = [ "dialout" ];

    home-manager.users.morningmc = { config, ... }: {
        programs = {
            # Enable Git
            git = {
                enable = true;
                lfs.enable = true; # Enable Large File Support

                # Use full version of Git to include libsecret credential helper
                package = pkgs.gitFull;

                # Configure Git to sign commits & tags
                signing = {
                    # Use SSH keys for signatures
                    format = "ssh";

                    # Declare the default signing key
                    key = "~/.ssh/git-sign.pem.pub";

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

                    core.hooksPath = config.xdg.configHome + "/scripts/githooks";
                    credential.helper = "libsecret";
                };
            };

            # Enable LazyGit
            lazygit.enable = true;

            # Enable latest JDK as default
            java.enable = true;
            java.package = pkgs.jdk25; # JDK 25 is the current latest
        };

        # Expose all language runtimes to static paths to avoid broken paths in IDEs after system rebuilds
        home.file = {
            # JDKs
            ".local/lib/jdk25".source = pkgs.jdk25;
            ".local/lib/jdk21".source = pkgs.jdk21;
            ".local/lib/jdk17".source = pkgs.jdk17;

            # Python runtimes
            ".local/lib/python3".source = pkgs.python3;
        };
    };
}
