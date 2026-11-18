{inputs, ...}: {
  # Caelestia shell (Quickshell-based) via its Home Manager module
  home-manager.sharedModules = [
    inputs.caelestia-shell.homeManagerModules.default
    (_: {
      programs.caelestia = {
        enable = true;
        systemd = {
          enable = true; # start from compositor manually
          target = "graphical-session.target";
          environment = [];
        };
        settings = {
          bar.status = {
            showBattery = false;
          };
          paths.wallpaperDir = "~/NixOS/modules/themes/wallpapers-ca";
        };
        extraConfig = builtins.toJSON {
          general = {
            apps = {
              terminal = ["kitty"];
              explorer = ["thunar"];
              playback = ["mpv"];
            };
          };
          appearance = {
            rounding.scale = 0.85;
          };
          # Defaults: thickness 10, rounding 25, smoothing 20.
          # Thinner frame with tighter corners so windows sit closer to the shell.
          border = {
            thickness = 5;
            rounding = 12;
            smoothing = 10;
          };
          background = {
            desktopClock = {
              enable = true;
              position = "bottom-right";
              scale = 1.0;
            };
          };
          bar = {
            clock.showIcon = true;
            status = {
              showAudio = true;
              showMicrophone = true;
            };
            tray.compact = true;
          };
          services = {
            useFahrenheit = false;
            useTwelveHourClock = false;
          };
          launcher = {
            vimKeybinds = true;
          };
          utilities = {
            toasts = {
              nowPlaying.enable = true;
            };
          };
        };
        cli = {
          enable = true; # Also add caelestia-cli to path
          settings = {
            theme.enableGtk = false;
          };
        };
      };
    })
  ];
}
