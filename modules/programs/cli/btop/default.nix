{...}: {
  home-manager.sharedModules = [
    ({config, ...}: {
      programs.btop = {
        enable = true;
        # Follows the wallpaper, see modules/themes/dynamic
        settings.color_theme = "current";
      };
      xdg.configFile."btop/themes/current.theme".source =
        config.lib.file.mkOutOfStoreSymlink "${config.xdg.stateHome}/theme/current/btop.theme";
    })
  ];
}
