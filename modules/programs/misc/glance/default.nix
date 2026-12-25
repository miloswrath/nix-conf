# Glance dashboard: http://127.0.0.1:8280
# Runs as a native hardened systemd service (no container). Glance only fetches widget
# data on page load when a cache entry has expired, so idle CPU is ~0; the limits below
# keep the Go runtime small and stop it from competing with foreground work.
# Verify: `systemctl status glance` and `systemd-cgtop -1 | grep glance`.
{
  lib,
  username,
  ...
}: let
  # Themes follow the wallpaper. theme-switch (modules/themes/dynamic) writes the
  # theme's name to this folder, the page reads it and picks the matching preset.
  themeDir = "/run/theme";
  palettes = lib.importJSON ../../../desktop/hyprland/programs/quickshell/shell/config/palettes.json;

  # "#rrggbb" to the "hue saturation lightness" Glance wants
  hsl = hex: let
    part = i: lib.fromHexString (builtins.substring i 2 hex) / 255.0;
    r = part 1;
    g = part 3;
    b = part 5;
    high = lib.max r (lib.max g b);
    low = lib.min r (lib.min g b);
    delta = high - low;
    sum = high + low;
    hue =
      if delta == 0
      then 0
      else if high == r
      then
        (g - b)
        / delta
        + (
          if g < b
          then 6
          else 0
        )
      else if high == g
      then (b - r) / delta + 2
      else (r - g) / delta + 4;
    saturation =
      if delta == 0
      then 0
      else if sum > 1
      then delta / (2 - sum)
      else delta / sum;
    round = x: toString (builtins.floor (x + 0.5));
  in "${round (hue * 60)} ${round (saturation * 100)} ${round (sum * 50)}";

  theme = {colors, ...}: {
    background-color = hsl colors.base;
    contrast-multiplier = 1.2;
    primary-color = hsl colors.accent;
    positive-color = hsl colors.green;
    negative-color = hsl colors.red;
  };
  googleNews = query: "https://news.google.com/rss/search?q=${query}&hl=en-US&gl=US&ceid=US:en";
  bookmark = title: url: {inherit title url;};
