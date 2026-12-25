# System theme that follows the wallpaper: a wallpaper in wallpapers-ca/<theme>/
# selects <theme>. To add one, add its palette to
# quickshell/shell/config/palettes.json, rebuild, and create the folder.
#
# ~/.config/theme/<theme>        everything a theme needs, built by Nix
# ~/.local/state/theme/current   the theme in use, set by `theme-switch <theme>`
# Programs read their colours through `current`, so switching needs no rebuild.
# GTK4 and Qt programs only read them at startup, reopen those after a switch.
{
  pkgs,
  lib,
  ...
}: let
  palettes = lib.importJSON ../../desktop/hyprland/programs/quickshell/shell/config/palettes.json;
  tmuxPlugin = import ./tmux.nix {inherit pkgs lib palettes;};
  themes = lib.mapAttrs (name: _: import ./build.nix {inherit pkgs lib name palettes tmuxPlugin;}) palettes;

  theme-switch = pkgs.writeShellApplication {
    name = "theme-switch";
    # hyprctl comes from the session, it has to match the running Hyprland
    runtimeInputs = with pkgs; [coreutils dconf procps tmux util-linux];
    text = builtins.readFile ./theme-switch.sh;
  };

  # GTK finds themes and icons by name in the profile's share directory
  share = theme:
    pkgs.runCommand "${theme.name}-share" {} ''
      mkdir -p $out/share/{themes,icons}
      cp -rs --no-preserve=mode ${theme}/share/themes/. $out/share/themes
      if [ ! -e ${pkgs.papirus-icon-theme}/share/icons/$(cat ${theme}/icon-theme-name) ]; then
        cp -rs --no-preserve=mode ${theme}/share/icons/. $out/share/icons
      fi
    '';
in {
  home-manager.sharedModules = [
    ({
      config,
      lib,
      ...
    }: let
      current = file: config.lib.file.mkOutOfStoreSymlink "${config.xdg.stateHome}/theme/current/${file}";
    in {
      home.packages = [theme-switch pkgs.papirus-icon-theme] ++ map share (lib.attrValues themes);

      # Only for a fresh install, after that the wallpaper decides
      home.activation.initialTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
        if [ ! -e "${config.xdg.stateHome}/theme/current" ]; then
          run mkdir -p "${config.xdg.stateHome}/theme"
          run ln -sfn "${config.xdg.configHome}/theme/catppuccin" "${config.xdg.stateHome}/theme/current"
        fi
      '';

      qt = {
        enable = true;
        platformTheme.name = "gtk3";
        style.name = "kvantum";
      };
      gtk = {
        enable = true;
        # Resolved through `current`. theme-switch sets the real name on top of
        # this, because running programs only reload when the name changes.
        theme.name = "theme-current";
        iconTheme.name = "theme-current";
        gtk3.extraConfig."gtk-application-prefer-dark-theme" = "1";
        gtk4.theme = null;
        gtk4.extraConfig."gtk-application-prefer-dark-theme" = "1";
      };
      dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

      home.pointerCursor = {
        enable = true;
        gtk.enable = true;
        x11.enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      xdg.dataFile = {
        "themes/theme-current".source = current "gtk";
        "icons/theme-current".source = current "icons";
      };
      xdg.configFile =
        {
          "gtk-4.0/assets".source = current "gtk/gtk-4.0/assets";
          "gtk-4.0/gtk.css".source = current "gtk/gtk-4.0/gtk.css";
          "gtk-4.0/gtk-dark.css".source = current "gtk/gtk-4.0/gtk-dark.css";
          "Kvantum/kvantum.kvconfig".source = current "kvantum.kvconfig";
        }
        // lib.concatMapAttrs (name: theme: {
          "theme/${name}".source = theme;
          "Kvantum/${theme.kvantumName}".source = "${theme}/share/Kvantum/${theme.kvantumName}";
        })
        themes;
    })
  ];
}
