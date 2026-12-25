# The tmux status line plugin, with one flavour per theme
{
  pkgs,
  lib,
  palettes,
}: let
  flavour = name: c:
    pkgs.writeText "catppuccin-${name}.tmuxtheme" ''
      thm_bg="${c.base}"
      thm_fg="${c.text}"
      thm_cyan="${c.sky}"
      thm_black="${c.mantle}"
      thm_gray="${c.surface0}"
      thm_magenta="${c.mauve}"
      thm_pink="${c.pink}"
      thm_red="${c.red}"
      thm_green="${c.green}"
      thm_yellow="${c.yellow}"
      thm_blue="${c.blue}"
      thm_orange="${c.peach}"
      thm_black4="${c.surface2}"
    '';
in
  pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "catppuccin";
    version = "unstable-2023-01-06";
    src = pkgs.fetchFromGitHub {
      owner = "dreamsofcode-io";
      repo = "catppuccin-tmux";
      rev = "b4e0715356f820fc72ea8e8baf34f0f60e891718";
      sha256 = "sha256-FJHM6LJkiAwxaLd5pnAoF3a7AE1ZqHWoCpUJE0ncCA8=";
    };
    postInstall = lib.concatStrings (lib.mapAttrsToList (name: palette: ''
        cp ${flavour name palette.colors} $target/catppuccin-${name}.tmuxtheme
      '')
      palettes);
  }
