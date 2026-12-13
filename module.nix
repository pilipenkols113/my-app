{ config, lib, pkgs, ... }:

let
  cfg = config.services.happ;
in
{
  options.services.happ = {
    enable = lib.mkEnableOption "Happ VPN service and GUI";
  };

  config = lib.mkIf cfg.enable {
    # Устанавливаем сам пакет в систему
    environment.systemPackages = [ pkgs.happ ];

    # Создаем системный сервис для демона
    systemd.services.happd = {
      description = "Happ Proxy Daemon";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.happ}/bin/happd";
        Restart = "on-failure";
        RestartSec = "5s";
        # Демону нужны права для создания TUN-интерфейса
        # В зависимости от версии, ему может понадобиться запуск от root
        # или специфические capabilities.
        User = "root"; 
      };
    };
  };
}
