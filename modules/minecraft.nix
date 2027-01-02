{ config, pkgs, lib, ... }:
let
  guideBookJar = import ./guide-book.nix {
    inherit pkgs;
    serverName = config.neit.server.name;
  };
  syncCheckJar = import ./sync-check.nix {
    inherit pkgs;
  };
  res = config.neit.server.resources;

  # Mods exclusivos del servidor (NO se envían como `required` a clientes; cambiarlos NO exige actualizar ShulkerSync)
  serverOnlyModrinth = [
    # Rendimiento y diagnósticos server-side
    "spark:v5qtqRQi"                      # 1.10.124
    "chunky:LuFhm4eU"                     # 1.4.23
    "servercore:6N9hXiRa"                 # 1.5.19
    "alternate-current:PCNyL6v4"          # 1.9.0
    "structure-layout-optimizer:aLLYkEeX" # 1.0.14
    "krypton-fnp:SUeOFygw"                # 0.2.28.1
    "clumps:jo7lDoK4"                     # 19.0.0.1
    "noisiumforked:VviuomrA"              # 2.7.0 (fork mantenido; acelera generación con Terralith + Tectonic)
    "async-locator-refined:zHBIpxJZ"      # 1.6.0 (ejecuta /locate biome/structure y mapas de exploración de forma asíncrona)

    # Administración, social y QoL server-side
    "directauth:xeWBdt5i"                 # 1.3.3
    "skinrestorer:VW4OYPBP"               # 2.11.1
    "worldedit:WTAFvuRx"                  # 7.3.8
    "flan:LBSl6w7X"                       # 1.12.9
    "essentialcommands:P4CE47vz"          # 1.0.0
    "tab-was-taken:y9CxPRiX"              # 5.5.1
    "luckperms-chat:mH7UFkG7"             # 1.21.1-3
    "elite-holograms:WoHufWTq"            # 1.3.0
    "server-side-trolling:b8rJD1W5"       # 1.0.0 (comandos de broma OP)
    "message-arrows:7V0hf28A"             # 1.0.2 (flechas/tridentes con mensajes flotantes)
    "any-hat:mO7Yo5T3"                    # 3.0.6 (/trigger hat)
    "sit-anywhere:4yjZB5K0"               # 3.1.0 (sentarse en bloques/escaleras)
    "fallingtree:wxGXaJMA"                # 1.21.1.11 (tala de árboles con tiempo escalado)
    "rightclickharvest:HyE2GtVg"          # 4.7.2 (cosecha y replantado con clic derecho)
    "healing-campfire:G45nphok"           # 7.2 (fogatas curativas)
    "distanthorizons:tEprc6zx"            # 3.5.0 (LODs server-side; opcional en clientes vía perfil Ultra)

    # Generación de mundo y estructuras (100% server-side: 0 MB en clientes gama baja)
    "lithostitched:cZu4cHY3"              # 1.8.1 (dep Terralith + Tectonic)
    "terralith:IY93YaEe"                  # 2.6.2 (+85 biomas con bloques vanilla)
    "tectonic:n4iyW7aB"                   # 3.0.28 (montañas, continentes y cuevas realistas)
    "nullscape:3fv8O3xX"                  # 1.2.14 (End vertical compatible con End Remastered)
    "cristel-lib:Sduz0AWP"                # 3.1.7 (dep server-side de Towns and Towers)
    "towns-and-towers:DZxwgj6V"           # 1.13.11 (aldeas y puestos pillager por bioma)
    "when-dungeons-arise-seven-seas:erk04BGa" # 1.0.4
    "tidal-towns:ahvrY85Y"                # 2.0
    "yungs-api:2prKITKh"                  # 5.1.9
    "yungs-better-ocean-monuments:yFjEcj2g"   # 4.1.2
    "yungs-better-dungeons:D6aZn0Em"      # 5.1.4
    "yungs-better-nether-fortresses:iopJiJQp" # 3.1.5
    "yungs-better-strongholds:8U0dIfSM"   # 5.1.3
    "yungs-better-mineshafts:Go3nbneL"    # 5.1.1
    "yungs-better-desert-temples:GQ9iNWkI" # 4.1.5
    "yungs-better-jungle-temples:P00i2hJn" # 3.1.2
    "yungs-better-witch-huts:AvedwcIe"    # 4.1.1
    "yungs-better-end-island:I52NZ1qK"    # 3.1.2
    "dungeons-and-taverns:BYUUUeZA"       # 4.4.4
  ];

  # Mods compartidos servidor+cliente (cambiarlos actualiza `serverVersion` y exige sincronizar ShulkerSync)
  sharedModrinth = [
    # Rendimiento y base compartida
    "lithium:DDUrRVCA"                    # 0.15.4
    "ferrite-core:x7kQWVju"               # 7.0.3
    "modernfix:sKWZJdbL"                  # 5.29.2
    "resourceful-config:lSbyRD6v"         # 3.0.11 (dep structure-layout-optimizer)
    "better-compatibility-checker:NYkU1ldY" # 21.1.8 (indicador ✓/✗ de versión del modpack en Multijugador)
    "simple-voice-chat:1xbK8gcD"          # 2.6.28
    "patchouli:BIogJv2D"                  # 1.21.1-93
    "jamlib:n6UM6TcS"                     # 1.3.6 (dep RightClickHarvest)
    "collective:KbNtpjar"                 # 9.8 (dep Healing Campfire)
    "cloth-config:hKRoaPL6"               # 15.0.166 (dep Cristel Lib en servidor y BetterF3 en cliente)

    # HUD, QoL y supervivencia
    "mezzconfig:SRjy4ICI"                 # 0.7.6 (dep JEI)
    "jei:Eynzc0hl"                        # 19.76.1.484
    "jade:j3kLnyzH"                       # 15.11.0
    "jade-addons-forge:O3F6Dkle"          # 6.1.2 (soporte extra HUD para Lootr y Waystones)
    "appleskin:uAKA6Laj"                  # 3.0.9
    "xaeros-minimap:irjR7dHk"             # 26.6.0 (tracking global de jugadores + sync de mundo)
    "xaeros-world-map:SnQ4SoDe"           # 1.47.0 (tracking global de jugadores en mapa completo)
    "xaeros-minimap-world-map-waystones-compatibility-forge:k8wIAiWT" # 2.1.0 (server+client; reemplaza 1.0.1 y corrige crash de Warp Plate con Xaero 26.6)
    "corpse:SElnDbg1"                     # 1.1.22
    "curios:8lywiRts"                     # 9.6.1
    "caelus:KsfI4QsR"                     # 7.0.1 (dep Elytra Slot)
    "elytra-slot:RX6A02W1"                # 9.0.2 (slot de Curios para Elytra + pechera)
    "charm-of-undying:bfg1ghkD"           # 9.1.0 (slot de Curios para Tótem de Inmortalidad)
    "comforts:3kpPjcTc"                   # 9.0.5 (sacos de dormir sin mover spawn + hamacas)
    "puzzles-lib:kmN5PWk9"                # 21.1.66 (dep Easy Anvils/ShulkerBoxes + Visual Workbench)
    "easy-anvils:fSQSKhdF"                # 21.1.0 (yunques sin límite Too Expensive)
    "easy-shulker-boxes:OBp8ltOS"         # 21.1.3 (acceso directo a shulkers desde el inventario)
    "visual-workbench:3646RfLS"           # 21.1.2 (ítems visibles en 3D sobre la mesa de crafteo)
    "placebo:B5zbSVlT"                    # 9.9.4 (dep Apothic Attributes + Apothic Enchanting)
    "apothic-attributes:64fZbLnj"         # 2.11.0 (panel de estadísticas del jugador + dep Enchanting)
    "apothic-enchanting:JAQJkLJ1"         # 1.6.4 (estanterías progresivas y Biblioteca de Encantamientos)
    "moonlight:KHSPaB1X"                  # 3.9.12 (dep Supplementaries + Amendments)
    "supplementaries:J8GtmkEY"            # 4.1.10 (decoración y mecánicas Vanilla+)
    "amendments:wlX22zbF"                 # 2.3.8 (mejoras sutiles a bloques vanilla)
    "handcrafted:JfqnpP2Z"                # 4.0.3 (muebles decorativos e interactivos; reutiliza Resourceful Lib)
    "framedblocks:5g0Yxvfb"               # 10.6.3 (bloques arquitectónicos personalizables con cualquier textura)
    "sophisticated-core:PeNbsoQ2"         # 1.5.56.2569
    "sophisticated-backpacks:xzuJatcv"    # 3.26.30.2324
    "sophisticated-storage:Ei1U3QCK"      # 1.6.33.2306 (cofres y barriles mejorables + Storage Controller)
    "sophisticated-sorter:NBVaQWhY"       # 1.1.1 (extiende los botones de ordenar de Sophisticated al inventario del jugador y cofres/barriles vanilla)
    "construction-sticks:HVUkpyhj"        # 1.5.1 (varitas para construir/demoler rápido usando mochilas y shulkers)
    "just-hammers:SobtrAG5"               # 21.1.4 (martillos 3x3 balanceados para minar y aplanar)
    "cobweb:c10AZba0"                     # 1.4.0 (dep Soul Fire'd)
    "prometheus-api:zedA2rPJ"             # 1.2.5 (dep Soul Fire'd)
    "soul-fire-d:j16Kori6"                # 6.1.0 (fuego azul funcional, Soul Fire Aspect y Soul Flame)
    "farmers-delight:XTVZDOol"            # 1.3.4 (cocina y granja)
    "display-delight:xiS3GrrW"            # 1.7.0 (apoyá comidas y bebidas de Farmer's Delight en 3D sobre mesas)
    "diegesis-api:LY5OwG7m"               # 1.0.0-beta.37 (dep Hands-On Delight)
    "handson-delight:Var6OTce"            # 1.11.1 (cociná con las manos en olla, sartén y tabla de Farmer's Delight sin menús)
    "etched:h6eJfwiW"                     # 5.1.0 (discos custom desde SoundCloud/Bandcamp/MP3, Boombox, Radio y Album Jukebox)
    "balm:b9HO7oBA"                       # 21.0.68 (dep Waystones + TrashSlot)
    "waystones:EpHwPiaA"                  # 21.1.48 (teletransporte con obeliscos)
    "trashslot:HY8Ybozd"                  # 21.1.11 (papelera en inventario)
    "beltborne-lanterns:EJtEIU6u"         # 1.2.7 (farol colgado en el cinturón con física y luz dinámica sin ocupar manos/inventario)
    "lootr:ptToQiRD"                      # 1.11.38.128 (cofres individuales por jugador en dungeons)
    "doggy-talents-next:hbY6i2aL"         # 1.19.4 (perros compañeros con niveles, talentos, inventario e inmortales)
    "villager-recruits:IYZdzeH9"          # 1.15.2 (mercenarios aldeanos equipables: espaderos, arqueros, escuderos, jinetes)

    # Aventura, dimensiones, barcos, armas y jefes
    "geckolib:k7D9pAsm"                   # 4.9.6 (SWEM + Aquamirae + Enderman Overhaul + Mowzie's Mobs)
    "resourceful-lib:x99nCLTm"            # 3.0.12 (dep Enderman Overhaul + Bumblezone + Handcrafted)
    "enderman-overhaul:TH9YXp9r"          # 2.0.3 (endermen por bioma)
    "the-bumblezone:vFO7yT81"             # 7.20.5 (dimensión colmena gigante)
    "corgilib:Za7PInLk"                   # 5.0.0.10 (dep Enhanced Celestials 2)
    "data-anchor:WwTx4TaQ"                # 2.0.0.18 (dep Enhanced Celestials 2)
    "enhanced-celestials-2-core:b5tyRnjL" # 2.0.3.4 (motor de eventos lunares)
    "enhanced-celestials-2-default-lunar-events:oqNjcnKK" # 2.0.1.4 (Blood/Harvest/Blue Moon)
    "mowzies-mobs:xgAXTl17"               # 1.8.2 (jefes icónicos: Ferrous Wroughtnaut, Umvuthi, Frostmaw, Sculptor)
    "mutant-monsters:dauEcrnZ"            # 21.1.1 (4 mutantes técnicos en Overworld; reutiliza Puzzles Lib)
    "illager-invasion:9bEpNrvK"           # 21.1.6 (nuevos Illagers y raids más exigentes; reutiliza Puzzles Lib)
    "lionfish-api:fTRMVgyZ"               # 3.1 (dep L_Ender's Cataclysm)
    "l_enders-cataclysm:PsPYpoCC"         # 3.33 (dungeons y jefes endgame)
    "small-ships:2iLK0Wz6"                # 2.0.2
    "fragmentum:7eF6sqOL"                 # 5.6.0 (dep Aquamirae)
    "aquamirae:lKu7coya"                  # 7.2.13
    "architectury-api:xGfBrBzj"           # 13.0.12 (dep Simply Swords)
    "kotlin-for-forge:v0NdfFtE"           # 5.14.0 (dep Fzzy Config)
    "fzzy-config:jRuOkBAG"                # 0.7.7 (dep Simply Swords)
    "simply-tooltips:Zb6dytvm"            # 0.1.5 (dep Simply Swords)
    "simply-swords:nS0Yahr5"              # 1.70.2
    "playeranimator:HJZB6bmA"             # 2.0.4 (dep Better Combat)
    "better-combat:VhIOvcXP"              # 2.4.0 (combos, animaciones y alcance real; sinergia nativa con Simply Swords)
    "endrem:Xzg42PX9"                     # 6.3.0
    "artifacts:lMfuK0o7"                  # 13.2.5
    "deeperdarker:TuD0Zvi3"               # 1.4.1
  ];

  serverOnlyCurseforge = [
    "incendium:5962249"                   # Incendium 5.4.4 (100% server-side; reemplaza Amplified Nether con biomas y castillos difíciles)
  ];

  sharedCurseforge = [
    "alltheleaks:10671851"                # alltheleaks 2.0.0 (corrige memory leaks en servidor y clientes gama baja)
    "star-worm-equestrian:10451054"       # swem 7.0.1
    "iceandfire-ce:10404828"              # IceAndFireCE 2.2.3
    "uranus:10400162"                     # uranus 3.0
    "jupiter:7738312"                     # jupiter 2.3.7
    "the-twilight-forest:7797302"         # twilightforest 4.8.3345 (dimensión clásica de jefes)
    "cupboard:10414983"                   # cupboard 4.4 (dep Savage Ender Dragon)
    "savage-ender-dragon:9615234"         # dragonfight 5.1 (rework de la pelea del Ender Dragon, escalado multiplayer)
  ];

  # Descargas directas:
  # - swcore 7.0.1: mc-image-helper arma mal la URL CDN para File IDs de 8 dígitos con allowModDistribution=false (403)
  # - LuckPerms 5.4.150: la 5.4.140 etiquetada para 1.21.1 crashea el login en NeoForge 21.1.x ("Capability has not been initialised")
  serverOnlyDirectMods = [
    "https://cdn.modrinth.com/data/Vebnzrzj/versions/dKAPoPGd/LuckPerms-NeoForge-5.4.150.jar"
  ];

  sharedDirectMods = [
    "https://mediafilez.forgecdn.net/files/10451/12/swcore_neoforge_1.21.1_7.0.1.jar"
  ];

  computedServerVersion = builtins.substring 0 8 (
    builtins.hashString "sha256" (
      builtins.unsafeDiscardStringContext (
        builtins.toJSON {
          inherit sharedModrinth sharedCurseforge sharedDirectMods;
          guide = toString guideBookJar;
          syncCheck = toString syncCheckJar;
        }
      )
    )
  );
