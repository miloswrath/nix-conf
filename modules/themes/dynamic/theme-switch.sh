# Usage: theme-switch NAME   (without a name: apply the current theme again)
themes="${XDG_CONFIG_HOME:-$HOME/.config}/theme"
state="${XDG_STATE_HOME:-$HOME/.local/state}/theme"
current="$state/current"

name="${1:-$(basename "$(readlink "$current" || echo catppuccin)")}"
if [[ ! "$name" =~ ^[a-z0-9-]+$ || ! -d "$themes/$name" ]]; then
  echo "theme-switch: unknown theme '$name'" >&2
  exit 1
fi

mkdir -p "$state"
exec 9>"$state/lock"
flock 9

# Swap in one step, so nothing ever sees a missing theme
ln -sfn "$themes/$name" "$state/next"
mv -T "$state/next" "$current"

# Glance runs as a system service and cannot read the home directory
if [[ -w /run/theme ]]; then
  echo "$name" >/run/theme/name
fi

# Everything below only nudges running programs, and none of them has to be running
interface=/org/gnome/desktop/interface
dconf write "$interface/gtk-theme" "'$(cat "$current/gtk-theme-name")'" || true
dconf write "$interface/icon-theme" "'$(cat "$current/icon-theme-name")'" || true

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  hyprctl eval "dofile('$current/hyprland.lua')" >/dev/null || true
fi
pkill -USR1 -u "$UID" -x 'kitty|\.kitty-wrapped' || true
pkill -USR2 -u "$UID" -x 'btop|cava' || true
if tmux has-session 2>/dev/null; then
  tmux source-file "$current/tmux.conf" || true
fi
