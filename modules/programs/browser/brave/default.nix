{pkgs, ...}: {
  # Keep scrolling smooth in power-saver mode. Extend nixpkgs' existing
  # feature list so the wrapper passes a single --disable-features argument.
  nixpkgs.overlays = [
    (_final: prev: {
      brave = prev.brave.overrideAttrs (old: {
        preFixup = prev.lib.replaceString "--disable-features=" "--disable-features=BatterySaverModeFollowsSystemPowerSaver," old.preFixup;
      });
    })
  ];

  environment.systemPackages = [pkgs.brave];
}
