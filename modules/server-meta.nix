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
  };
}
