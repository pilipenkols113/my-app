{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.services.happ;
  # Берем пакет напрямую из нашего flake!
  happPkg = inputs.happ-package.packages.${pkgs.system}.default;
in
{
  options.services.happ = {
    enable = lib.mkEnableOption "Happ VPN service and GUI";
  };

  config = lib.mkIf cfg.enable {
    # Добавляем пакет в систему
    environment.systemPackages = [ happPkg ];

    # Создаем системный сервис для демона
    systemd.services.happd = {
      description = "Happ Proxy Daemon";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      
      serviceConfig = {
        Type = "simple";
        ExecStart = "${happPkg}/bin/happd";
        Restart = "on-failure";
        RestartSec = "5s";
        User = "root"; 
      };
    };
  };
}
