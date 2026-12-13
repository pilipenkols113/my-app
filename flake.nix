{
  description = "My custom Nix packages, including Happ";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: {
    # Экспортируем пакет
    packages.x86_64-linux.happ = nixpkgs.legacyPackages.x86_64-linux.callPackage ./pkgs/happ/default.nix {};

    # Экспортируем NixOS-модуль
    nixosModules.happ = import ./pkgs/happ/module.nix;

    # Модуль по умолчанию для удобства
    nixosModule = self.nixosModules.happ;
  };
}
