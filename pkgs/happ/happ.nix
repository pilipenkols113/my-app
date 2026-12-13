{ pkgs ? import <nixpkgs> {} }:

pkgs.stdenv.mkDerivation rec {
  pname = "happ";
  version = "4.1.3"; # Укажите актуальную версию

  src = pkgs.fetchurl {
    url = "https://github.com/Happ-proxy/happ-desktop/releases/download/${version}/Happ.linux.x64.deb";
    # Хэш можно получить командой: nix-prefetch-url --type sha256 <URL>
    hash = "sha256-MuVD7HlLw2XmCbTU91jPUrsxPwY7l7q7gomcIJ6a8CI"; 
  };

  # Инструменты, необходимые во время сборки
  nativeBuildInputs = with pkgs; [
    autoPatchelfHook # Автоматически исправляет пути к библиотекам
    dpkg             # Для распаковки .deb
  ];

  # Библиотеки, которые нужны приложению во время работы
  buildInputs = with pkgs; [
    stdenv.cc.cc.lib # libstdc++
    libGL
    libxcb
    libz
    fontconfig
    freetype
    libgpg-error
    e2fsprogs        # Для libcom_err
    openssl
    # При необходимости добавьте другие библиотеки, которые запросит autoPatchelfHook
  ];

  # Распаковка .deb файла
  unpackPhase = ''
    runHook preUnpack
    ar x $src
    tar xf data.tar.xz
    runHook postUnpack
  '';

  # Установка файлов в $out
  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp -r usr/share $out/
    cp -r opt/ $out/
    # Создаем симлинк для удобного запуска
    ln -s ../opt/happ/bin/Happ $out/bin/happ
    
    # Исправляем проблему с динамической загрузкой OpenSSL (из примера на Discourse)
    ln -s ${pkgs.openssl.out}/lib/libcrypto.so $out/opt/happ/lib/
    ln -s ${pkgs.openssl.out}/lib/libssl.so $out/opt/happ/lib/
    
    # Удаляем сломанный плагин Wayland, если он есть (частая проблема)
    rm -f $out/opt/happ/lib/plugins/wayland-shell-integration/libwl-shell-plugin.so
    
    runHook postInstall
  '';
}
