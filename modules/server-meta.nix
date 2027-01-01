# Opciones declarativas compartidas para mantener nombre, slug y DNS sincronizados entre módulos
{ config, lib, ... }:
let
  # Normaliza al alfabeto estricto [a-z0-9-_] que exige ShulkerSync para `server.slug`
  slugify =
    str:
    let
      lower = lib.toLower str;
      ascii = builtins.replaceStrings
        [ "á" "é" "í" "ó" "ú" "ñ" "ü" ]
        [ "a" "e" "i" "o" "u" "n" "u" ]
        lower;
      parts = builtins.filter (x: builtins.isString x && x != "") (
        builtins.split "[^a-z0-9_-]+" ascii
      );
    in
    lib.concatStringsSep "-" parts;
in
{
  options.neit.server = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "Survival NeoForge";
      description = "Nombre visible del servidor de Minecraft (usado en guía, manifest y servers.dat).";
    };

    slug = lib.mkOption {
      type = lib.types.str;
      default = slugify config.neit.server.name;
      defaultText = lib.literalExpression "slugify config.neit.server.name";
      description = "Identificador slug del servidor para ShulkerSync ([a-z0-9-_]). Se deriva automáticamente de `name` salvo override explícito.";
    };

    dns = lib.mkOption {
      type = lib.types.str;
      default = "losdolobu.duckdns.org";
      description = "Dominio/DNS público del servidor (usado por Nginx, ACME, manifest y servers.dat).";
    };

    # Recursos del contenedor de Minecraft (ajustar en `configuration.nix` al escalar el VPS)
    resources = {
      cpus = lib.mkOption {
        type = lib.types.ints.positive;
        default = 3;
        description = "Cantidad máxima de vCPUs asignadas al contenedor mc-neoforge.";
      };

      containerMemoryGb = lib.mkOption {
        type = lib.types.ints.positive;
        default = 12;
        description = "Techo de RAM del contenedor Podman en GB (dejar margen para JVM off-heap + SO del host).";
      };

      jvmHeapGb = lib.mkOption {
        type = lib.types.ints.positive;
        default = 10;
        description = "Heap JVM (-Xmx/-Xms) en GB; debe ser menor que containerMemoryGb (recomendado ~2 GB menos).";
      };

      viewDistance = lib.mkOption {
        type = lib.types.ints.positive;
        default = 10;
        description = "VIEW_DISTANCE del servidor de Minecraft.";
      };

      simulationDistance = lib.mkOption {
        type = lib.types.ints.positive;
        default = 6;
        description = "SIMULATION_DISTANCE del servidor de Minecraft.";
      };
    };

    # Versiones automáticas derivadas en Nix para BCC y neit-sync-check:
    # - serverVersion: hash de mods compartidos (cambio = actualización obligatoria en login)
    # - clientVersion: hash de mods/configs exclusivos de cliente (cambio = aviso opcional)
    sync = {
      serverVersion = lib.mkOption {
        type = lib.types.str;
        default = "00000000";
        description = "Hash corto de mods compartidos servidor+cliente (bloquea ingreso si difiere).";
      };

      clientVersion = lib.mkOption {
        type = lib.types.str;
        default = "00000000";
        description = "Hash corto de mods/configs exclusivos de cliente (aviso opcional si difiere).";
      };

      modpackVersion = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        default = "${config.neit.server.sync.serverVersion}-${config.neit.server.sync.clientVersion}";
        description = "Versión combinada publicada en Better Compatibility Checker (server-client).";
      };
    };
  };

  config.assertions = [
    {
      assertion = config.neit.server.resources.jvmHeapGb < config.neit.server.resources.containerMemoryGb;
      message = "neit.server.resources.jvmHeapGb debe ser estrictamente menor que containerMemoryGb para dejar margen off-heap a la JVM.";
    }
  ];
}
