{
  description = "My Happ packages and NixOS module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs = { self, nixpkgs }: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      # Экспортируем сам пакет
      packages.${system}.default = pkgs.callPackage ./default.nix {};
      
      # Экспортируем NixOS-модуль
      nixosModules.happ = import ./module.nix;
    };
}
