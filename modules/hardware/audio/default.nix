{pkgs, ...}: {
  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  # SIMGOT EW300 DSP (31b2:0111): keep 12 USB transfers queued instead of 6
  # (~32 ms instead of ~16 ms) against buzzing and pitch wavering.
  # Applied when the headphones are plugged in after the module option is set.
  # Verify: cat /sys/module/snd_usb_audio/parameters/quirk_flags
  boot.extraModprobeConfig = ''
    options snd_usb_audio quirk_flags=31b2:0111:playback_urb_fixup
  '';
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 256;
        "default.clock.min-quantum" = 256;
        # Let apps that ask for bigger buffers (music, video) have them
        "default.clock.max-quantum" = 1024;
        # Optional: prevent rate switching
        #"default.clock.allowed-rates" = [ 48000 ];
      };
    };
    wireplumber = {
      enable = true;

      configPackages = [
        (pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/11-bluetooth-policy.conf" ''
          bluetooth.autoswitch-to-headset-profile = false
        '')
        # SIMGOT EW300 DSP is a full-speed USB dongle with an ADAPTIVE playback
        # endpoint, so it depends on steady delivery. Give it ~21 ms of extra
        # headroom against buzzing during playback.
        # - Match node.name: api.alsa.* set on the card (device.name) never
        #   reaches the playback node.
        # - Leave period-size alone: a larger period makes snd-usb-audio queue
        #   fewer, bigger transfers (3 instead of 6 at 1024).
        # Verify: pw-dump | grep api.alsa.headroom (1152 = 1024 + one period)
        (pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/51-simgot-ew300-alsa.conf" ''
          monitor.alsa.rules = [
            {
              matches = [
                { node.name = "~alsa_output.usb-LE_XIAN_SIMGOT_EW300_DSP.*" }
              ]
              actions = {
                update-props = {
                  api.alsa.headroom = 1024
                }
              }
            }
          ]
        '')
      ];
    };
  };
}
