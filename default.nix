{ pkgs ? import <nixpkgs> {} }:

pkgs.stdenv.mkDerivation rec {
  pname = "happ";
  version = "4.1.3"; # Если версия обновится, поменяйте здесь и в ссылке ниже

  src = pkgs.fetchurl {
    url = "https://github.com/Happ-proxy/happ-desktop/releases/download/${version}/Happ.linux.x64.deb";
    # ВНИМАНИЕ: Эту строчку нужно будет заменить!
    # Как получить правильный хэш, написано в конце инструкции.
    hash = "sha256-MuVD7HlLw2XmCbTU91jPUrsxPwY7l7q7gomcIJ6a8CI="; 
  };

  nativeBuildInputs = with pkgs; [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  # Базовые библиотеки, которые нужны приложению при запуске
  buildInputs = with pkgs; [
    stdenv.cc.cc.lib
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libGL
    libnotify
    libpulseaudio
    libxkbcommon
    nspr
    nss
    pango
    systemd
    xorg.libX11
    xorg.libXcomposite
    xorg.libXdamage
    xorg.libXext
    xorg.libXfixes
    xorg.libXrandr
    xorg.libxcb
  ];

  # КЛЮЧЕВОЕ ИСПРАВЛЕНИЕ: Распаковываем .deb правильной утилитой
  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    
    mkdir -p $out/bin $out/opt $out/share
    cp -r opt/happ $out/opt/
    
    # Копируем ярлыки и иконки из .deb в NixOS
    if [ -d usr/share ]; then
      cp -r usr/share/* $out/share/
    fi
    
    # Патчим ярлык, чтобы он указывал на правильный путь в Nix
    if [ -f $out/share/applications/happ.desktop ]; then
      substituteInPlace $out/share/applications/happ.desktop \
        --replace "/opt/happ/bin/Happ" "$out/bin/happ" || true
    elif [ -f $out/share/applications/Happ.desktop ]; then
      substituteInPlace $out/share/applications/Happ.desktop \
        --replace "/opt/happ/bin/Happ" "$out/bin/happ" || true
    fi
    
    # Создаем обертку (wrapper) для запуска GUI приложения из консоли
    makeWrapper $out/opt/happ/bin/Happ $out/bin/happ \
      --prefix LD_LIBRARY_PATH : $out/opt/happ/lib
      
    # Симлинк для фонового демона
    if [ -f $out/opt/happ/bin/happd ]; then
      ln -s $out/opt/happ/bin/happd $out/bin/happd
    fi
    
    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Happ Proxy Client";
    platforms = platforms.linux;
  };
}
