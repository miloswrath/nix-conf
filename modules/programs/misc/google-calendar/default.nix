# Google Calendar for the dashboard: vdirsyncer keeps a local .ics copy and khal
# reads it. Does nothing until you sign in once, the steps are in
# docs/feat/qs-solo/04-google-calendar.md
# Verify: `systemctl --user start vdirsyncer` succeeds, then `khal list` shows events.
_: {
  home-manager.sharedModules = [
    ({config, ...}: let
      secrets = "${config.xdg.configHome}/vdirsyncer";
      token = "${config.xdg.dataHome}/vdirsyncer/google-token";
    in {
      accounts.calendar = {
        basePath = ".local/share/calendars";
        accounts.google = {
          remote.type = "google_calendar";
          vdirsyncer = {
            enable = true;
            # Every calendar of the account
            collections = ["from a"];
            metadata = ["color" "displayname"];
            conflictResolution = "remote wins";
            tokenFile = token;
            clientIdCommand = ["cat" "${secrets}/google-client-id"];
            clientSecretCommand = ["cat" "${secrets}/google-client-secret"];
          };
          khal = {
            enable = true;
            type = "discover";
            # vdirsyncer would upload local changes, so nothing may make any
            readOnly = true;
          };
        };
      };

      programs.vdirsyncer.enable = true;
      services.vdirsyncer = {
        enable = true;
        frequency = "*:0/15";
      };
      # Without a token it would try to open the sign-in page every time
      systemd.user.services.vdirsyncer.Unit.ConditionPathExists = token;

      programs.khal = {
        enable = true;
        # The dashboard relies on these, see quickshell/shell/components/DayEvents.qml
        locale = {
          timeformat = "%H:%M";
          dateformat = "%Y-%m-%d";
          longdateformat = "%Y-%m-%d";
          datetimeformat = "%Y-%m-%d %H:%M";
          longdatetimeformat = "%Y-%m-%d %H:%M";
        };
      };
    })
  ];
}