in {
  services.glance = {
    enable = true;
    openFirewall = false;
    settings = {
      server = {
        host = "127.0.0.1";
        port = 8280;
        assets-path = themeDir;
      };

      # Glance never refreshes on its own; widgets only refetch when the page is requested
      # and their cache has expired. Reload hourly, but only while the tab is visible, and
      # as soon as the network comes back (e.g. after a captive portal).
      document.head = ''
        <!-- The wallpaper picks the theme. disable-picker would turn off the presets too. -->
        <style>.theme-picker { display: none !important; }</style>
        <script>
          (() => {
            const due = Date.now() + 60 * 60 * 1000;
            const tick = () => { if (Date.now() >= due && !document.hidden) location.reload(); };
            setInterval(tick, 60 * 1000);
            document.addEventListener("visibilitychange", tick);
            window.addEventListener("online", () => location.reload());
          })();

          // Follow the system theme while the tab is visible
          (() => {
            const root = document.documentElement;
            let busy = false;
            const sync = async () => {
              if (busy || document.hidden) return;
              busy = true;
              try {
                const response = await fetch("/assets/name", {cache: "no-store"});
                const name = response.ok ? (await response.text()).trim() : "";
                if (name && name !== root.dataset.theme) {
                  // Also sets the cookie, so the next page load starts with this theme
                  const change = await fetch("/api/set-theme/" + name, {method: "POST"});
                  if (change.ok) {
                    document.getElementById("theme-style").textContent = await change.text();
                    root.dataset.theme = name;
                    root.dataset.scheme = change.headers.get("X-Scheme");
                  }
                }
              } catch {}
              busy = false;
            };
            sync();
            setInterval(sync, 2000);
            document.addEventListener("visibilitychange", sync);
          })();
        </script>
      '';

      theme =
        theme palettes.catppuccin
        // {
          presets = lib.mapAttrs (_: theme) palettes;
        };

      pages = [
        {
          name = "Home";
          columns = [
            {
              size = "small";
              widgets = [
                {
                  type = "clock";
                  hour-format = "12h";
                }
                {
                  type = "calendar";
                  first-day-of-week = "sunday";
                }
                {
                  type = "weather";
                  location = "Chicago, Illinois, United States";
                  units = "imperial";
                  hour-format = "12h";
                }
                {
                  type = "markets";
                  cache = "30m";
                  markets = [
                    {
                      symbol = "XMR-USD";
                      name = "Monero";
                    }
                    {
                      symbol = "^GSPC";
                      name = "S&P 500";
                    }
                    {
                      symbol = "SNX";
                      name = "TD SYNNEX";
                    }
                  ];
                }
              ];
            }
            {
              size = "full";
              widgets = [
                {
                  type = "search";
                  search-engine = "https://search.brave.com/search?q={QUERY}";
                  autofocus = true;
                }
                {
                  type = "bookmarks";
                  groups = [
                    {
                      title = "AI";
                      links = [
                        (bookmark "Claude" "https://claude.ai")
                        (bookmark "ChatGPT" "https://chatgpt.com")
                        (bookmark "Anthropic Console" "https://console.anthropic.com")
                        (bookmark "OpenAI Platform" "https://platform.openai.com")
                        (bookmark "Hugging Face" "https://huggingface.co")
                        (bookmark "OpenRouter" "https://openrouter.ai")
                      ];
                    }
                    {
                      title = "Dev / Nix";
                      links = [
                        (bookmark "GitHub" "https://github.com")
                        (bookmark "GitLab" "https://gitlab.com")
                        (bookmark "MyNixOS" "https://mynixos.com")
                        (bookmark "NixOS Discourse" "https://discourse.nixos.org")
                        (bookmark "Figma" "https://www.figma.com")
                      ];
                    }
                    {
                      title = "UIowa";
                      links = [
                        (bookmark "MyUI" "https://myui.uiowa.edu")
                        (bookmark "Outlook" "https://outlook.office.com")
                        (bookmark "REDCap" "https://redcap.icts.uiowa.edu")
                        (bookmark "Time & HR" "https://time.hr.uiowa.edu")
                      ];
                    }
                    {
                      title = "Daily";
                      links = [
                        (bookmark "Gmail" "https://mail.google.com")
                        (bookmark "YouTube" "https://www.youtube.com")
                        (bookmark "instagram" "https://instagram.com")
                      ];
                    }
                  ];
                }
                {
                  type = "group";
                  widgets = [
                    {
                      type = "rss";
                      title = "AI";
                      cache = "1h";
                      limit = 20;
                      collapse-after = 6;
                      feeds = [
                        {url = "https://simonwillison.net/atom/everything/";}
                        {url = "https://openai.com/news/rss.xml";}
                        {url = "https://huggingface.co/blog/feed.xml";}
                        {url = "https://www.latent.space/feed";}
                        {url = "https://news.smol.ai/rss.xml";}
                      ];
                    }
                    {
                      type = "rss";
                      title = "Linux / Nix";
                      cache = "1h";
                      limit = 20;
                      collapse-after = 6;
                      feeds = [
                        {url = "https://discourse.nixos.org/c/announcements/8.rss";}
                        {url = "https://weekly.nixos.org/feeds/all.rss.xml";}
                        {url = "https://www.phoronix.com/rss.php";}
                        {url = "https://lwn.net/headlines/rss";}
                      ];
                    }
                    {
                      type = "rss";
                      title = "Tech";
                      cache = "1h";
                      limit = 20;
                      collapse-after = 6;
                      feeds = [
                        {url = "https://lobste.rs/rss";}
                        {url = "https://feeds.arstechnica.com/arstechnica/index";}
                        {url = "https://www.theverge.com/rss/index.xml";}
                      ];
                    }
                    {
                      type = "rss";
                      title = "Distribution";
                      cache = "1h";
                      limit = 20;
                      collapse-after = 6;
                      feeds = [
                        {
                          url = googleNews "%22TD+SYNNEX%22+OR+%22Ingram+Micro%22+OR+%22Arrow+Electronics%22+OR+Avnet+OR+%22Exclusive+Networks%22+when:7d";
                          title = "Distributors";
                        }
                        {url = "https://www.crn.com/news/channel-programs/rss.xml";}
                        {url = "https://www.channele2e.com/feed";}
                      ];
                    }
                    {
                      type = "rss";
                      title = "Palantir / FDE";
                      cache = "1h";
                      limit = 20;
                      collapse-after = 6;
                      feeds = [
                        {url = "https://blog.palantir.com/feed";}
                        {
                          url = googleNews "Palantir+when:7d";
                          title = "Palantir news";
                        }
                        {
                          url = googleNews "%22forward+deployed+engineer%22+OR+%22forward-deployed+engineering%22";
                          title = "FDE";
                        }
                      ];
                    }
                  ];
                }
                {
                  type = "hacker-news";
                  limit = 15;
                  collapse-after = 5;
                  cache = "1h";
                }
              ];
            }
            {
              size = "small";
              widgets = [
                {
                  type = "releases";
                  cache = "1h";
                  show-source-icon = true;
                  collapse-after = 6;
                  repositories = [
                    "hyprwm/Hyprland"
                    "Gerg-L/spicetify-nix"
                    "anthropics/claude-code"
                    "openai/codex"
                    "kovidgoyal/kitty"
                    "sxyazi/yazi"
                    "glanceapp/glance"
                  ];
                }
                # These repos don't publish GitHub releases, so track commits instead
                {
                  type = "rss";
                  title = "Upstream commits";
                  cache = "1h";
                  limit = 10;
                  collapse-after = 4;
                  feeds = [
                    {
                      url = "https://github.com/miloswrath/nixvim-but-worse/commits/master.atom";
                      title = "nixvim-but-worse";
                    }
                    {
                      url = "https://github.com/miloswrath/nix-conf/commits/main.atom";
                      title = "nix-conf";
                    }
                  ];
                }
              ];
            }
          ];
        }
      ];
    };
  };

  systemd.tmpfiles.rules = ["d ${themeDir} 0755 ${username} users -"];

  systemd.services.glance = {
    # Keep the Go runtime to one OS thread and trigger GC early so RSS stays small
    environment = {
      GOMAXPROCS = "1";
      GOMEMLIMIT = "40MiB";
      GOGC = "50";
    };
    serviceConfig = {
      MemoryHigh = "64M"; # start reclaiming here (measured peak ~45M while parsing feeds)
      MemoryMax = "96M"; # hard ceiling
      MemorySwapMax = "0";
      CPUQuota = "25%";
      CPUWeight = 20;
      IOWeight = 20;
      Nice = 10;
      CPUSchedulingPolicy = "batch";
      IOSchedulingClass = "idle";
      TasksMax = 64;
    };
  };
}
