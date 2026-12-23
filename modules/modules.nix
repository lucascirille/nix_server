# Índice central de módulos NixOS del VPS (guide-book.nix es un builder puro, no un módulo NixOS)
{ ... }:
{
  imports = [
    ./server-meta.nix
    ./disk-config.nix
    ./sops.nix
    ./zsh.nix
    ./minecraft.nix
    ./shulkersync.nix
  ];
}
