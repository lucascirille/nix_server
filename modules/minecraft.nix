{ pkgs, lib, ... }:

{
  virtualisation.podman.enable = true;
  virtualisation.oci-containers.backend = "podman";

  # Crea los directorios persistentes con UID/GID 1000 (usuario interno del contenedor)
  systemd.tmpfiles.rules = [
    "d /srv/minecraft-neoforge 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config/worldedit 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config/worldedit/schematics 0755 1000 1000 -"
  ];

  virtualisation.oci-containers.containers.mc-neoforge = {
    image = "docker.io/itzg/minecraft-server:java21";
    autoStart = true;

    ports = [
      "25565:25565/tcp"
      "24454:24454/udp"
    ];

    volumes = [
      "/srv/minecraft-neoforge:/data"
    ];

    extraOptions = [
      "--memory=8g"
      "--cpus=2"
    ];

    environment = {
      EULA = "TRUE";
      TZ = "America/Argentina/Buenos_Aires";

      # Motor y versión
      TYPE = "NEOFORGE";
      VERSION = "1.21.1";

      # Memoria y optimización (Ampere ARM64: 2 núcleos, 12 GB RAM)
      MEMORY = "6G";
      USE_AIKAR_FLAGS = "TRUE";
      VIEW_DISTANCE = "8";
      SIMULATION_DISTANCE = "6";
      NETWORK_COMPRESSION_THRESHOLD = "512";

      # I/O de disco y pila de red Linux
      REGION_FILE_COMPRESSION = "lz4";
      SYNC_CHUNK_WRITES = "FALSE";
      USE_NATIVE_TRANSPORT = "TRUE";

      # Reglas del servidor (abierto a cualquiera con la IP, sin whitelist)
      DIFFICULTY = "normal";
      MODE = "survival";
      MAX_PLAYERS = "20";
      ENABLE_WHITELIST = "FALSE";
      ENFORCE_WHITELIST = "FALSE";
      # Descomentá si elegís protección vanilla básica alrededor de /setworldspawn (radio en bloques)
      # SPAWN_PROTECTION = "32";

      ICON = "/data/server_icon.jpeg";
      OVERRIDE_ICON = "TRUE";
      MOTD = "        §8«§b§l✦ §6§lSURVIVAL §e§lNEOFORGE §b§l✦§8»\\n   §71.21.1 §8| §bVoz de Proximidad §8| §a¡Entrá a jugar!";

      ONLINE_MODE = "FALSE";

      # Mods gestionados desde Modrinth (resuelve dependencias y quita los que borres)
      MODRINTH_DOWNLOAD_DEPENDENCIES = "required";
      MODRINTH_PROJECTS = builtins.concatStringsSep "," [
        "lithium"
        "ferrite-core"
        "modernfix"
        "spark"
        "chunky"
        "simple-voice-chat"
        "directauth"
        "skinrestorer"
        "servercore"
        "alternate-current"
        "structure-layout-optimizer"
        "krypton-fnp"
        "worldedit"
        # Descomentá "flan" si preferís proteger el Lobby con Admin Claim (bloquea creepers, fuego y PvP)
        # "flan"
      ];
    };

    # Opcional: para pasar secretos (ej. RCON_PASSWORD o CF_API_KEY) sin exponerlos en /nix/store
    # environmentFiles = [ "/ruta/a/tu/minecraft.env" ];
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
  networking.firewall.allowedUDPPorts = [ 24454 ];

  systemd.services.podman-mc-neoforge.preStart = lib.mkAfter ''
    cfg="/srv/minecraft-neoforge/config/servercore/config.yml"
    if [ -f "$cfg" ]; then
      ${pkgs.yq-go}/bin/yq -i '
        .features."lobotomize-villagers".enabled = true |
        .dynamic.enabled = true
      ' "$cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$cfg"
    fi
  '';
}
