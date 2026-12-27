# Publicación automática de manifest.json y artefactos estáticos para ShulkerSync vía Nginx + systemd
{ config, pkgs, shulkersync-manifest-gen, ... }:
let
  domain = config.neit.server.dns;
  serverName = config.neit.server.name;
  serverSlug = config.neit.server.slug;
  acmeEmail = "lucas.cirille@gmail.com";

  guideBookJar = import ./guide-book.nix {
    inherit pkgs serverName;
  };

  # Config inicial de Sodium Dynamic Lights: habilita luces dinámicas (incluye antorchas tiradas con Q) en todos los perfiles
  dynamicLightsConfigContent = ''
    [sodiumdynamiclights]
    	mode = "FAST"
    	entities = true
    	self = true
    	block_entities = true
    	water_sensitive_check = true
    	tnt = "SIMPLE"
    	creeper = "SIMPLE"
  '';
  dynamicLightsConfigFile = pkgs.writeText "sodiumdynamiclights-client.toml" dynamicLightsConfigContent;

  # Config de traducciones de Enhanced Celestials 2: evita los avisos `/ecc translate config` y `/ecc translate contribute`
  ec2TranslationsConfigContent = ''
    {
      "Translation_Mode": "AUTOMATIC",
      "Prompt_Language_When_Translation_Incomplete": false,
      "override_existing_translations": false
    }
  '';
  ec2TranslationsConfigFile = pkgs.writeText "ec2-translations.json" ec2TranslationsConfigContent;

  manifestGenPkg = shulkersync-manifest-gen.packages.${pkgs.stdenv.hostPlatform.system}.default;

  tomlFormat = pkgs.formats.toml { };
  manifestGenConfig = tomlFormat.generate "shulkersync-manifest-gen.toml" {
    # Archivos del cliente que ShulkerSync nunca sobrescribe ni elimina en futuras sincronizaciones
    preserve_files = [
      "options.txt"
      "servers.dat"
      "config/voicechat/voicechat-client.properties"
      "config/iris.properties"
      "config/DistantHorizons.toml"
    ];

    server = {
      name = serverName;
      slug = serverSlug;
      address = domain;
    };

    # Mantener sincronizado con VERSION y NEOFORGE_VERSION en `modules/minecraft.nix`
    minecraft = {
      version = "1.21.1";
      required_java = 21;
      modloader = "neoforge";
      modloader_version = "21.1.268";
    };

    # Perfiles rápidos escalables para la UI de ShulkerSync (nuevos recursos heredan por categoría o etiqueta `groups`)
    optional_groups = [
      {
        id = "mas-fps";
        name = "Más FPS";
        description = "Prioriza fluidez y rendimiento (Sodium + luces dinámicas), sin shaders ni extras visuales pesados.";
        include_categories = [
          "client_mod"
          "client_config"
        ];
      }
      {
        id = "mas-realismo";
        name = "Más realismo";
        description = "Animaciones (FreshAnimations), estética Vanilla+ (Better Leaves + Vanilla Experience+) y explosiones mejoradas, sin shaders ni Distant Horizons.";
        include_categories = [
          "client_mod"
          "client_visuals"
          "client_config"
        ];
      }
      {
        id = "ultra";
        name = "Ultra (Shaders + Horizonte)";
        description = "Todo lo de Más realismo + Iris, Complementary Shaders - Reimagined (con MakeUp como alternativa) y Distant Horizons.";
        include_categories = [
          "client_mod"
          "client_visuals"
          "client_config"
        ];
      }
    ];

    # Controles recomendados sin conflictos (aplicados opcionalmente solo en 1ª instalación o como delta incremental)
    # `context` declara el ámbito de activación (`world`, `gui`, `mount:<entidad>`) para que el motor automático
    # solo reubique futuros mods cuando exista un conflicto real en el mismo contexto.
    recommended_keybinds = [
      {
        key = "key_key.sophisticatedbackpacks.open_backpack";
        value = "key.keyboard.b";
        label = "Abrir mochila";
        group = "Sophisticated Backpacks";
        context = "world";
      }
      {
        key = "key_key.sophisticatedbackpacks.inventory_interaction";
        value = "key.keyboard.c";
        label = "Interacción directa de mochila";
        group = "Sophisticated Backpacks";
        context = "world";
      }
      {
        key = "key_gui.xaero_open_map";
        value = "key.keyboard.m";
        label = "Abrir mapa del mundo";
        group = "Xaero's World Map";
        context = "world";
      }
      {
        key = "key_gui.xaero_enlarge_map";
        value = "key.keyboard.z";
        label = "Agrandar minimapa";
        group = "Xaero's Minimap";
        context = "world";
      }
      {
        key = "key_gui.xaero_new_waypoint";
        value = "key.keyboard.i";
        label = "Crear marca (waypoint)";
        group = "Xaero's Minimap";
        context = "world";
      }
      {
        key = "key_gui.xaero_waypoints_key";
        value = "key.keyboard.u";
        label = "Lista de marcas (waypoints)";
        group = "Xaero's Minimap";
        context = "world";
      }
      {
        key = "key_key.voice_chat";
        value = "key.keyboard.v";
        label = "Menú de chat de voz";
        group = "Simple Voice Chat";
        context = "world";
      }
      {
        key = "key_key.mute_microphone";
        value = "key.keyboard.n";
        label = "Mutear micrófono";
        group = "Simple Voice Chat";
        context = "world";
      }
      {
        key = "key_key.disable_voice_chat";
        value = "key.keyboard.unknown";
        label = "Desactivar voz (libera N; usar menú V)";
        group = "Simple Voice Chat";
        context = "world";
      }
      {
        key = "key_key.voice_chat_group";
        value = "key.keyboard.o";
        label = "Grupos de voz";
        group = "Simple Voice Chat";
        context = "world";
      }
      {
        key = "key_key.hide_icons";
        value = "key.keyboard.f8";
        label = "Ocultar íconos de voz";
        group = "Simple Voice Chat";
        context = "world";
      }
      {
        key = "key_key.corpse.death_history";
        value = "key.keyboard.minus";
        label = "Historial de muertes";
        group = "Corpse";
        context = "world";
      }
      {
        key = "key_key.curios.open.desc";
        value = "key.keyboard.k";
        label = "Inventario de artefactos";
        group = "Curios";
        context = "world";
      }
      {
        key = "key_key.swem.horse.increment";
        value = "key.keyboard.h";
        label = "Caballo: subir velocidad";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.swem.horse.decrement";
        value = "key.keyboard.g";
        label = "Caballo: bajar velocidad";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.swem.horse.toggle_saddlebag_and_bedroll";
        value = "key.keyboard.semicolon";
        label = "Caballo: alforjas / cama";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.swem.horse.toggle_tank_controls";
        value = "key.keyboard.f9";
        label = "Caballo: modo tanque";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.deeperdarker.boost";
        value = "key.keyboard.apostrophe";
        label = "Boost de Elytra";
        group = "Deeper & Darker";
        context = "world";
      }
      {
        key = "key_key.deeperdarker.transmit";
        value = "key.keyboard.equal";
        label = "Transmitir sonido";
        group = "Deeper & Darker";
        context = "world";
      }
      {
        key = "key_key.simplytooltips.capture_gif";
        value = "key.keyboard.unknown";
        label = "Desactivar captura GIF (libera H)";
        group = "SimplyTooltips";
        context = "gui";
      }
      {
        key = "key_key.swem.horse.buck";
        value = "key.keyboard.unknown";
        label = "Caballo: corcovear (libera V)";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.swem.horse.bite";
        value = "key.keyboard.unknown";
        label = "Caballo: morder (libera Z)";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.swem.horse.stomp";
        value = "key.keyboard.unknown";
        label = "Caballo: pisotear (libera C)";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.saveToolbarActivator";
        value = "key.keyboard.unknown";
        label = "Guardar hotbar Creative (libera C)";
        group = "Minecraft";
        context = "world";
      }
      {
        key = "key_key.loadToolbarActivator";
        value = "key.keyboard.unknown";
        label = "Cargar hotbar Creative (libera X)";
        group = "Minecraft";
        context = "world";
      }
      {
        key = "key_iris.keybind.toggleShaders";
        value = "key.keyboard.f10";
        label = "Activar/desactivar shaders";
        group = "Iris";
        context = "world";
      }
      {
        key = "key_iris.keybind.reload";
        value = "key.keyboard.unknown";
        label = "Recargar shaders (libera R para velas/dragón)";
        group = "Iris";
        context = "world";
      }
      {
        key = "key_iris.keybind.shaderPackSelection";
        value = "key.keyboard.unknown";
        label = "Menú de shaders (libera O; usar Opciones de video)";
        group = "Iris";
        context = "world";
      }
    ];

    paths = {
      mods_dir = "/srv/minecraft-neoforge/mods";
      hosted_files_dir = "/srv/shulkersync/files";
      output_manifest = "/srv/shulkersync/manifest.json";
      cache_file = "/var/lib/shulkersync-manifest-gen/cache.json";
      lock_file = "/var/lib/shulkersync-manifest-gen/run.lock";
      public_base_url = "https://${domain}";
    };

    # Política fail-safe: espera 15s de inactividad (da margen a descargas grandes), aborta ante mods sin resolver y valida CDN con HEAD
    behavior = {
      settle_secs = 15;
      max_settle_secs = 90;
      unresolved_policy = "fail";
      allow_empty_mods = false;
      verify_curseforge_cdn_head = true;
    };

    # Resolución automática de conflictos de teclas sensible al contexto (escanea mods locales + client_extras 1 vez por hash).
    # Opcional: si agregás `gemini_api_key` a secrets/secrets.yaml y lo pasás como GEMINI_API_KEY en el EnvironmentFile,
    # usará Gemini Flash 1 sola vez por tecla nueva conflictiva; sin la clave funciona 100% determinista con heurísticas.
    keybinds = {
      auto_resolve = true;
      scan_client_extras = true;
      ai_model = "gemini-2.5-flash";
    };

    # Overrides de lado cuando los metadatos de Modrinth/CurseForge son ambiguos: evita enviar mods server-only a los clientes
    side_overrides = {
      "spark*" = "server";
      "Chunky*" = "server";
      "servercore*" = "server";
      "alternate_current*" = "server";
      "structure_layout_optimizer*" = "server";
      "krypton_fnp*" = "server";
      "Clumps*" = "server";
      "noisium*" = "server";
      "directauth*" = "server";
      "skinrestorer*" = "server";
      "worldedit*" = "server";
      "flan*" = "server";
      "essentials-neoforge*" = "server";
      "TAB*" = "server";
      "lpcmod*" = "server";
      "EliteHolograms*" = "server";
      "LuckPerms*" = "server";
      "serverside_trolling*" = "server";
      "message-arrows*" = "server";
      "any-hat*" = "server";
      "sit-anywhere*" = "server";
      "FallingTree*" = "server";
      "rightclickharvest*" = "server";
      "healingcampfire*" = "server";
      "Amplified_Nether*" = "server";
      "DungeonsAriseSevenSeas*" = "server";
      "tidal-towns*" = "server";
      "Yungs*" = "server";
      "dungeons-and-taverns*" = "server";
      "SimplyTooltips*" = "client";
    };

    client_extras = [
      # Mejoras visuales y de realismo (EMF + ETF + FreshAnimations juntos como un solo paquete)
      {
        source = "modrinth";
        version_id = "u8G9bycc"; # Entity Model Features 3.3.17 (requerido por FreshAnimations)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "B3V6gc0V"; # Entity Texture Features 7.2.11 (requerido por FreshAnimations)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "HC1XRKGD"; # FreshAnimations v1.11.2
        target_dir = "resourcepacks";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "w4ReEpuG"; # Motschen's Better Leaves 9.6
        target_dir = "resourcepacks";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "GZpaavBa"; # Vanilla Experience+ v2.1
        target_dir = "resourcepacks";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "3vhUYQHK"; # Explosive Enhancement (NeoForge) 2.0.1
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "KduFYu4t"; # Iris 1.8.14-beta.1 (nativo para Sodium 0.8.x + compat DH; solo perfil Ultra)
        target_dir = "mods";
        category = "client_visuals";
        groups = [ "ultra" ];
      }
      {
        source = "modrinth";
        version_id = "YySsQkKF"; # Enhanced Celestials 2: Shader Support 2.0.0.4 (colores lunares con Iris/Sodium 0.8; solo perfil Ultra)
        target_dir = "mods";
        category = "client_visuals";
        groups = [ "ultra" ];
      }
      {
        source = "modrinth";
        version_id = "fokAwHpM"; # Complementary Shaders - Reimagined r5.10.1 (preseleccionado vía iris.properties; solo perfil Ultra)
        target_dir = "shaderpacks";
        category = "client_visuals";
        groups = [ "ultra" ];
      }
      {
        source = "modrinth";
        version_id = "lmC9ppNR"; # MakeUp - Ultra Fast 9.6b (alternativa liviana en shaderpacks/; solo perfil Ultra)
        target_dir = "shaderpacks";
        category = "client_visuals";
        groups = [ "ultra" ];
      }
      # Mods recomendados del cliente (rendimiento, luces dinámicas y QoL; Xaero's Minimap y World Map se sincronizan desde el servidor)
      {
        source = "modrinth";
        version_id = "npJ9iftz"; # Sodium 0.8.15
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "flCfuOlo"; # Sodium Options API 2.2.0 (dep Sodium Dynamic Lights)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "fqFbbxlH"; # TxniLib 2.1.0 (dep Sodium Dynamic Lights)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "4cI3bWuZ"; # Sodium Dynamic Lights 2.0.2
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "a9Bd2vYa"; # Xaero's Minimap & Waystones Compatibility 1.0.1
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "9I21YYxf"; # Mouse Tweaks 2.26.1
        target_dir = "mods";
        category = "client_mod";
      }
    ];

    # Overrides manuales:
    # - Distant Horizons: corre en el servidor para LODs, opcional en clientes (solo perfil `ultra`)
    # - config/sodiumdynamiclights-client.toml: activa luces dinámicas (y antorchas tiradas) por defecto en todos los perfiles
    # - config/enhancedcelestials2core/translations.json: obligatorio en todos los clientes (oculta `/ecc translate config`)
    # (El shader activo de Iris en `config/iris.properties` y `config/DistantHorizons.toml` los gestiona ShulkerSync cliente)
    manual_files = [
      {
        path = "mods/DistantHorizons-3.5.0-1.21.1-fabric-neoforge.jar";
        url = "https://cdn.modrinth.com/data/uCdwusMi/versions/tEprc6zx/DistantHorizons-3.5.0-1.21.1-fabric-neoforge.jar";
        hash = "0d939a77f8431c2c609617633b13c7fd9bc407c2a1c5fd73b8362e55c64705544e7bd2d0944f5c2069fce7cd081f7334f4e5a231cdc5cdaf156b7420e83e130b";
        hash_format = "sha512";
        size = 30336220;
        side = "both";
        category = "client_visuals";
        groups = [ "ultra" ];
      }
      {
        path = "config/sodiumdynamiclights-client.toml";
        url = "https://${domain}/files/sodiumdynamiclights-client.toml";
        hash = builtins.hashString "sha256" dynamicLightsConfigContent;
        hash_format = "sha256";
        size = builtins.stringLength dynamicLightsConfigContent;
        side = "client";
        category = "client_config";
      }
      {
        path = "config/enhancedcelestials2core/translations.json";
        url = "https://${domain}/files/ec2-translations.json";
        hash = builtins.hashString "sha256" ec2TranslationsConfigContent;
        hash_format = "sha256";
        size = builtins.stringLength ec2TranslationsConfigContent;
        side = "client";
        category = "required";
      }
    ];
  };
