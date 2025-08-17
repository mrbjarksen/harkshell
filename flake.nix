{
  description = "Personal and featureful desktop shell";

  inputs = {
    nixpkgs.url = github:NixOS/nixpkgs/nixos-unstable;
    quickshell = {
      url = git+https://git.outfoxxed.me/outfoxxed/quickshell;
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, quickshell }: let

    forEachSystem = fn:
      nixpkgs.lib.genAttrs
      nixpkgs.lib.platforms.linux
      (system: fn system 
        (import nixpkgs {
          inherit system;
          overlays = [
            (final: prev: { quickshell = quickshell.packages.${system}.default; })
          ];
        })
      );
  in {
    packages = forEachSystem (system: pkgs: rec {
      default = harkshell;
      harkshell = pkgs.writeShellScriptBin "harkshell" ''
        ${pkgs.quickshell}/bin/quickshell --path ${self}
      '';
    });

    devShells = forEachSystem (system: pkgs: rec {
      default = pkgs.mkShell {
        packages = [ pkgs.quickshell pkgs.qt6.qtdeclarative ];
      };
    });
  };
}
