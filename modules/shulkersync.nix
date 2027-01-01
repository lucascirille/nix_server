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
  syncCheckJar = import ./sync-check.nix {
    inherit pkgs;
  };

  # Configs de versión para Better Compatibility Checker y neit-sync-check (siempre sincronizadas con Nix).
  # Formato idéntico al que escribe NeoForge NightConfig para evitar reescrituras y falsos "cambios pendientes".
  bccConfigContent = ''
    #General settings
    [general]
    	#The name of the modpack
    	modpackName = "${serverName}"
    	#The version of the modpack
    	modpackVersion = "${config.neit.server.sync.modpackVersion}"
    	#Use the metadata.json to determine the modpack version
    	#ONLY ENABLE THIS IF YOU KNOW WHAT YOU ARE DOING
    	useMetadata = false
    	#modpackProjectID is now deprecated and will be removed soon
    	# Default: 0
    	# Range: > 0
    	modpackProjectID = 0
  '';
  bccConfigFile = pkgs.writeText "bcc-common.toml" bccConfigContent;

  syncCheckConfigContent = ''
    # Generado automáticamente por Nix (no editar manualmente)
    server_version = "${config.neit.server.sync.serverVersion}"
    client_version = "${config.neit.server.sync.clientVersion}"
  '';
  syncCheckConfigFile = pkgs.writeText "neit-sync-check.toml" syncCheckConfigContent;

  # Config inicial de Sodium Dynamic Lights: habilita luces dinámicas (incluye antorchas tiradas con Q) en todos los perfiles.
  # Formato exacto de NeoForge NightConfig para mantener estable el hash SHA-256 tras iniciar Minecraft.
  dynamicLightsConfigContent = ''
    [sodiumdynamiclights]
    	#Lighting mode
    	#Allowed Values: OFF, SLOW, FAST, REALTIME
    	mode = "FAST"
    	#Enable entities light source.
    	entities = true
    	#Enable first-person player light source.
    	self = true
    	#Enable block entities light source.
    	block_entities = true
    	#Enables water-sensitive light sources check. This means that water-sensitive items will not light up when submerged in water.
    	water_sensitive_check = true
    	#TNT lighting mode. May be off, simple or fancy.
    	#Allowed Values: OFF, SIMPLE, FANCY
    	tnt = "SIMPLE"
    	#Creeper lighting mode. May be off, simple or fancy.
    	#Allowed Values: OFF, SIMPLE, FANCY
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

  # Preset optimizado de Complementary Shaders - Reimagined para perfil Ultra (Baja-Media equilibrada para mejor FPS)
  complementaryPresetContent = ''
    AURORA_CONDITION=2
    AURORA_STYLE_DEFINE=2
    BLOCK_REFLECT_QUALITY=1
    CAVE_LIGHTING=200
    CLOUD_QUALITY=1
    ENTITY_SHADOW=-1
    FXAA_DEFINE=-1
    LIGHTSHAFT_QUALI_DEFINE=1
    SHADOW_QUALITY=1
    WATER_REFLECT_QUALITY=1
  '';
  complementaryPresetFile = pkgs.writeText "ComplementaryReimagined_r5.10.1.zip.txt" complementaryPresetContent;

  # Config limpia de BetterF3 (rescatada de Downloads/minecraft): muestra solo FPS, coords, bioma/dimensión y RAM/GPU
  betterF3ConfigContent = ''
    general = {disable_mod = false, hide_bossbar = true, shadow_text = true, auto_start = false, animationSpeed = 1.0, always_show_ping = false, hide_debug_crosshair = false, background_color = 1867534416, space_modules = false, always_show_profiler = false, animations = true, fontScale = 1.0, hide_sidebar = true, always_show_tps = false}
    [[modules_right]]
    	name = "system"
    	name_color = 16755200
    	value_color = 5636095
    	lines = {opengl_version = false, allocation_rate = true, display = false, java_version = false, gpu_driver = false, memory_usage = true, allocated_memory = true, cpu = false, gpu_utilization = true, time = true, gpu = false}
    	enabled = true

    [[modules_left]]
    	name = "minecraft"
    	name_color = 10506797
    	value_color = 43520
    	lines = {minecraft = true}
    	enabled = true
    [[modules_left]]
    	color_high = 5635925
    	color_med = 16777045
    	name = "fps"
    	lines = {fps = true}
    	enabled = true
    	color_low = 16733525
    [[modules_left]]
    	color_x = 16733525
    	color_y = 5635925
    	color_z = 5636095
    	name = "coords"
    	name_color = 16733525
    	lines = {chunk_coords = false, player_coords = false, block_coords = true, absolute_velocity = false, velocity = false, chunk_relative_coords = false, horizontal_velocity = false}
    	enabled = true
    [[modules_left]]
    	name = "location"
    	name_color = 43520
    	value_color = 5636095
    	lines = {light = false, biome = true, rotation = false, facing = true, slime_chunk = false, local_difficulty = false, day_ticks = false, days_played = true, dimension = true, highest_block = false, highest_block_server = false, light_server = false}
    	enabled = true
  '';
  betterF3ConfigFile = pkgs.writeText "betterf3.toml" betterF3ConfigContent;

  # Snappy Blocks (CurseForge, 100% cliente): animaciones suaves al poner/picar bloques y rebote de drops
  snappyBlocksManualFile = {
    path = "mods/snappy_blocks-1.1.1-1.21.1-neoforge.jar";
    url = "https://edge.forgecdn.net/files/10582/513/snappy_blocks-1.1.1-1.21.1-neoforge.jar";
    hash = "ed636f0c7d4f41810faf226e4153e122e496c156fbe60f0353a47b4b5c947945";
    hash_format = "sha256";
    size = 897975;
    side = "client";
    category = "client_visuals";
  };

  manifestGenPkg = shulkersync-manifest-gen.packages.${pkgs.stdenv.hostPlatform.system}.default;

  tomlFormat = pkgs.formats.toml { };
  manifestGenData = {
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
        description = "Ideal para PCs gama baja: Sodium + Entity Culling + ImmediatelyFast + Sodium Extra + luces dinámicas, sin shaders ni audio/efectos pesados.";
        include_categories = [
          "client_mod"
          "client_config"
        ];
      }
      {
        id = "mas-realismo";
        name = "Más realismo";
        description = "Todo lo de Más FPS + audio inmersivo (Sound Physics con Voice Chat, AmbientSounds, pisadas), animaciones, hojas cayendo y Vanilla+, sin shaders ni Distant Horizons.";
        include_categories = [
          "client_mod"
          "client_visuals"
          "client_config"
        ];
      }
      {
        id = "ultra";
        name = "Ultra (Shaders + Horizonte)";
        description = "Todo lo de Más realismo + Iris, Complementary Shaders - Reimagined (con preset optimizado y MakeUp como alternativa) y Distant Horizons.";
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
        key = "key_key.swem.horse.kick";
        value = "key.keyboard.unknown";
        label = "Caballo: patear (libera X para Zoom)";
        group = "SWEM";
        context = "mount:horse";
      }
      {
        key = "key_key.dragon_down";
        value = "key.keyboard.f6";
        label = "Dragón: descender (libera X para Zoom)";
        group = "Ice & Fire";
        context = "mount:dragon";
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
      {
        key = "key_key.ok_zoomer.zoom";
        value = "key.keyboard.x";
        label = "Zoom (libera C para mochila)";
        group = "OK Zoomer";
        context = "world";
      }
      {
        key = "key_key.presencefootsteps.settings";
        value = "key.keyboard.unknown";
        label = "Opciones de pisadas (libera F10 para shaders)";
        group = "Presence Footsteps";
        context = "world";
      }
      {
        key = "key_key.cataclysm.ability";
        value = "key.keyboard.right.alt";
        label = "Habilidad de arma (libera V para voz)";
        group = "Cataclysm";
        context = "world";
      }
      {
        key = "key_key.cataclysm.helmet_ability";
        value = "key.keyboard.home";
        label = "Habilidad de casco (libera C para mochila)";
        group = "Cataclysm";
        context = "world";
      }
      {
        key = "key_key.cataclysm.chestplate_ability";
        value = "key.keyboard.end";
        label = "Habilidad de pechera (libera Y para Xaero)";
        group = "Cataclysm";
        context = "world";
      }
      {
        key = "key_key.cataclysm.boots_ability";
        value = "key.keyboard.insert";
        label = "Habilidad de botas (libera V para voz)";
        group = "Cataclysm";
        context = "world";
      }
      {
        key = "key_supplementaries.keybind.quiver";
        value = "key.keyboard.backslash";
        label = "Carcaj de flechas (libera V para voz)";
        group = "Supplementaries";
        context = "world";
      }
      {
        key = "key_key.recruits.command_screen_key";
        value = "key.keyboard.j";
        label = "Órdenes de reclutas (libera R para velas)";
        group = "Villager Recruits";
        context = "world";
      }
      {
        key = "key_key.recruits.team_screen_key";
        value = "key.keyboard.left.bracket";
        label = "Facciones de reclutas (libera U para marcas)";
        group = "Villager Recruits";
        context = "world";
      }
      {
        key = "key_key.recruits.map_screen_key";
        value = "key.keyboard.unknown";
        label = "Mapa de claims de Recruits (desactivado; libera M para Xaero)";
        group = "Villager Recruits";
        context = "world";
      }
      {
        key = "key_key.firstperson.toggle";
        value = "key.keyboard.f12";
        label = "Alternar cuerpo en 1ª persona (libera F6 para dragón)";
        group = "First-Person Model";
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
      "async-locator-refined*" = "server";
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
      "Incendium*" = "server";
      "lithostitched*" = "server";
      "Terralith*" = "server";
      "tectonic*" = "server";
      "Nullscape*" = "server";
      "cristellib*" = "server";
      "t_and_t*" = "server";
      "DungeonsAriseSevenSeas*" = "server";
      "tidal-towns*" = "server";
      "Yungs*" = "server";
      "dungeons-and-taverns*" = "server";
      "SimplyTooltips*" = "client";
    };

    client_extras = [
      # Mejoras visuales, audio inmersivo y realismo (perfil `Más realismo` y `Ultra`)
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
        version_id = "Mhvuk1Hn"; # FreshAnimations v1.11.3
        target_dir = "resourcepacks";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "vrCmJytA"; # Fresh Animations: All Extensions v1.10.3 (Details, Emissive, Objects, Quivers, Spiders, Creepers)
        target_dir = "resourcepacks";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "jRAsb6KQ"; # Better Lanterns v1.2 (1.21.1, modelos 3D de faroles y cadenas)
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
        version_id = "FzWntP3D"; # Sound Physics Remastered 1.5.5 (ecos en cuevas + integración Simple Voice Chat)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "Z1K0Wxbf"; # CreativeCore 2.13.59 (dep AmbientSounds 6)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "T5hbW7m4"; # AmbientSounds 6.4.1 (sonido ambiental por bioma/dimensión)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "f3SxKzof"; # Presence Footsteps (NeoForge) 1.12.0-beta.1 (pisadas realistas por material)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "ZTfOTZtM"; # Falling Leaves 2.6.0 (hojas cayendo de los árboles)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "1Cj3QYAu"; # Subtle Effects 1.15.3 (partículas sutiles en antorchas/agua/golpes)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "wu7rqD9A"; # Not Enough Animations 1.12.8 (animaciones en 3ª persona)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "UnFqHSAN"; # First-Person Model 2.8.0 (cuerpo y animaciones visibles en 1ª persona; usa Not Enough Animations)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "XGN44vPK"; # Munch 1.0.6 (animaciones de mordidas y sorbos para todas las comidas/bebidas, incluido Farmer's Delight)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "OoBtZ9io"; # 3D Skin Layers 1.12.0 (relieve 3D en skins)
        target_dir = "mods";
        category = "client_visuals";
      }
      {
        source = "modrinth";
        version_id = "aG5y4JUQ"; # Better Third Person 1.9.0 (cámara libre 360° en 3ª persona)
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
      # Mods recomendados del cliente (perfil `Más FPS` para PCs gama baja; heredado en todos los perfiles)
      {
        source = "modrinth";
        version_id = "npJ9iftz"; # Sodium 0.8.15
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "pp9lpd91"; # Entity Culling 1.12.3 (oculta entidades/cofres tras paredes)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "I578nxbz"; # ImmediatelyFast 1.6.16 (optimiza HUD, texto, mapas y entidades)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "EFEzBx1v"; # Sodium Extra 0.9.7 (ajustes granulares de partículas/niebla/animaciones)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "j25gmOs5"; # Reese's Sodium Options 2.2.9 (menú de video de Sodium mejorado)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "EmO1J3rE"; # Sodium Options API 2.2.1 (dep Sodium Dynamic Lights)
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
        version_id = "9I21YYxf"; # Mouse Tweaks 2.26.1
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "FjTYILOi"; # Better Advancements 0.4.3.21 (árbol de logros legible)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "byiGSVuQ"; # OK Zoomer 10.0.0-beta.15 (zoom suave en tecla X)
        target_dir = "mods";
        category = "client_mod";
      }
      {
        source = "modrinth";
        version_id = "maXNB1dn"; # BetterF3 11.0.3 (pantalla F3 limpia con colores; usa Cloth Config)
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
      snappyBlocksManualFile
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
      {
        path = "shaderpacks/ComplementaryReimagined_r5.10.1.zip.txt";
        url = "https://${domain}/files/ComplementaryReimagined_r5.10.1.zip.txt";
        hash = builtins.hashString "sha256" complementaryPresetContent;
        hash_format = "sha256";
        size = builtins.stringLength complementaryPresetContent;
        side = "client";
        category = "client_config";
        groups = [ "ultra" ];
      }
      {
        path = "config/betterf3.toml";
        url = "https://${domain}/files/betterf3.toml";
        hash = builtins.hashString "sha256" betterF3ConfigContent;
        hash_format = "sha256";
        size = builtins.stringLength betterF3ConfigContent;
        side = "client";
        category = "client_config";
      }
      {
        path = "config/bcc-common.toml";
        url = "https://${domain}/files/bcc-common.toml";
        hash = builtins.hashString "sha256" bccConfigContent;
        hash_format = "sha256";
        size = builtins.stringLength bccConfigContent;
        side = "client";
        category = "required";
      }
      {
        path = "config/neit-sync-check.toml";
        url = "https://${domain}/files/neit-sync-check.toml";
        hash = builtins.hashString "sha256" syncCheckConfigContent;
        hash_format = "sha256";
        size = builtins.stringLength syncCheckConfigContent;
        side = "client";
        category = "required";
      }
    ];
  };

  manifestGenConfig = tomlFormat.generate "shulkersync-manifest-gen.toml" manifestGenData;

  # Hash automático de todos los mods/configs/perfiles/teclas exclusivos de cliente (cambios aquí disparan aviso opcional)
  computedClientVersion = builtins.substring 0 8 (
    builtins.hashString "sha256" (
      builtins.toJSON {
        inherit
          dynamicLightsConfigContent
          ec2TranslationsConfigContent
          complementaryPresetContent
          betterF3ConfigContent
          snappyBlocksManualFile
          ;
        client_extras = manifestGenData.client_extras;
        optional_groups = manifestGenData.optional_groups;
        recommended_keybinds = manifestGenData.recommended_keybinds;
      }
    )
  );
in
{
  neit.server.sync.clientVersion = computedClientVersion;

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
    "L+ /srv/shulkersync/files/neit-sync-check-1.0.0.jar - - - - ${syncCheckJar}"
    "L+ /srv/shulkersync/files/sodiumdynamiclights-client.toml - - - - ${dynamicLightsConfigFile}"
    "L+ /srv/shulkersync/files/ec2-translations.json - - - - ${ec2TranslationsConfigFile}"
    "L+ /srv/shulkersync/files/ComplementaryReimagined_r5.10.1.zip.txt - - - - ${complementaryPresetFile}"
    "L+ /srv/shulkersync/files/betterf3.toml - - - - ${betterF3ConfigFile}"
    "L+ /srv/shulkersync/files/bcc-common.toml - - - - ${bccConfigFile}"
    "L+ /srv/shulkersync/files/neit-sync-check.toml - - - - ${syncCheckConfigFile}"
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
      syncCheckJar
      dynamicLightsConfigFile
      ec2TranslationsConfigFile
      complementaryPresetFile
      betterF3ConfigFile
      bccConfigFile
      syncCheckConfigFile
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
      # PathModified (en vez de PathChanged) detecta reemplazos del destino de symlinks declarativos
      PathModified = [
        "/srv/shulkersync/files/neit-guide-1.0.0.jar"
        "/srv/shulkersync/files/neit-sync-check-1.0.0.jar"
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

        "= /files/bcc-common.toml" = {
          extraConfig = ''
            limit_except GET HEAD {
              deny all;
            }
            add_header Cache-Control "no-cache, must-revalidate" always;
          '';
        };

        "= /files/neit-sync-check.toml" = {
          extraConfig = ''
            limit_except GET HEAD {
              deny all;
            }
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
