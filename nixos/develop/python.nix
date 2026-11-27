{
  description = "Python 3 dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          python313
          uv
          ruff
          pyright
        ];

        # Make uv use this Python instead of downloading its own
        UV_PYTHON = "${pkgs.python313}/bin/python3";
        UV_PYTHON_DOWNLOADS = "never";

        # Native libraries needed by pip/uv wheels such as numpy
        LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
          pkgs.zlib
          pkgs.stdenv.cc.cc.lib
        ];

        shellHook = ''
          export PATH="$PWD/.venv/bin:$PATH"
        '';
      };
    };
}
