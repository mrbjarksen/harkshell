{
  description = "Personal and featureful wayland desktop shell";

  inputs = {
    nixpkgs.url = github:NixOS/nixpkgs/nixos-unstable;
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, rust-overlay, ... }@inputs:
    let
      system = "x86_64-linux";
      overlays = [ rust-overlay.overlays.default ];
      pkgs = import nixpkgs { inherit system overlays; };
      rust = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
    in
    {
      packages.${system} = rec {
        default = harkshell;
        harkshell = pkgs.rustPlatform.buildRustPackage {
          pname = "harkshell";
          version = "0.1.0";

          src = ./.;
          cargoLock = {
            lockFile = ./Cargo.lock;
          };

          meta = {
            description = "Personal and featureful Wayland desktop shell";
            homepage = "https://github.com/mrbjarksen/harkshell";
            licence = nixpkgs.lib.licences.mit;
            maintainers = with nixpkgs.lib.maintainers; [ mrbjarksen ];
          };
        };
      };

      devShells.${system}.default = pkgs.mkShell rec {
        buildInputs = with pkgs; [ libxkbcommon libGL wayland ];
        LD_LIBRARY_PATH = "${nixpkgs.lib.makeLibraryPath buildInputs}";
        packages = [ rust ];
      };
    };
}
