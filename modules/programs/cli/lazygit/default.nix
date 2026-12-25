{...}: {
  home-manager.sharedModules = [
    ({config, ...}: {
      home.shellAliases = {
        lg = "lazygit";
      };
      # The second file has the colours and follows the wallpaper, see modules/themes/dynamic
      home.sessionVariables.LG_CONFIG_FILE = "${config.xdg.configHome}/lazygit/config.yml,${config.xdg.stateHome}/theme/current/lazygit.yml";
      programs.lazygit = {
        enable = true;
        settings = {
          git = {
            overrideGpg = true;
          };
        };
      };
    })
  ];
}
