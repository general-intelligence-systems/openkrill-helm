{
  description = "openkrill-helm dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.bundler
            pkgs.ruby_3_3
          ];
          shellHook = ''
            export BUNDLE_PATH=".bundler"
            export GEM_PATH=".bundler/ruby/3.3.0"

            export PATH="$PWD/bin:$PATH"
            export PATH=".bundler/ruby/3.3.0/bin:$PATH"
          '';
        };
      });
}
