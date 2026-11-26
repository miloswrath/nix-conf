# Automatic timezone detection, run once per boot.
#
# - auto-timezone-seed: on a fresh install (no /etc/localtime), seeds the
#   fallback `timezone` from flake.nix settings so we never boot into UTC.
# - auto-timezone: after the network is online, looks up the timezone via
#   IP geolocation (tzupdate) and applies it with timedatectl. It is skipped
#   entirely while any VPN is active, since the lookup would report the VPN
#   exit location. There is no timer: it runs once per boot only.
#
# Manual verification:
#   systemctl restart auto-timezone && journalctl -u auto-timezone -b
#   timedatectl   # should show the detected zone
#   With Proton VPN connected, a restart should log "VPN active, skipping".
{
  pkgs,
  timezone,
  ...
}: let
  zoneinfo = "${pkgs.tzdata}/share/zoneinfo";

  autoTimezone = pkgs.writeShellApplication {
    name = "auto-timezone";
    runtimeInputs = with pkgs; [tzupdate networkmanager iproute2 coreutils systemd gnugrep gawk];
    text = ''
      vpn_active() {
        if nmcli -t -f TYPE connection show --active 2>/dev/null | grep -qE '^(vpn|wireguard|tun)$'; then
          return 0
        fi
        if ip -o link show 2>/dev/null | awk -F': ' '{print $2}' | grep -qE '^(tun|tap|wg|proton|pvpn|ppp|ipsec)'; then
          return 0
        fi
        return 1
      }

      tz=""
      for attempt in 1 2 3 4 5 6; do
        if vpn_active; then
          echo "VPN active, skipping timezone detection"
          exit 0
        fi
        if tz=$(tzupdate --print-only --timeout 10 2>/dev/null) && [ -n "$tz" ]; then
          break
        fi
        echo "Lookup attempt $attempt failed, retrying in 10s"
        tz=""
        sleep 10
      done

      if [ -z "$tz" ]; then
        echo "Could not determine timezone; keeping current setting"
        exit 0
      fi

      if [ ! -e "${zoneinfo}/$tz" ]; then
        echo "Lookup returned invalid timezone '$tz'; keeping current setting"
        exit 0
      fi

      # Final guard in case a VPN came up during the lookup
      if vpn_active; then
        echo "VPN became active during lookup, not applying '$tz'"
        exit 0
      fi

      current=$(timedatectl show -p Timezone --value 2>/dev/null || true)
      if [ "$tz" = "$current" ]; then
        echo "Timezone already $tz"
      else
        echo "Changing timezone: ''${current:-unset} -> $tz"
        timedatectl set-timezone "$tz"
      fi
    '';
  };
in {
  time.timeZone = null;

  systemd.services.auto-timezone-seed = {
    description = "Seed fallback timezone if none is set";
    wantedBy = ["sysinit.target"];
    unitConfig.DefaultDependencies = false;
    unitConfig.ConditionPathExists = "!/etc/localtime";
    serviceConfig.Type = "oneshot";
    script = "ln -sf ${zoneinfo}/${timezone} /etc/localtime";
  };

  systemd.services.auto-timezone = {
    description = "Detect timezone from network location (once per boot, skipped on VPN)";
    wantedBy = ["multi-user.target"];
    wants = ["network-online.target"];
    after = ["network-online.target" "NetworkManager-wait-online.service"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${autoTimezone}/bin/auto-timezone";
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
