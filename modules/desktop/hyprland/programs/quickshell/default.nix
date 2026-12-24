{
  pkgs,
  username,
  ...
}: let
  # true:  run the QML straight from this repo; saving a file reloads the shell
  # false: run an immutable copy from the Nix store
  live = true;
  repoPath = "/home/${username}/NixOS/modules/desktop/hyprland/programs/quickshell/shell";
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
            "QS_SOLO_WALLPAPERS=/home/${username}/NixOS/modules/themes/wallpapers-ca"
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
