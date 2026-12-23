{ pkgs, ... }:
let
  # Deriva la clave age desde la host key SSH del VPS y abre sops sin correr el editor como root
  better-sops = pkgs.writeShellScriptBin "better-sops" ''
    set -euo pipefail
    export SOPS_AGE_KEY
    SOPS_AGE_KEY="$(/run/wrappers/bin/sudo ${pkgs.ssh-to-age}/bin/ssh-to-age -private-key -i /etc/ssh/ssh_host_ed25519_key)"
    export SOPS_EDITOR="${pkgs.neovim}/bin/nvim"

    if [ "$#" -eq 0 ] && [ -f secrets/secrets.yaml ]; then
      exec ${pkgs.sops}/bin/sops secrets/secrets.yaml
    fi
    exec ${pkgs.sops}/bin/sops "$@"
  '';
in
{
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";

    # Deriva la clave age desde la host key SSH del VPS (debe coincidir con la clave pública en .sops.yaml)
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    # Solo se usa age; evita importar /etc/ssh/ssh_host_rsa_key en GPG en cada activación
    gnupg.sshKeyPaths = [ ];
  };

  environment.systemPackages = with pkgs; [
    sops
    age
    ssh-to-age
    better-sops
  ];
}
