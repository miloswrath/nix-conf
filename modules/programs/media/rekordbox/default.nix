{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.rekordbox;
in {
  options.programs.rekordbox = {
    enable = lib.mkEnableOption "experimental rekordbox with patched Wine and a DDJ-FLX4";
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.rekordbox-wine;
      description = "Isolated rekordbox launcher and patched Wine runtime.";
    };
    exclusiveAudio = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Reserve the FLX4 audio device for Wine ALSA instead of desktop PipeWire audio.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
        message = "The pinned rekordbox Wine runtime requires x86_64-linux.";
      }
    ];
    environment.systemPackages = [cfg.package pkgs.alsa-utils pkgs.usbutils];
    security.rtkit.enable = true;
    boot.kernelModules = ["snd_usb_audio" "snd_seq_midi" "ntsync"];
    boot.blacklistedKernelModules = ["snd_seq_dummy"];

    # Must precede 73-seat-late.rules for the active user's ACL to apply.
    services.udev.packages = [
      (pkgs.writeTextDir "lib/udev/rules.d/60-rekordbox-flx4.rules" ''
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2b73", ATTRS{idProduct}=="0045", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTR{idVendor}=="2b73", ATTR{idProduct}=="0045", TAG+="uaccess"
        SUBSYSTEM=="misc", KERNEL=="ntsync", TAG+="uaccess"
      '')
    ];

    services.pipewire.wireplumber.extraConfig = lib.mkIf cfg.exclusiveAudio {
      "52-rekordbox-flx4"."monitor.alsa.rules" = [
        {
          matches = [{"device.name" = "~alsa_card.usb-.*DDJ-FLX4.*";}];
          actions.update-props."device.disabled" = true;
        }
      ];
    };

    home-manager.sharedModules = [
      ({lib, ...}: {
        xdg.desktopEntries.rekordbox-wine = {
          name = "rekordbox (Wine)";
          exec = "${cfg.package}/bin/rekordbox-wine";
          terminal = false;
          categories = ["AudioVideo" "Audio"];
        };
        xdg.desktopEntries.rekordbox-wine-auth = {
          name = "rekordbox sign-in";
          exec = "${cfg.package}/bin/rekordbox-wine --url %u";
          noDisplay = true;
          mimeType = ["x-scheme-handler/rekordboxdj"];
        };
        # Merge just this handler into the user's existing MIME associations.
        # Owning all of mimeapps.list would replace their browser/PDF defaults.
        home.activation.rekordboxMime = lib.hm.dag.entryAfter ["linkGeneration"] ''
          run ${pkgs.xdg-utils}/bin/xdg-mime default rekordbox-wine-auth.desktop x-scheme-handler/rekordboxdj
        '';
      })
    ];

    # Hardware acceptance: Apple Music must actually play on both decks;
    # FLX4 transport/faders must respond; with deck B's fader down, its CUE
    # must reach only the headphones while deck A remains on master RCA.
    # Start at 44.1 kHz / 512 samples, PC MASTER OUT off. See README.md.
  };
}
