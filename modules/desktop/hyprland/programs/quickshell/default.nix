{
  pkgs,
  username,
  ...
}: let
  # true:  run the QML straight from this repo; saving a file reloads the shell
  # false: run an immutable copy from the Nix store
  live = true;
  repoPath = "/home/${username}/NixOS/modules/desktop/hyprland/programs/quickshell/shell";
  wallpaperDir = "/home/${username}/NixOS/modules/themes/wallpapers-ca";
  themes = builtins.attrNames (builtins.fromJSON (builtins.readFile ./shell/config/palettes.json));
  # The originals are local, Git-ignored files. Cache previews outside the flake.
  thumbnails = pkgs.writeShellApplication {
    name = "qs-wallpaper-thumbnails";
    runtimeInputs = [pkgs.coreutils pkgs.imagemagick];
    text = ''
      umask 077
      shopt -s nullglob nocaseglob
      cache="''${XDG_CACHE_HOME:-$HOME/.cache}/qs-solo/thumbnails"
      cd "${wallpaperDir}"
      for image in */*.{png,jpg,jpeg,webp}; do
        preview="$cache/$image.png"
        [[ -s "$preview" && ! "$image" -nt "$preview" ]] && continue
        mkdir -p "$(dirname "$preview")"
        tmp=$(mktemp "$cache/.preview.XXXXXXXX")
        if magick -limit thread 1 "./''${image}[0]" -auto-orient -thumbnail 460x -strip "png:$tmp"; then
          mv -f "$tmp" "$preview"
        else
          rm -f "$tmp"
        fi
      done
    '';
  };
  # One Markdown note per day, YYYY-MM-DD.md. Can point into an Obsidian vault.
  calendarPath = "/home/${username}/notes/calendar";
in {
  # Lockscreen, see shell/modules/lock/LockContext.qml. The password service
  # must not include the fingerprint reader, it would block until that times out.
  security.pam.services.qs-solo.fprintAuth = false;
  security.pam.services.qs-solo-fingerprint = {
    unixAuth = false;
    fprintAuth = true;
  };

  home-manager.sharedModules = [
    ({
      config,
      lib,
      ...
    }: {
      home.packages = [pkgs.quickshell];

      xdg.configFile."quickshell/solo".source =
        if live
        then config.lib.file.mkOutOfStoreSymlink repoPath
        else ./shell;

      # The shell can only watch for new notes in a folder that exists
      systemd.user.tmpfiles.rules = ["d ${calendarPath}"];

      systemd.user.services.qs-wallpaper-thumbnails = {
        Unit = {
          Description = "Generate Quickshell wallpaper previews";
          ConditionPathIsDirectory = wallpaperDir;
        };
        Service = {
          Type = "oneshot";
          ExecStart = lib.getExe thumbnails;
          Nice = 15;
        };
        Install.WantedBy = ["graphical-session.target"];
      };

      systemd.user.paths.qs-wallpaper-thumbnails = {
        Unit.Description = "Watch for changes to local wallpapers";
        Path.PathChanged = map (theme: "${wallpaperDir}/${theme}") themes;
        Install.WantedBy = ["graphical-session.target"];
      };

      systemd.user.services.qs-solo = {
        Unit = {
          Description = "Custom Quickshell desktop shell";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };
        Service = {
          Type = "exec";
          ExecStart = "${lib.getExe pkgs.quickshell} -c solo";
          Environment = [
            "QT_QPA_PLATFORM=wayland"
            "QS_ICON_THEME=Papirus-Dark"
            "QS_SOLO_WALLPAPERS=${wallpaperDir}"
            "QS_SOLO_CALENDAR=${calendarPath}"
          ];
          StateDirectory = "qs-solo";
          CacheDirectory = "qs-solo/lyrics";
          # Also covers a crash while locked: the new instance locks again
          Restart = "on-failure";
          RestartSec = 1;
          TimeoutStopSec = 5;
          Slice = "session.slice";
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    })
  ];
}
