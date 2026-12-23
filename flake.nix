{
  description = "Ferrua Rust Lua interpreter development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs { inherit system; };
    in {
      devShells = forAllSystems (system:
        let pkgs = pkgsFor system;
        in assert pkgs.lib.assertMsg
          (pkgs.lib.versionAtLeast pkgs.rustc.version "1.96")
          "Ferrua requires Rust 1.96 or newer";
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              rustc
              cargo
              rustfmt
              clippy
              git
            ];
          };
        });

      packages = forAllSystems (system:
        let pkgs = pkgsFor system;
        in assert pkgs.lib.assertMsg
          (pkgs.lib.versionAtLeast pkgs.rustc.version "1.96")
          "Ferrua requires Rust 1.96 or newer";
        {
          default = pkgs.rustPlatform.buildRustPackage {
            pname = "ferrua";
            version = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).package.version;
            src = ./.;
            cargoLock.lockFile = ./Cargo.lock;
            # Installer integration tests bind a local HTTP listener, which
            # is unavailable in the Nix build sandbox. CI runs the full suite.
            doCheck = false;
            meta.mainProgram = "fer";
          };
        });

      checks = forAllSystems (system: {
        package = self.packages.${system}.default;
      });
    };
}
