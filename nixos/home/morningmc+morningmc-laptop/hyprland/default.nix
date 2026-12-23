{ lib, pkgs, inputs, ... }: {
    # Enable Hyprland
    programs.hyprland.enable = true;

    home-manager.users.morningmc = { config, ... }: {
        # Manage Hyprland by Home Manager
        wayland.windowManager.hyprland = {
            enable = true;

            # Use system packages. Don't let Home Manager manage them.
            package = null;
            portalPackage = null;

            # Specify configuration type
            configType = "lua"; # Default after Home Manager state version 26.05

            # Include Lua configurations
            extraLuaFiles = let
                # Import helper functions
                replacePkgs = import ../../../lib/replace-pkgs.nix { inherit lib pkgs; };

                # Declare shell scripts used
                google-lens-search = pkgs.writeShellApplication {
                    name = "google-lens-search";
                    text = ./google-lens-search.sh;
                    runtimeInputs = with pkgs; [
                        curl
                        jq
                        xdg-utils

                        config.programs.noctalia.package # Requires Noctalia IPC
                    ];
                };
                ocr-process = pkgs.writers.writePython3Bin "ocr-process" {
                    # Declare Python dependencies
                    libraries = with pkgs.python3Packages; [
                        rapidocr
                        pyperclip
                    ];

                    # Inject Noctalia to PATH
                    makeWrapperArgs = [ "--prefix" "PATH" ":" (lib.getExe config.programs.noctalia.package) ];
                } ./ocr-process.py;
            in
            {
                general = ./general.lua;
                animations = ./animations.lua;
                autostart = ./autostart.lua;
                rules = ./rules.lua;
                keybinds = replacePkgs ./keybinds.lua {
                    inherit google-lens-search ocr-process;
                    inherit (pkgs) hyprpicker hyprshutdown feh;

                    zbarimg = pkgs.zbar;
                    wl-copy = pkgs.wl-clipboard;

                    noctalia = config.programs.noctalia.package;
                    qalculate-qt = config.programs.qalculate.package;
                    wl-kbptr = pkgs.wl-kbptr.overrideAttrs {
                        src = pkgs.fetchFromGitHub {
                            owner = "moverest";
                            repo = "wl-kbptr";
                            rev = "6ef84f398816b7a007ba969047e43d095f332175";
                            hash = "sha256-nprdHawJqZK0zL0XcHuxmJquDLPKjl1z0rx5cRbkDe0=";
                        };
                    };
                };
                monitors = ./monitors.lua;
                gestures = ./gestures.lua;
            };

            # Handle XDG autostart desktop entries
            systemd.enableXdgAutostart = true;
        };

        # Install external Lua plugins
        xdg.configFile."hypr/plugins/split-monitor-workspaces".source = inputs.split-monitor-workspaces;
    };
}
