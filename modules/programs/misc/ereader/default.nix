# Ereaders: Zathura (PDF, DjVu, comics, PostScript) + Foliate (EPUB, MOBI, FB2).
# Foliate is GTK4/libadwaita, so it inherits Catppuccin via ~/.config/gtk-4.0/gtk.css
# (modules/themes/Catppuccin). Zathura draws its own UI, so it gets the Catppuccin Mocha palette here.
# Verify defaults with: xdg-mime query default application/pdf (and application/epub+zip)
{pkgs, ...}: {
  home-manager.sharedModules = [
    ({lib, ...}: {
      home.packages = [pkgs.foliate];

      programs.zathura = {
        enable = true;
        package = pkgs.zathura; # mupdf backend + djvu, cb and ps plugins
        options = {
          # Catppuccin Mocha (catppuccin/zathura)
          default-fg = "#CDD6F4";
          default-bg = "#1E1E2E";
          completion-bg = "#313244";
          completion-fg = "#CDD6F4";
          completion-highlight-bg = "#575268";
          completion-highlight-fg = "#CDD6F4";
          completion-group-bg = "#313244";
          completion-group-fg = "#89B4FA";
          statusbar-fg = "#CDD6F4";
          statusbar-bg = "#313244";
          notification-bg = "#313244";
          notification-fg = "#CDD6F4";
          notification-error-bg = "#313244";
          notification-error-fg = "#F38BA8";
          notification-warning-bg = "#313244";
          notification-warning-fg = "#FAE3B0";
          inputbar-fg = "#CDD6F4";
          inputbar-bg = "#313244";
          recolor-lightcolor = "#1E1E2E";
          recolor-darkcolor = "#CDD6F4";
          index-fg = "#CDD6F4";
          index-bg = "#1E1E2E";
          index-active-fg = "#CDD6F4";
          index-active-bg = "#313244";
          render-loading-bg = "#1E1E2E";
          render-loading-fg = "#CDD6F4";
          highlight-color = "rgba(203,166,247,0.5)"; # mauve accent
          highlight-fg = "#CDD6F4";
          highlight-active-color = "rgba(245,194,231,0.5)";

          # QoL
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
