{ ... }:

{
  virtualisation.podman.enable = true;
  virtualisation.oci-containers.backend = "podman";

  # Crea el directorio persistente con el UID/GID 1000 que usa la imagen internamente
  systemd.tmpfiles.rules = [
    "d /srv/minecraft-neoforge 0755 1000 1000 -"
  ];

  virtualisation.oci-containers.containers.mc-neoforge = {
    image = "docker.io/itzg/minecraft-server:java21";
    ports = [
      "25565:25565"
      "24454:24454/udp"
    ];
    volumes = [ "/srv/minecraft-neoforge:/data" ];
    extraOptions = [
      "--memory=8g"
      "--cpus=2"
    ];

    environment = {
      EULA = "TRUE";
      TZ = "America/Argentina/Buenos_Aires";
      TYPE = "NEOFORGE";
      VERSION = "1.21.1";
      # Sin NEOFORGE_VERSION usa automáticamente la última build estable de 1.21.1

      # Recursos y optimización para 2 núcleos ARM64
      MEMORY = "6G";
      USE_AIKAR_FLAGS = "TRUE";
      VIEW_DISTANCE = "8";
      SIMULATION_DISTANCE = "6";
      NETWORK_COMPRESSION_THRESHOLD = "512";

      # Reglas básicas del servidor
      DIFFICULTY = "normal";
      MODE = "survival";
      MAX_PLAYERS = "20";
      ENABLE_WHITELIST = "TRUE";
      ENFORCE_WHITELIST = "TRUE";

      # Gestión declarativa de mods desde Modrinth (descarga dependencias y limpia mods borrados)
      MODRINTH_DOWNLOAD_DEPENDENCIES = "required";
      MODRINTH_PROJECTS = builtins.concatStringsSep "," [
        "lithium"
        "ferrite-core"
        "modernfix"
        "spark"
        "chunky"
      ];
    };

    # Opcional: usá environmentFiles (fuera del /nix/store) si agregás RCON_PASSWORD o CF_API_KEY
    # environmentFiles = [ "/ruta/a/tu/minecraft.env" ];
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
  networking.firewall.allowedUDPPorts = [ 24454 ];

}
