{ config, pkgs, lib, ... }:

let
  happ = pkgs.callPackage ./happ.nix {}; # Путь к вашей деривации
in
{
  # Добавляем пакет в системное окружение
  environment.systemPackages = [ happ ];

  # Описываем systemd-сервис для демона happd
  systemd.services.happd = {
    description = "Happ Proxy Daemon";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${happ}/opt/happ/bin/happd";
      Restart = "on-failure";
      RestartSec = "5s";
      # Внимание: этот демон может требовать повышенных привилегий для работы с сетью
      NoNewPrivileges = false; 
      TimeoutStopSec = "10s";
      KillMode = "mixed";
      KillSignal = "SIGTERM";
    };
  };
}
