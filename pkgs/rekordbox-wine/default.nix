{
  pkgs,
  lib,
  ...
}: let
  # https://github.com/MrNorm/rekordbox-wine/issues/10
  # Keep Wine and the patch series together; stock Wine is not equivalent.
  upstream = pkgs.fetchFromGitHub {
    owner = "MrNorm";
    repo = "rekordbox-wine";
    rev = "aa88b513ae08464adcdf95409637fa6c3982bf95";
    hash = "sha256-vxhKOHAQJu+rmJJyesC0R2drb0aick9iNnDsm2q5NIs=";
  };
  version = "11.18";
  staging = pkgs.fetchzip {
    url = "https://github.com/wine-staging/wine-staging/archive/refs/tags/v${version}.tar.gz";
    hash = "sha256-KZCkra0y3XFNrbD2lZ+YUCLyq1POC30Sd4sGCJZuwgQ=";
  };
  addon = name: version: arch: sha256:
    pkgs.fetchurl {
      url = "https://dl.winehq.org/wine/wine-${name}/${version}/wine-${name}-${version}-${arch}.msi";
      inherit sha256;
    };
  gecko32 = addon "gecko" "2.47.4" "x86" "26cecc47706b091908f7f814bddb074c61beb8063318e9efc5a7f789857793d6";
  gecko64 = addon "gecko" "2.47.4" "x86_64" "e590b7d988a32d6aa4cf1d8aa3aa3d33766fdd4cf4c89c2dcc2095ecb28d066f";
  mono = addon "mono" "11.3.0" "x86" "df2dfc1665c2511882e7cabd56eafd0c0a3d94e5a7e86f969277f6c189d418d3";
  source = pkgs.fetchurl {
    url = "https://dl.winehq.org/wine/source/11.x/wine-${version}.tar.xz";
    sha256 = "c6282f6d4daecf11f3ab9f9a2b6c598f67be7e28c363ba2cae8a3c44b611e7a4";
  };
  base =
    (pkgs.callPackage "${pkgs.path}/pkgs/applications/emulators/wine/packages.nix" {
      src =
        source
        // {
          inherit version gecko32 gecko64 mono;
          staging =
            staging
            // {
              inherit version;
              disabledPatchsets = [];
            };
          patches = ["${pkgs.path}/pkgs/applications/emulators/wine/cert-path.patch"];
        };
      useStaging = true;
      alsaSupport = true;
      fontconfigSupport = true;
      openglSupport = true;
      tlsSupport = true;
      gstreamerSupport = true;
      ffmpegSupport = true;
      dbusSupport = true;
      udevSupport = true;
      usbSupport = true;
      x11Support = true;
      xineramaSupport = true;
      embedInstallers = true;
    }).wineWow64;
  runtime = base.overrideAttrs (old: {
    pname = "rekordbox-wine-runtime";
    postPatch =
      (old.postPatch or "")
      + ''
        for p in ${upstream}/upstream/patches/0*.patch; do
          patch -p1 -f --no-backup-if-mismatch < "$p" > patch-result.log
          cat patch-result.log
          while IFS= read -r line; do
            grep -qxF "$(basename "$p") $line" ${upstream}/upstream/patches/reviewed-fuzz.txt
          done < <(grep 'with fuzz' patch-result.log || true)
        done
        python3 ${upstream}/bin/splice-usbhcd.py ${upstream}/upstream/patches/rbw-usbhcd.c .
      '';
    configureFlags =
      old.configureFlags
      ++ [
        "--disable-tests"
        "--with-alsa"
        "--with-usb"
        "--with-udev"
        "--with-x"
        "--with-opengl"
        "--with-gnutls"
        "--with-dbus"
        "--with-fontconfig"
        "--with-freetype"
      ];
    postInstall =
      (old.postInstall or "")
      + ''
        # Only our launcher should appear in the desktop's application menu.
        rm -rf "$out/share/applications"
        ln -s ${gecko32} "$out/share/wine/gecko/wine-gecko-2.47.4-x86.msi"
        grep -E '^#define SONAME_' include/config.h > "$out/.rbw-sonames"
        printf 'wine=${version}\nflavour=staging\n' > "$out/.rbw-runtime"
        mkdir -p verify/packaging verify/upstream
        cp ${upstream}/packaging/verify-tree.sh verify/packaging/
        cp ${upstream}/upstream/wine-runtime.conf verify/upstream/
        substituteInPlace verify/upstream/wine-runtime.conf \
          --replace-fail /usr/lib/rekordbox-wine/wine "$out"
        bash verify/packaging/verify-tree.sh /
      '';
    passthru = (old.passthru or {}) // {inherit upstream;};
  });
  launcher = pkgs.writeShellApplication {
    name = "rekordbox-wine";
    runtimeInputs = [runtime pkgs.coreutils pkgs.findutils pkgs.gnugrep pkgs.util-linux pkgs.python3 pkgs.alsa-utils pkgs.usbutils pkgs.xdg-utils];
    text =
      ''
        export RBW_RUNTIME=${runtime}
        export RBW_AUDIO_SETUP=${./audio-setup.py}
      ''
      + builtins.readFile ./launcher.sh;
  };
in
  launcher.overrideAttrs (old: {
    passthru = (old.passthru or {}) // {inherit runtime;};
    meta =
      (old.meta or {})
      // {
        description = "Isolated patched Wine launcher for experimental rekordbox/FLX4 use";
        platforms = ["x86_64-linux"];
      };
  })
