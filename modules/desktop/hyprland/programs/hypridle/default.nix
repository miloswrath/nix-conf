{
  lib,
  pkgs,
  ...
}: let
  # The global shortcut keeps working when Quickshell stops answering ipc calls,
  # which happens after a hot reload fails. Locking twice is harmless.
  lock = pkgs.writeShellScript "qs-solo-lock" ''
    hyprctl dispatch 'hl.dsp.global("qs-solo:lock")'
    ${lib.getExe pkgs.quickshell} -c solo ipc call lock lock
  '';
in {
  home-manager.sharedModules = [
    (_: {
      services.hypridle = {
        enable = true;
        settings = {
          general = {
            ignore_dbus_inhibit = false;
            lock_cmd = "${lock}";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
            inhibit_sleep = 3; # Sleep only once the lockscreen is showing
          };
          # The keep-alive button in the bar pauses all of these
          listener = [
            {
              timeout = 300; # 5 Minutes
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = 360; # 6 Minutes
              on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
              on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
            }
            {
              timeout = 600; # 10 Minutes
              on-timeout = "systemctl suspend";
            }
          ];
        };
      };
    })
  ];
}