in
{
  neit.server.sync.serverVersion = computedServerVersion;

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
      "25565:25565/tcp" # Minecraft principal
      "24454:24454/udp" # Simple Voice Chat (voz por proximidad)
    ];

    volumes = [
      "/srv/minecraft-neoforge:/data"
    ];

    # Techo de recursos del contenedor parametrizado desde `neit.server.resources` (deja margen para off-heap, metaspace y SO)
    extraOptions = [
      "--memory=${toString res.containerMemoryGb}g"
      "--cpus=${toString res.cpus}"
    ];

    # Secreto renderizado en /run/secrets/rendered (fuera de /data y de /nix/store)
    environmentFiles = [ config.sops.templates."minecraft-neoforge.env".path ];

    environment = {
      EULA = "TRUE";
      TZ = "America/Argentina/Buenos_Aires";

      # Mantener VERSION y NEOFORGE_VERSION sincronizados con `modules/shulkersync.nix`
      TYPE = "NEOFORGE";
      VERSION = "1.21.1";
      NEOFORGE_VERSION = "21.1.268";

      # Recursos parametrizados desde `neit.server.resources` en `configuration.nix`
      MEMORY = "${toString res.jvmHeapGb}G";
      USE_AIKAR_FLAGS = "TRUE";
      VIEW_DISTANCE = toString res.viewDistance;
      SIMULATION_DISTANCE = toString res.simulationDistance;
      NETWORK_COMPRESSION_THRESHOLD = "512";
      ALLOW_FLIGHT = "TRUE"; # Evita kicks falsos al montar dragones/barcos/entidades con mods

      REGION_FILE_COMPRESSION = "lz4";
      SYNC_CHUNK_WRITES = "FALSE";
      USE_NATIVE_TRANSPORT = "TRUE";

      # Servidor abierto sin whitelist ni autenticación Mojang (protegido por contraseña vía directauth)
      DIFFICULTY = "normal";
      MODE = "survival";
      MAX_PLAYERS = "20";
      ENABLE_WHITELIST = "FALSE";
      ENFORCE_WHITELIST = "FALSE";
      ENABLE_COMMAND_BLOCK = "TRUE";
      SPAWN_PROTECTION = "0"; # El lobby ya se protege con Flan Admin Claim; evita bloquear botones a no-OPs
      ONLINE_MODE = "FALSE";

      ICON = "/data/server_icon.jpeg";
      OVERRIDE_ICON = "TRUE";
      MOTD = "        §8«§b§l✦ §6§lSURVIVAL §e§lNEOFORGE §b§l✦§8»\\n   §71.21.1 §8| §bVoz de Proximidad §8| §a¡Entrá a jugar!";

      # Mods desde Modrinth fijados por version_id (100% reproducible, coincide 1:1 con los clientes)
      MODRINTH_DOWNLOAD_DEPENDENCIES = "required";
      MODRINTH_PROJECTS = builtins.concatStringsSep "," (serverOnlyModrinth ++ sharedModrinth);

      # Mods desde CurseForge fijados por file_id (usa CF_API_KEY de sops-nix)
      CURSEFORGE_FILES = builtins.concatStringsSep "," (serverOnlyCurseforge ++ sharedCurseforge);

      # Descargas directas
      MODS = builtins.concatStringsSep "," (sharedDirectMods ++ serverOnlyDirectMods);
    };
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
  networking.firewall.allowedUDPPorts = [ 24454 ];

  # Aplica ajustes de mods antes de iniciar el contenedor si las configs ya fueron generadas
  systemd.services.podman-mc-neoforge.preStart = lib.mkAfter ''
    # Instala/actualiza el libro guía Patchouli y el verificador de versión ShulkerSync en mods/
    ${pkgs.coreutils}/bin/install -d -m 0755 -o 1000 -g 1000 /srv/minecraft-neoforge/mods
    ${pkgs.coreutils}/bin/install -m 0644 -o 1000 -g 1000 ${guideBookJar} /srv/minecraft-neoforge/mods/neit-guide-1.0.0.jar
    ${pkgs.coreutils}/bin/install -m 0644 -o 1000 -g 1000 ${syncCheckJar} /srv/minecraft-neoforge/mods/neit-sync-check-1.0.0.jar

    # Escribe las versiones esperadas para Better Compatibility Checker y neit-sync-check
    ${pkgs.coreutils}/bin/install -d -m 0755 -o 1000 -g 1000 /srv/minecraft-neoforge/config
    cat > /srv/minecraft-neoforge/config/bcc-common.toml <<'BCC_EOF'
