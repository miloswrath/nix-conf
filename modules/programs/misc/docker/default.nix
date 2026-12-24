# Docker that only runs what it is told to.
#
# The daemon starts on the first docker command, not at boot. Containers come
# back by themselves only when they are listed in autostartContainers.
#
# Verify: after a reboot, `systemctl is-active docker` is inactive, and a
# container created with --restart=always is still stopped after `docker ps`.
{
  lib,
  pkgs,
  username,
  ...
}: let
  # Container names to start at boot. A non-empty list starts Docker at boot.
  autostartContainers = [];

  # Docker restarts containers that have a restart policy whenever the daemon
  # starts. Clearing the policy before shutdown prevents that; the check after
  # startup catches what a crash or power loss left behind.
  policy = pkgs.writeShellApplication {
    name = "docker-autostart-policy";
    runtimeInputs = [pkgs.docker pkgs.coreutils];
    text = ''
      mode=$1
      allowed=" ${lib.concatStringsSep " " autostartContainers} "

      # Unset when the daemon died by itself, there is nothing to talk to then
      [ -n "''${MAINPID:-}" ] || exit 0
      daemon_started=$(stat -c %Y "/proc/$MAINPID")

      docker ps --all --quiet | while read -r id; do
        info=$(docker inspect --format '{{.Name}} {{.HostConfig.RestartPolicy.Name}} {{.Created}}' "$id") || continue
        read -r name restart created <<< "$info"
        name=''${name#/}

        if [[ "$allowed" == *" $name "* ]]; then
          if [ "$mode" = start ]; then docker start "$id" || true; fi
          continue
        fi

        case $restart in
          always | unless-stopped | on-failure) ;;
          *) continue ;;
        esac

        # Created by the command that just woke the daemon
        if [ "$mode" = start ] && [ "$(date -d "$created" +%s)" -ge "$daemon_started" ]; then
          continue
        fi

        docker update --restart=no "$id" || true
        if [ "$mode" = start ]; then docker stop "$id" || true; fi
      done
    '';
  };
in {
  virtualisation.docker = {
    enable = true;
    enableOnBoot = autostartContainers != [];
    # Containers stop together with the daemon
    liveRestore = false;
    # Published ports bypass the NixOS firewall, so keep them on this machine
    # unless a container asks for another address. The first setting covers the
    # default network, the second one networks made by users and compose.
    daemon.settings = {
      ip = "127.0.0.1";
      default-network-opts.bridge."com.docker.network.bridge.host_binding_ipv4" = "127.0.0.1";
    };
  };

  # The leading - keeps a failed check from taking the daemon down with it
  systemd.services.docker.serviceConfig = {
    ExecStartPost = ["-${lib.getExe policy} start"];
    ExecStop = ["-${lib.getExe policy} stop"];
  };

  # Same as root access while Docker is running
  users.users.${username}.extraGroups = ["docker"];
}
