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
        android-tools # Android debugging bridge
        commitlint # Git commit message style check
    ];

    # Allow the user to access serial TTYs
    users.users.morningmc.extraGroups = [ "dialout" ];

    home-manager.users.morningmc.programs = {
        # Enable LazyGit
        lazygit.enable = true;

        # Enable latest JDK as default
        java.enable = true;
        java.package = pkgs.jdk25; # JDK 25 is the current latest
    };

    # Expose all language runtimes to static paths to avoid broken paths in IDEs after system rebuilds
    home-manager.users.morningmc.home.file = {
        # JDKs
        ".local/lib/jdk25".source = pkgs.jdk25;
        ".local/lib/jdk21".source = pkgs.jdk21;
        ".local/lib/jdk17".source = pkgs.jdk17;

        # Python runtimes
        ".local/lib/python3".source = pkgs.python3;
    };
}
