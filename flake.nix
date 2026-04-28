{
  description = "paged-out-garden - Paged Out! Issue #9 article: Everybody Needs a Garden Server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            imagemagick
            ghostscript
            poppler-utils
            texlive.combined.scheme-full
          ];
        };
      }
    );
}
