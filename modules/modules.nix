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
