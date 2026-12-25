# Everything one theme needs, as a directory. The running system reads it through
# ~/.local/state/theme/current, which theme-switch points at the chosen theme.
{
  pkgs,
  lib,
  name,
  palettes,
  tmuxPlugin,
}: let
  inherit (palettes.${name}) borders;
  c = palettes.${name}.colors;
  original = name == "catppuccin";

  gtkOriginal = "catppuccin-mocha-mauve-compact";
  kvantumOriginal = "catppuccin-mocha-mauve";
  gtkName =
    if original
    then gtkOriginal
    else "solo-${name}";
  kvantumName =
    if original
    then kvantumOriginal
    else "solo-${name}";
  iconName =
    if original
    then "Papirus-Dark"
    else "Papirus-${name}";

  gtkSource = "${pkgs.catppuccin-gtk.override {
    variant = "mocha";
    accents = ["mauve"];
    size = "compact";
  }}/share/themes/${gtkOriginal}";
  kvantumSource = "${pkgs.catppuccin-kvantum.override {
    variant = "mocha";
    accent = "mauve";
  }}/share/Kvantum/${kvantumOriginal}";
  papirus = "${pkgs.papirus-icon-theme}/share/icons";

  logoutIcons = ../../desktop/hyprland/programs/wlogout/icons;

  json = file: value: pkgs.writeText file (builtins.toJSON value);

  # "#rrggbb" and an opacity to "rgba(r,g,b,a)"
  rgba = hex: alpha: let
    part = i: toString (lib.fromHexString (builtins.substring i 2 hex));
  in "rgba(${part 1},${part 3},${part 5},${alpha})";

  gradient = colors: "{ colors = { ${lib.concatMapStringsSep ", " (x: ''"rgba(${x})"'') colors} }, angle = 45 }";
  active = gradient borders.active;
  inactive = gradient borders.inactive;

  # The fixed 256 colours, which prompts and command line tools use directly, with
  # most of their saturation removed: "color39 #6f8a96" and so on
  mutedCube =
    lib.concatMapStrings (i: let
      levels = [0 95 135 175 215 255];
      level = n: builtins.elemAt levels (lib.mod n 6);
      rgb = [(level (i / 36)) (level (i / 6)) (level i)];
      grey = (30 * builtins.elemAt rgb 0 + 59 * builtins.elemAt rgb 1 + 11 * builtins.elemAt rgb 2) / 100;
      mute = x: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString ((grey * 80 + x * 20) * 88 / 10000)));
    in "color${toString (i + 16)} #${lib.concatMapStrings mute rgb}\n") (lib.range 0 215);

  lines = format: colors: lib.concatStrings (lib.mapAttrsToList (key: value: "${format key value}\n") colors);

  rofiColors =
    if original
    then {
      background = "#1e1d2f";
      background-alt = "#282839";
      foreground = "#d9e0ee";
      selected = "#7aa2f7";
      active = "#abe9b3";
      urgent = "#f28fad";
    }
    else {
      background = c.base;
      background-alt = c.surface0;
      foreground = c.text;
      selected = c.accent;
      active = c.green;
      urgent = c.red;
    };
  rofi = format: "* {\n${lines (key: value: "  ${key}: ${format value};") rofiColors}}\n";

  text = {
    "hyprland.lua" = ''
      hl.config({
        general = { col = { active_border = ${active}, inactive_border = ${inactive} } },
        group = { col = {
          border_active = ${active},
          border_inactive = ${inactive},
          border_locked_active = ${active},
          border_locked_inactive = ${inactive},
        } },
      })
    '';

    "kitty.conf" =
      lines (key: value: "${key} ${value}") {
        foreground = c.text;
        background = c.base;
        selection_foreground = c.base;
        selection_background = c.rosewater;
        cursor = c.rosewater;
        cursor_text_color = c.base;
        url_color = c.rosewater;
        active_border_color = c.lavender;
        inactive_border_color = c.overlay0;
        bell_border_color = c.yellow;
        active_tab_foreground = c.base;
        active_tab_background = c.accent;
        inactive_tab_foreground = c.subtext1;
        inactive_tab_background = c.surface0;
        tab_bar_background = c.crust;
        mark1_foreground = c.base;
        mark1_background = c.lavender;
        mark2_foreground = c.base;
        mark2_background = c.mauve;
        mark3_foreground = c.base;
        mark3_background = c.sapphire;
        color0 = c.surface1;
        color8 = c.surface2;
        color1 = c.red;
        color9 = c.red;
        color2 = c.green;
        color10 = c.green;
        color3 = c.yellow;
        color11 = c.yellow;
        color4 = c.blue;
        color12 = c.blue;
        color5 = c.pink;
        color13 = c.pink;
        color6 = c.teal;
        color14 = c.teal;
        color7 = c.subtext1;
        color15 = c.subtext0;
      }
      + lib.optionalString (!original) mutedCube;

    # The plugin bakes the colours into the status line, so it has to run again
    "tmux.conf" = ''
      set -g @catppuccin_flavour '${name}'
      run-shell ${tmuxPlugin.rtp}
    '';

    "btop.theme" = lines (key: value: ''theme[${key}]="${value}"'') {
      main_bg = c.base;
      main_fg = c.text;
      title = c.text;
      hi_fg = c.blue;
      selected_bg = c.surface1;
      selected_fg = c.blue;
      inactive_fg = c.overlay1;
      graph_text = c.rosewater;
      meter_bg = c.surface1;
      proc_misc = c.rosewater;
      cpu_box = c.mauve;
      mem_box = c.green;
      net_box = c.maroon;
      proc_box = c.blue;
      div_line = c.overlay0;
      temp_start = c.green;
      temp_mid = c.yellow;
      temp_end = c.red;
      cpu_start = c.teal;
      cpu_mid = c.sapphire;
      cpu_end = c.lavender;
      free_start = c.mauve;
      free_mid = c.lavender;
      free_end = c.blue;
      cached_start = c.sapphire;
      cached_mid = c.blue;
      cached_end = c.lavender;
      available_start = c.peach;
      available_mid = c.maroon;
      available_end = c.red;
      used_start = c.green;
      used_mid = c.teal;
      used_end = c.sky;
      download_start = c.peach;
      download_mid = c.maroon;
      download_end = c.red;
      upload_start = c.green;
      upload_mid = c.teal;
      upload_end = c.sky;
      process_start = c.sapphire;
      process_mid = c.sky;
      process_end = c.mauve;
    };

    "cava" = ''
      [color]
      gradient = 1
      gradient_color_1 = '${c.teal}'
      gradient_color_2 = '${c.sky}'
      gradient_color_3 = '${c.sapphire}'
      gradient_color_4 = '${c.blue}'
      gradient_color_5 = '${c.mauve}'
      gradient_color_6 = '${c.pink}'
      gradient_color_7 = '${c.maroon}'
      gradient_color_8 = '${c.red}'
    '';

    # JSON is valid YAML
    "lazygit.yml" = builtins.toJSON {
      gui = {
        theme = {
          activeBorderColor = [c.blue "bold"];
          inactiveBorderColor = [c.subtext0];
          optionsTextColor = [c.blue];
          selectedLineBgColor = [c.surface0];
          cherryPickedCommitBgColor = [c.surface1];
          cherryPickedCommitFgColor = [c.blue];
          unstagedChangesColor = [c.red];
          defaultFgColor = [c.text];
          searchingActiveBorderColor = [c.yellow];
          authorColors."*" = c.lavender;
        };
      };
    };

    "zathurarc" = lines (key: value: ''set ${key} "${value}"'') {
      default-fg = c.text;
      default-bg = c.base;
      completion-bg = c.surface0;
      completion-fg = c.text;
      completion-highlight-bg = c.surface2;
      completion-highlight-fg = c.text;
      completion-group-bg = c.surface0;
      completion-group-fg = c.blue;
      statusbar-fg = c.text;
      statusbar-bg = c.surface0;
      notification-bg = c.surface0;
      notification-fg = c.text;
      notification-error-bg = c.surface0;
      notification-error-fg = c.red;
      notification-warning-bg = c.surface0;
      notification-warning-fg = c.yellow;
      inputbar-fg = c.text;
      inputbar-bg = c.surface0;
      recolor-lightcolor = c.base;
      recolor-darkcolor = c.text;
      index-fg = c.text;
      index-bg = c.base;
      index-active-fg = c.text;
      index-active-bg = c.surface0;
      render-loading-bg = c.base;
      render-loading-fg = c.text;
      highlight-color = rgba c.mauve "0.5";
      highlight-fg = c.text;
      highlight-active-color = rgba c.pink "0.5";
    };

    "rofi.rasi" = rofi (color: color);
    "rofi-translucent.rasi" = rofi (color:
      if color == rofiColors.foreground
      then color
      else rgba color "80%");

    "wlogout.css" = lines (key: value: "@define-color ${key} ${value};") c;

    "kvantum.kvconfig" = ''
      [General]
      theme=${kvantumName}
    '';

    "gtk-theme-name" = gtkName;
    "icon-theme-name" = iconName;

    # For programs that do their own theming, such as Neovim
    "palette.json" = builtins.toJSON ({inherit name;} // c);
  };
in
  pkgs.runCommand "theme-${name}" {
    nativeBuildInputs = [pkgs.perl pkgs.imagemagick];
    passthru = {inherit kvantumName;};
  } ''
    mkdir -p $out/share/{themes,Kvantum,icons}
    ${lib.concatStrings (lib.mapAttrsToList (file: value: "cp ${pkgs.writeText "theme-file" value} $out/${file}\n") text)}
    gtk=$out/share/themes/${gtkName}
    kvantum=$out/share/Kvantum/${kvantumName}
    icons=$out/share/icons/${iconName}

    # Fixed names for programs that only look the theme up when they start
    ln -s share/themes/${gtkName} $out/gtk
    ln -s share/icons/${iconName} $out/icons

    ${
      if original
      then ''
        ln -s ${gtkSource} $gtk
        ln -s ${kvantumSource} $kvantum
        ln -s ${papirus}/${iconName} $icons
        ln -s ${logoutIcons} $out/wlogout-icons
      ''
      else ''
        # GTK and Qt: the Catppuccin themes in this palette, so both match the shell
        mkdir $gtk $kvantum
        cp -rL --no-preserve=mode ${gtkSource}/{gtk-3.0,gtk-4.0,index.theme} $gtk
        sed -i 's/${gtkOriginal}/${gtkName}/' $gtk/index.theme
        for ext in svg kvconfig; do
          cp --no-preserve=mode ${kvantumSource}/${kvantumOriginal}.$ext $kvantum/${kvantumName}.$ext
        done
        find $gtk $kvantum -type f \( -name '*.css' -o -name '*.svg' -o -name '*.kvconfig' \) -print0 \
          | xargs -0 perl ${./recolor.pl} ${json "from.json" palettes.catppuccin.colors} ${json "to.json" c}

        mkdir $out/wlogout-icons
        for icon in ${logoutIcons}/*.png; do
          magick "$icon" -modulate 90,0 "$out/wlogout-icons/$(basename "$icon")"
        done

        # Icons: Papirus-Dark with its blue folders in grey
        sizes="16 22 24 32 48 64"
        for size in $sizes; do
          source=${papirus}/Papirus/''${size}x$size/places
          mkdir -p $icons/''${size}x$size/places
          for icon in $source/*.svg; do
            target=$(basename "$(readlink -f "$icon")")
            grey=''${target/-blue/-grey}
            if [[ $target == *-blue* && -e $source/$grey ]]; then
              ln -s $source/$grey $icons/''${size}x$size/places/$(basename "$icon")
            fi
          done
        done
        {
          printf '[Icon Theme]\nName=${iconName}\nComment=Papirus-Dark with grey folders\nInherits=Papirus-Dark,breeze-dark,hicolor\nDirectories='
          for size in $sizes; do printf '%sx%s/places,' $size $size; done
          echo
          for size in $sizes; do
            printf '\n[%sx%s/places]\nContext=Places\nSize=%s\nType=Fixed\n' $size $size $size
          done
        } > $icons/index.theme
      ''
    }
  ''
