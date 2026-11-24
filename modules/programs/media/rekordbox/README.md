# rekordbox with a DDJ-FLX4

Experimental, enabled on `Default` with `programs.rekordbox.enable = true`.
The package builds Wine 11.18 with staging and the pinned
[rekordbox-wine patches](https://github.com/MrNorm/rekordbox-wine/tree/aa88b513ae08464adcdf95409637fa6c3982bf95).
The [FLX4 report](https://github.com/MrNorm/rekordbox-wine/issues/10) used
rekordbox 7.2.18. Apple Music playback and headphone cue remain unverified.
The first build compiles Wine and can take a substantial amount of time.

## Install

1. Include the new files in your Git working tree's index before using a Git
   flake (`git add pkgs/rekordbox-wine modules/programs/media/rekordbox`).
   Alternatively use `--flake path:/home/zak/NixOS#Default` to include untracked files.
2. Build/apply the configuration with `sudo nixos-rebuild switch --flake .#Default`.
3. Reboot once to load `ntsync` and the MIDI modules and omit `snd_seq_dummy`.
   Connect the FLX4's data USB port directly to the computer.
4. Obtain the Windows installer from AlphaTheta. Prefer a legitimately retained
   7.2.18 installer: the success report says 7.2.19 crashes. This package does
   not redistribute rekordbox, fetch arbitrary old installers, or silently
   download the newest version.
5. Run `rekordbox-wine --install /absolute/path/to/Install_rekordbox_x64_7_2_18.exe`.
   Complete the installer and sign in with your own AlphaTheta account.
6. Start `rekordbox-wine` (or the desktop entry). `rekordbox-wine --check`
   lists installation and hardware state without starting a Windows session.

The prefix is `$XDG_DATA_HOME/rekordbox-wine/prefix`, falling back to
`~/.local/share/rekordbox-wine/prefix`. It uses its own runtime; installing or
updating another Wine package does not change it. Setup chooses the ALSA audio
backend, X11/XWayland graphics, Windows 10, WASAPI polling, and a minimum
512-sample rekordbox buffer. Existing larger buffers are preserved and changed
rekordbox settings are backed up alongside the settings file.

The `rekordboxdj://` desktop handler returns browser authentication to this same
prefix without restarting rekordbox. Registering it does not prove Apple Music
authentication or playback works. Use a terminal launch when diagnosing errors.

## Confirm these three things first

In rekordbox PERFORMANCE mode, select the **DDJ-FLX4 WASAPI** device,
**44,100 Hz**, and **512 samples** (or larger if it crackles). Choose the FLX4
**MASTER** pair for master and **PHONES** pair for headphones. Initially turn
**PC MASTER OUT off**. Connect speakers to the FLX4 RCA outputs and wired
headphones to its headphone socket.

1. **Apple Music playback:** sign in, load Apple Music tracks onto both decks,
   and play them together. Confirm audible music and normal playback speed;
   seeing the catalogue or completing login is insufficient.
2. **Controller operation:** FLX4 play/pause, jog wheels, channel faders, and
   crossfader control the corresponding decks and audible master mix.
3. **Independent cue:** leave deck A playing through the speakers. Lower deck
   B's channel fader, start B, select B's headphone CUE, turn the headphone mix
   toward CUE, and raise headphone level. B must be audible in headphones but
   absent from the speakers, while A continues on master. Repeat with A/B
   reversed, then mix for at least ten minutes without dropouts.

## Audio ownership

`programs.rekordbox.exclusiveAudio = true` reserves only the FLX4 audio card
from WirePlumber so Wine can open its ALSA hardware outputs exclusively. The
FLX4 intentionally disappears from desktop audio outputs; laptop audio and
the existing SIMGOT workaround remain available. Set this option to `false`
and rebuild to return the FLX4 to PipeWire, but avoid simultaneous desktop
and Wine use of that card. The rule matches ALSA device names containing
`DDJ-FLX4`; a differently named firmware/device needs the match adjusted.

No WineASIO, global PipeWire rate changes, or vendor Windows kernel drivers are
needed for this initial WASAPI/ALSA experiment. Application settings, account
credentials, hardware behavior, and streaming compatibility cannot be verified
by a Nix build.
