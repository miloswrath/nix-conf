# Ereaders: Zathura (PDF, DjVu, comics, PostScript) + Foliate (EPUB, MOBI, FB2).
# Foliate is GTK4/libadwaita, so it takes its theme from ~/.config/gtk-4.0/gtk.css
# Zathura draws its own UI and includes its colours. Both follow the wallpaper, see modules/themes/dynamic.
# Verify defaults with: xdg-mime query default application/pdf (and application/epub+zip)
{pkgs, ...}: {
  home-manager.sharedModules = [
    ({
      config,
      lib,
      ...
    }: {
      home.packages = [pkgs.foliate];

      programs.zathura = {
        enable = true;
        package = pkgs.zathura; # mupdf backend + djvu, cb and ps plugins
        extraConfig = "include ${config.xdg.stateHome}/theme/current/zathurarc";
        options = {
          font = "JetBrainsMono Nerd Font 11";
          recolor = true; # dark pages by default, toggle with Ctrl+r / i
          recolor-keephue = true;
          selection-clipboard = "clipboard"; # copy selections to the Wayland clipboard
          adjust-open = "best-fit";
          scroll-page-aware = true;
          smooth-scroll = true;
          statusbar-h-padding = 10;
          statusbar-v-padding = 6;
          guioptions = "sv";
          database = "sqlite"; # remember last page per file
          synctex = true;
        };
        mappings = {
          i = "recolor";
          r = "reload";
          R = "rotate";
          D = "toggle_page_mode";
          p = "print";
          "<C-=>" = "zoom in";
          "<C-->" = "zoom out";
        };
      };

      dconf.settings."com/github/johnfactotum/Foliate/viewer/view" = {
        autohide-cursor = true;
      };

      # Set defaults without taking over the whole (unmanaged) mimeapps.list.
      home.activation.ereaderMime = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run ${pkgs.xdg-utils}/bin/xdg-mime default org.pwmt.zathura-pdf-mupdf.desktop \
          application/pdf application/oxps
        run ${pkgs.xdg-utils}/bin/xdg-mime default org.pwmt.zathura-djvu.desktop \
          image/vnd.djvu image/vnd.djvu+multipage
        run ${pkgs.xdg-utils}/bin/xdg-mime default org.pwmt.zathura-cb.desktop \
          application/x-cbz application/x-cbr application/x-cb7 application/vnd.comicbook+zip application/vnd.comicbook-rar
        run ${pkgs.xdg-utils}/bin/xdg-mime default org.pwmt.zathura-ps.desktop \
          application/postscript
        run ${pkgs.xdg-utils}/bin/xdg-mime default com.github.johnfactotum.Foliate.desktop \
          application/epub+zip application/x-mobipocket-ebook application/vnd.amazon.mobi8-ebook \
          application/x-fictionbook+xml application/x-fictionbook
      '';
    })
  ];
}
