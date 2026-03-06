{
  description = "openkrill-helm dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    claude-code.url = "github:general-intelligence-systems/claude-code-nix";
  };

  outputs = { self, nixpkgs, flake-utils, claude-code }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.ruby_3_4
            claude-code.packages.${system}.default
          ];
          shellHook = ''
            export BUNDLE_PATH=".bundler"
            export GEM_PATH=".bundler/ruby/3.4.0"

            export PATH="$PWD/bin:$PATH"
            export PATH=".bundler/ruby/3.4.0/bin:$PATH"
          '';
        };
      });
}