in
{
  environment.systemPackages = [ manifestGenPkg ];

  environment.etc."shulkersync-manifest-gen/config.toml".source = manifestGenConfig;

  # Secretos CF_API_KEY y GEMINI_API_KEY renderizados en /run/secrets/rendered (fuera de /nix/store), solo legibles por neit
  sops.secrets.gemini_api_key = { };

  sops.templates."shulkersync-manifest-gen.env" = {
    content = ''
      CF_API_KEY=${config.sops.placeholder.minecraft_cf_api_key}
      GEMINI_API_KEY=${config.sops.placeholder.gemini_api_key}
    '';
    owner = "neit";
    group = "nginx";
    mode = "0400";
  };

  # Directorio estático publicado por Nginx y carpetas de convención vigiladas por systemd:
  # - /srv/shulkersync/manifest.json: generado atómicamente por shulkersync-manifest-gen
  # - /srv/shulkersync/files/neit-guide-1.0.0.jar: enlazado declarativamente al derivation de guide-book.nix
  # - /srv/shulkersync/files/{client_configs,client_resourcepacks,client_shaders,client_mods}: archivos propios opcionales
  # Modo 2755 (setgid) con grupo `nginx`: nuevos archivos heredan el grupo para que Nginx pueda servirlos
  systemd.tmpfiles.rules = [
    "d /srv/shulkersync 2755 neit nginx -"
    "d /srv/shulkersync/files 2755 neit nginx -"
    "d /srv/shulkersync/files/client_configs 2755 neit nginx -"
    "d /srv/shulkersync/files/client_resourcepacks 2755 neit nginx -"
    "d /srv/shulkersync/files/client_shaders 2755 neit nginx -"
    "d /srv/shulkersync/files/client_mods 2755 neit nginx -"
    "L+ /srv/shulkersync/files/neit-guide-1.0.0.jar - - - - ${guideBookJar}"
    "L+ /srv/shulkersync/files/sodiumdynamiclights-client.toml - - - - ${dynamicLightsConfigFile}"
    "L+ /srv/shulkersync/files/ec2-translations.json - - - - ${ec2TranslationsConfigFile}"
  ];

  systemd.services.shulkersync-manifest-gen = {
    description = "Genera y publica atómicamente manifest.json para ShulkerSync";
    after = [
      "network-online.target"
      "systemd-tmpfiles-setup.service"
    ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    # Regenera manifest.json automáticamente en cada rebuild si cambia la config o el libro guía
    restartTriggers = [
      manifestGenConfig
      guideBookJar
      dynamicLightsConfigFile
      ec2TranslationsConfigFile
    ];

    # Evita bucles infinitos de reintentos si falla Modrinth/CurseForge o falta una clave
    unitConfig = {
      StartLimitIntervalSec = 600;
      StartLimitBurst = 5;
    };

    serviceConfig = {
      Type = "exec";
      User = "neit";
      Group = "nginx";
      StateDirectory = "shulkersync-manifest-gen";
      StateDirectoryMode = "0750";
      EnvironmentFile = config.sops.templates."shulkersync-manifest-gen.env".path;
      ExecStart = "${manifestGenPkg}/bin/shulkersync-manifest-gen --config /etc/shulkersync-manifest-gen/config.toml";
      Restart = "on-failure";
      RestartSec = "30s";

      # Endurecimiento: solo escritura en /srv/shulkersync y StateDirectory
      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectHome = true;
      ProtectSystem = "strict";
      ReadWritePaths = [ "/srv/shulkersync" ];
    };
  };

  systemd.paths.shulkersync-manifest-gen = {
    description = "Vigila cambios en mods y archivos alojados para regenerar manifest.json";
    wantedBy = [ "multi-user.target" ];
    pathConfig = {
      PathChanged = [
        "/srv/minecraft-neoforge/mods"
        "/srv/shulkersync/files"
        "/srv/shulkersync/files/client_configs"
        "/srv/shulkersync/files/client_resourcepacks"
        "/srv/shulkersync/files/client_shaders"
        "/srv/shulkersync/files/client_mods"
      ];
      # PathModified (en vez de PathChanged) detecta reemplazos del destino del symlink guide-book.nix
      PathModified = [
        "/srv/shulkersync/files/neit-guide-1.0.0.jar"
      ];
      TriggerLimitIntervalSec = "15s";
      TriggerLimitBurst = 5;
      Unit = "shulkersync-manifest-gen.service";
    };
  };

  systemd.timers.shulkersync-manifest-gen = {
    description = "Respaldo diario de regeneración del manifest.json de ShulkerSync";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      RandomizedDelaySec = "10m";
      Persistent = true;
      Unit = "shulkersync-manifest-gen.service";
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = acmeEmail;
  };

  services.nginx = {
    enable = true;
    recommendedTlsSettings = true;
    recommendedOptimisation = true;
    recommendedGzipSettings = true;

    virtualHosts.${domain} = {
      enableACME = true;
      forceSSL = true;
      root = "/srv/shulkersync";

      # Solo lectura estática (GET/HEAD) sin listado de directorios; el resto devuelve 404/405
      extraConfig = ''
        autoindex off;
        if ($request_method !~ ^(GET|HEAD)$) {
          return 405;
        }
      '';

      locations = {
        "= /manifest.json" = {
          extraConfig = ''
            limit_except GET HEAD {
              deny all;
            }
            types {
              application/json json;
            }
            default_type application/json;
            # Siempre revalida ETag/mtime para que los clientes vean cambios del servidor al instante
            add_header Cache-Control "no-cache, must-revalidate" always;
          '';
        };

        "/files/" = {
          extraConfig = ''
            limit_except GET HEAD {
              deny all;
            }
            # Artefactos propios versionados: cacheables 24h por clientes/proxies
            add_header Cache-Control "public, max-age=86400" always;
          '';
        };

        "/" = {
          return = "404";
        };
      };
    };
  };

  # Puerto 80 requerido para renovación automática de certificados TLS vía ACME HTTP-01 (y redirect a 443)
  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
