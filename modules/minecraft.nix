{ config, pkgs, lib, ... }:
let
  guideBookJar = import ./guide-book.nix { inherit pkgs; };
in
{
  sops.secrets.minecraft_cf_api_key = { };

  sops.templates."minecraft-neoforge.env" = {
    content = ''
      CF_API_KEY=${config.sops.placeholder.minecraft_cf_api_key}
    '';
    restartUnits = [ "podman-mc-neoforge.service" ];
  };

  virtualisation.podman.enable = true;
  virtualisation.oci-containers.backend = "podman";

  # Directorios persistentes con UID/GID 1000 (usuario interno del contenedor itzg/minecraft-server)
  systemd.tmpfiles.rules = [
    "d /srv/minecraft-neoforge 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config/worldedit 0755 1000 1000 -"
    "d /srv/minecraft-neoforge/config/worldedit/schematics 0755 1000 1000 -"
    "d /srv/backups/minecraft 0750 root root -"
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

    # Secreto renderizado en /run/secrets/rendered (fuera de /data y de /nix/store)
    environmentFiles = [ config.sops.templates."minecraft-neoforge.env".path ];

    environment = {
      EULA = "TRUE";
      TZ = "America/Argentina/Buenos_Aires";

      TYPE = "NEOFORGE";
      VERSION = "1.21.1";

      # Ajuste para Oracle Cloud Ampere ARM64 (2 vCPU, 12 GB RAM)
      MEMORY = "6G";
      USE_AIKAR_FLAGS = "TRUE";
      VIEW_DISTANCE = "8";
      SIMULATION_DISTANCE = "6";
      NETWORK_COMPRESSION_THRESHOLD = "512";
      ALLOW_FLIGHT = "TRUE";

      REGION_FILE_COMPRESSION = "lz4";
      SYNC_CHUNK_WRITES = "FALSE";
      USE_NATIVE_TRANSPORT = "TRUE";

      # Servidor abierto sin whitelist ni autenticación Mojang (usa directauth)
      DIFFICULTY = "normal";
      MODE = "survival";
      MAX_PLAYERS = "20";
      ENABLE_WHITELIST = "FALSE";
      ENFORCE_WHITELIST = "FALSE";
      ENABLE_COMMAND_BLOCK = "TRUE";
      ONLINE_MODE = "FALSE";

      ICON = "/data/server_icon.jpeg";
      OVERRIDE_ICON = "TRUE";
      MOTD = "        §8«§b§l✦ §6§lSURVIVAL §e§lNEOFORGE §b§l✦§8»\\n   §71.21.1 §8| §bVoz de Proximidad §8| §a¡Entrá a jugar!";

      # Mods desde Modrinth (resuelve dependencias requeridas y limpia mods removidos)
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
        "clumps"
        "noisium"
        "worldedit"
        "flan"
        "essentialcommands"
        "tab-was-taken"
        "luckperms-chat"
        "elite-holograms"
        "mezzconfig:beta" # Dependencia de JEI (solo tiene versiones beta en Modrinth)
        "jei"
        "jade"
        "appleskin"
        "corpse"
        "curios" # Slots de accesorios para Artifacts y mochila en espalda (Sophisticated Backpacks)
        "sophisticated-backpacks"
        "geckolib" # Gestionado por Modrinth para evitar duplicado entre SWEM y Aquamirae
        "small-ships"
        "when-dungeons-arise-seven-seas"
        "tidal-towns"
        "yungs-better-ocean-monuments"
        "yungs-better-dungeons"
        "yungs-better-nether-fortresses"
        "yungs-better-strongholds"
        "dungeons-and-taverns"
        "aquamirae"
        "simply-swords"
        "endrem"
        "artifacts"
        "deeperdarker"
        "patchouli"
      ];

      # Mods desde CurseForge (usa CF_API_KEY de sops-nix; no resuelve dependencias automáticamente)
      CURSEFORGE_FILES = builtins.concatStringsSep "," [
        "star-worm-equestrian"
        "iceandfire-ce"
        "uranus"
        "jupiter"
      ];

      # Descargas directas:
      # - swcore: mc-image-helper arma mal la URL CDN para File IDs de 8 dígitos con allowModDistribution=false (403)
      # - LuckPerms 5.4.150: la 5.4.140 etiquetada para 1.21.1 crashea el login en NeoForge 21.1.x ("Capability has not been initialised")
      MODS = builtins.concatStringsSep "," [
        "https://mediafilez.forgecdn.net/files/10349/591/swcore-7.0.0-0.1.jar"
        "https://cdn.modrinth.com/data/Vebnzrzj/versions/dKAPoPGd/LuckPerms-NeoForge-5.4.150.jar"
      ];
    };
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
  networking.firewall.allowedUDPPorts = [ 24454 ];

  # Aplica ajustes de mods antes de iniciar el contenedor si las configs ya fueron generadas
  systemd.services.podman-mc-neoforge.preStart = lib.mkAfter ''
    # Instala/actualiza el libro guía Patchouli del servidor en mods/
    ${pkgs.coreutils}/bin/install -d -m 0755 -o 1000 -g 1000 /srv/minecraft-neoforge/mods
    ${pkgs.coreutils}/bin/install -m 0644 -o 1000 -g 1000 ${guideBookJar} /srv/minecraft-neoforge/mods/neit-guide-1.0.0.jar

    cfg="/srv/minecraft-neoforge/config/servercore/config.yml"
    if [ -f "$cfg" ]; then
      ${pkgs.yq-go}/bin/yq -i '
        .features."lobotomize-villagers".enabled = true |
        .dynamic.enabled = true
      ' "$cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$cfg"
    fi

    # Fuerza spawn exclusivo de caballos SWEM (en swcore 7.0 el valor real es "SWE-M_ONLY", sin tocar el spawn_rate)
    swem_cfg="/srv/minecraft-neoforge/config/swem/swem-common.toml"
    if [ -f "$swem_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i 's/^\([[:space:]]*wild-spawns[[:space:]]*=[[:space:]]*\)"[^"]*"/\1"SWE-M_ONLY"/' "$swem_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$swem_cfg"
    fi

    # Diseño minimalista para TAB (paleta del MOTD: cian, dorado/amarillo, gris y verde)
    tab_cfg="/srv/minecraft-neoforge/config/tab/config.yml"
    if [ -f "$tab_cfg" ]; then
      ${pkgs.yq-go}/bin/yq -i '
        ."header-footer".enabled = true |
        ."header-footer".designs.default.header = [
          "",
          "&b✦ &6&lSURVIVAL &e&lNEOFORGE &b✦",
          "&7ᴏɴʟɪɴᴇ: &a%online%&8/&720",
          ""
        ] |
        ."header-footer".designs.default.footer = [
          "",
          "&71.21.1  &8·  &a%tps% &7ᴛᴘꜱ  &8·  &b%ping%ms",
          ""
        ] |
        ."playerlist-objective".enabled = true |
        ."playerlist-objective".value = "%ping%" |
        ."playerlist-objective"."fancy-value" = "&7%ping%ms" |
        ."scoreboard-teams"."sorting-types" = [
          "GROUPS:admin,mod,default",
          "PLACEHOLDER_A_TO_Z:%player%"
        ]
      ' "$tab_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$tab_cfg"
    fi

    tab_groups="/srv/minecraft-neoforge/config/tab/groups.yml"
    if [ -f "$tab_groups" ]; then
      ${pkgs.yq-go}/bin/yq -i '
        del(.Player) |
        .admin.tabprefix = "&6✦ &e" |
        .admin.tagprefix = "&6✦ &e" |
        .mod.tabprefix = "&b✦ &f" |
        .mod.tagprefix = "&b✦ &f" |
        .default.tabprefix = "&b• &f" |
        .default.tagprefix = "&b• &f"
      ' "$tab_groups"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$tab_groups"
    fi

    # Formato minimalista del chat con LuckPerms Chat
    lpc_cfg="/srv/minecraft-neoforge/config/lpcmod-common.toml"
    if [ -f "$lpc_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i 's/^\([[:space:]]*chatFormat[[:space:]]*=[[:space:]]*\)"[^"]*"/\1"%prefix%%username%%suffix% \&8› \&f%chatmessage%"/' "$lpc_cfg"
    else
      printf 'chatFormat = "%%prefix%%%%username%%%%suffix%% &8› &f%%chatmessage%%"\n' > "$lpc_cfg"
    fi
    ${pkgs.coreutils}/bin/chown 1000:1000 "$lpc_cfg"
  '';

  # Backup diario en caliente (05:00 UTC = 02:00 ART) con retención de 7 días
  systemd.services.minecraft-backup = {
    description = "Backup diario del mundo y configs de Minecraft NeoForge";
    path = with pkgs; [ podman gnutar zstd findutils gnugrep coreutils ];
    serviceConfig = {
      Type = "oneshot";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
    script = ''
      set -euo pipefail
      backup_dir="/srv/backups/minecraft"
      timestamp="$(date +%Y-%m-%d_%H-%M)"
      archive="$backup_dir/neoforge-$timestamp.tar.zst"
      tmp_archive="$archive.tmp"

      running=0
      if podman inspect -f '{{.State.Running}}' mc-neoforge 2>/dev/null | grep -qx true; then
        running=1
      fi

      cleanup() {
        rm -f "$tmp_archive"
        if [ "$running" -eq 1 ]; then
          podman exec mc-neoforge rcon-cli save-on || true
        fi
      }
      trap cleanup EXIT

      if [ "$running" -eq 1 ]; then
        podman exec mc-neoforge rcon-cli save-off || true
        podman exec mc-neoforge rcon-cli save-all flush || true
        sleep 3
      fi

      # Incluye world y config si existen
      targets=()
      [ -d /srv/minecraft-neoforge/world ] && targets+=("world")
      [ -d /srv/minecraft-neoforge/config ] && targets+=("config")

      if [ "''${#targets[@]}" -gt 0 ]; then
        # GNU tar devuelve exit 1 (no fatal) si algún archivo cambia su mtime en caliente; solo 2+ es error real
        tar_rc=0
        tar --zstd --warning=no-file-changed --exclude='world/session.lock' \
          -cf "$tmp_archive" -C /srv/minecraft-neoforge "''${targets[@]}" || tar_rc=$?
        if [ "$tar_rc" -gt 1 ]; then
          exit "$tar_rc"
        fi
        mv "$tmp_archive" "$archive"
        find "$backup_dir" -maxdepth 1 -name 'neoforge-*.tar.zst' -mtime +7 -delete
      fi
    '';
  };

  systemd.timers.minecraft-backup = {
    description = "Programación diaria de backups de Minecraft NeoForge";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 05:00:00";
      Persistent = true;
    };
  };
}
