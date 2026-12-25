{...}: {
  home-manager.sharedModules = [
    ({config, ...}: {
      programs.cava = {
        enable = true;
        settings = {
          general = {
            framerate = 60;
            sensitivity = 100; # Default
            autosens = 1;
          };
          # Follows the wallpaper, see modules/themes/dynamic
          color.theme = "'current'";
        };
      };
      xdg.configFile."cava/themes/current".source =
        config.lib.file.mkOutOfStoreSymlink "${config.xdg.stateHome}/theme/current/cava";
    })
  ];
}