[general]
	modpackName = "${config.neit.server.name}"
	modpackVersion = "${config.neit.server.sync.modpackVersion}"
	useMetadata = false
BCC_EOF
    ${pkgs.coreutils}/bin/chown 1000:1000 /srv/minecraft-neoforge/config/bcc-common.toml

    cat > /srv/minecraft-neoforge/config/neit-sync-check.toml <<'SYNC_EOF'
# Generado automáticamente por Nix (no editar manualmente)
server_version = "${config.neit.server.sync.serverVersion}"
client_version = "${config.neit.server.sync.clientVersion}"
SYNC_EOF
    ${pkgs.coreutils}/bin/chown 1000:1000 /srv/minecraft-neoforge/config/neit-sync-check.toml

    # Limpia mods retirados/reemplazados (tnt-throw, Enhanced Celestials v1, Noisium 2.3, Amplified Nether reemplazado por Incendium, EasyMagic reemplazado por Apothic Enchanting)
    rm -f /srv/minecraft-neoforge/mods/tnt-throw-*.jar
    rm -f /srv/minecraft-neoforge/mods/Enhanced-Celestials-NeoForge-*.jar
    rm -f /srv/minecraft-neoforge/mods/noisium-neoforge-2.3.*.jar
    rm -f /srv/minecraft-neoforge/mods/Amplified_Nether*.jar
    rm -f /srv/minecraft-neoforge/mods/EasyMagic-*.jar

    # Reduce carga de CPU en aldeanos atrapados y ajusta view/simulation distance dinámicamente según TPS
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

    # Habilita tracking global de jugadores a cualquier distancia en XaeroLib (Minimap 26.x + World Map 1.47+)
    ${pkgs.coreutils}/bin/install -d -m 0755 -o 1000 -g 1000 /srv/minecraft-neoforge/config/xaero/lib
    rm -f /srv/minecraft-neoforge/config/xaero/common.cfg
    xaero_cfg="/srv/minecraft-neoforge/config/xaero/lib/common.cfg"
    if [ -f "$xaero_cfg" ]; then
      if ${pkgs.gnugrep}/bin/grep -qE '^[[:space:]]*everyone_tracks_everyone[[:space:]]*=' "$xaero_cfg"; then
        ${pkgs.gnused}/bin/sed -i 's/^[[:space:]]*everyone_tracks_everyone[[:space:]]*=.*/everyone_tracks_everyone = true/' "$xaero_cfg"
      else
        printf '\neveryone_tracks_everyone = true\n' >> "$xaero_cfg"
      fi
    else
      printf 'everyone_tracks_everyone = true\n' > "$xaero_cfg"
    fi
    ${pkgs.coreutils}/bin/chown 1000:1000 "$xaero_cfg"

    # FallingTree: modo SHIFT_DOWN (el árbol baja bloque por bloque al talar la base)
    ft_cfg="/srv/minecraft-neoforge/config/fallingtree.json"
    if [ -f "$ft_cfg" ]; then
      ${pkgs.jq}/bin/jq '
        .trees.breakMode = "SHIFT_DOWN" |
        .tools.speedMultiplicand = 0.0
      ' "$ft_cfg" > "$ft_cfg.tmp" && mv "$ft_cfg.tmp" "$ft_cfg"
    else
      printf '{"trees":{"breakMode":"SHIFT_DOWN"},"tools":{"speedMultiplicand":0.0}}\n' > "$ft_cfg"
    fi
    ${pkgs.coreutils}/bin/chown 1000:1000 "$ft_cfg"

    # Lithium: mantiene el candado vanilla de PalettedContainer para evitar MissingPaletteEntryException
    # por carreras de concurrencia con NoisiumForked + Distant Horizons + Chunky
    lithium_cfg="/srv/minecraft-neoforge/config/lithium.properties"
    if [ -f "$lithium_cfg" ]; then
      if ${pkgs.gnugrep}/bin/grep -qE '^[[:space:]]*mixin\.chunk\.no_locking[[:space:]]*=' "$lithium_cfg"; then
        ${pkgs.gnused}/bin/sed -i 's/^[[:space:]]*mixin\.chunk\.no_locking[[:space:]]*=.*/mixin.chunk.no_locking=false/' "$lithium_cfg"
      else
        printf '\nmixin.chunk.no_locking=false\n' >> "$lithium_cfg"
      fi
    else
      printf 'mixin.chunk.no_locking=false\n' > "$lithium_cfg"
    fi
    ${pkgs.coreutils}/bin/chown 1000:1000 "$lithium_cfg"

    # Distant Horizons (server-side): acota radio de LODs a 2048 bloques (128 chunks) para proteger TPS y disco
    dh_cfg="/srv/minecraft-neoforge/config/DistantHorizons.toml"
    if [ -f "$dh_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^\([[:space:]]*maxSyncOnLoadRequestDistance[[:space:]]*=[[:space:]]*\)[0-9]*/\12048/' \
        -e 's/^\([[:space:]]*maxGenerationRequestDistance[[:space:]]*=[[:space:]]*\)[0-9]*/\12048/' \
        -e 's/^\([[:space:]]*lodChunkRenderDistanceRadius[[:space:]]*=[[:space:]]*\)[0-9]*/\1128/' \
        "$dh_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$dh_cfg"
    fi

    # Lootr: impide romper cofres de loot en survival (solo en creativo agachado) y los protege de explosiones
    lootr_cfg="/srv/minecraft-neoforge/config/lootr-common.toml"
    if [ -f "$lootr_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^\([[:space:]]*disable_break[[:space:]]*=[[:space:]]*\)[a-z]*/\1true/' \
        -e 's/^\([[:space:]]*blast_resistant[[:space:]]*=[[:space:]]*\)[a-z]*/\1true/' \
        "$lootr_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$lootr_cfg"
    fi

    # DirectAuth: da 5 minutos para autenticarse (evita kicks en PCs lentas cargando chunks/shaders) y mensajes en español
    da_cfg="/srv/minecraft-neoforge/world/serverconfig/DirectAuth-config.json"
    if [ -f "$da_cfg" ]; then
      ${pkgs.jq}/bin/jq '
        .loginTimeout = 300 |
        .language = "es"
      ' "$da_cfg" > "$da_cfg.tmp" && mv "$da_cfg.tmp" "$da_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$da_cfg"
    fi

    # Waystones: permite teletransportar mascotas (lobos/gatos) en la misma dimensión
    ws_cfg="/srv/minecraft-neoforge/config/waystones-common.toml"
    if [ -f "$ws_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i 's/^\([[:space:]]*transportPets[[:space:]]*=[[:space:]]*\)"[^"]*"/\1"SAME_DIMENSION"/' "$ws_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$ws_cfg"
    fi

    # Villager Recruits: desactiva su sistema propio de claims (ya usamos Flan) y el chunkloading forzado (protege TPS)
    recruits_cfg="/srv/minecraft-neoforge/config/recruits-server.toml"
    if [ -f "$recruits_cfg" ]; then
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^\([[:space:]]*AllowClaiming[[:space:]]*=[[:space:]]*\)[a-z]*/\1false/' \
        -e 's/^\([[:space:]]*RecruitsChunkLoading[[:space:]]*=[[:space:]]*\)[a-z]*/\1false/' \
        "$recruits_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$recruits_cfg"
    fi

    # Mantiene los hologramas `teclas` y `guia` sincronizados con la configuración actual del servidor
    holograms_cfg="/srv/minecraft-neoforge/config/eliteholograms/holograms.json"
    if [ -f "$holograms_cfg" ]; then
      ${pkgs.jq}/bin/jq '
        (if has("teclas") then
          .teclas.lines = [
            "&b✦ &e&lTECLAS ÚTILES &b✦",
            "&7&m",
            "&bB &7Mochila &8| &bK &7Artefactos &8| &bM &7Mapa &8| &bI / U &7Marcas",
            "&bV &7Voz &8| &bN &7Mutear mic &8| &bO &7Grupos &8| &bF10 &7Shaders",
            "&bX &7Zoom &8| &b- &7Muertes &8| &bL &7Logros &8| &bR / U &7Recetas (JEI)",
            "&bH / G &7Caballo SWEM &8| &b; &7Alforjas &8| &bR &7Velas barco"
          ]
        else . end) |
        (if has("guia") then
          .guia.lines = [
            "&b✦ &a&lLIBRO GUÍA &b✦",
            "&7&m",
            "&e&lClick derecho",
            "&fpara recibirlo",
            "&7O usá &b/guide &8/ &b/guia &7para abrirla sin ocupar lugar"
          ]
        else . end)
      ' "$holograms_cfg" > "$holograms_cfg.tmp" && mv "$holograms_cfg.tmp" "$holograms_cfg"
      ${pkgs.coreutils}/bin/chown 1000:1000 "$holograms_cfg"
    fi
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

      # Garantiza reactivar `save-on` y borrar temporales incluso si tar o el script fallan
      cleanup() {
        rm -f "$tmp_archive"
        if [ "$running" -eq 1 ]; then
          podman exec mc-neoforge rcon-cli save-on || true
        fi
      }
      trap cleanup EXIT

      # Congela escrituras de chunks y fuerza flush a disco para obtener un snapshot consistente en caliente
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
