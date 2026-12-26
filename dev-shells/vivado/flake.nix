{
  description = "Xilinx Vivado 2016.4 FHS devShell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          problems.handlers = {
            "gtk+".broken = "ignore";
          };
        };
      };
      vivadoFhs = pkgs.buildFHSEnv {
        name = "vivado-2016-4-env";
        targetPkgs = pkgs: (with pkgs; [
          bash
          coreutils
          gcc
          glibc.dev
          zlib
          ncurses5
          libxcrypt-legacy
          libx11
          libxext
          libxrender
          libxtst
          libxi
          libxft
          libxcb
          freetype
          fontconfig
          glib
          gtk2
          libGL
          stdenv.cc.cc.lib
          which
          gnutar
          gzip
          unzip
          nettools
          procps
          iproute2
          util-linux
        ]);
        multiPkgs = pkgs: (with pkgs; [
          zlib
          ncurses5
        ]);
        profile = ''
          export _JAVA_AWT_WM_NONREPARENTING=1
          export LC_ALL=C
          export LD_LIBRARY_PATH="${pkgs.ncurses5}/lib:$LD_LIBRARY_PATH"
          export CPATH="/usr/include:$CPATH"
        '';
        runScript = "bash";
      };
    in {
      devShells.${system}.default = vivadoFhs.env;
    };
}
