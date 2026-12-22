{ pkgs, lib, ... }:
{
  # Identidad centralizada del servidor (cambiar aquí actualiza guía, Nginx/ACME, manifest.json y servers.dat)
  neit.server = {
    name = "Survival NeoForge";
    dns = "losdolobu.duckdns.org";
  };

  # Arranque UEFI removible y consola serie requeridos por Oracle Cloud Ampere (ARM64)
  boot = {
    loader = {
      grub = {
        enable = true;
        efiSupport = true;
        efiInstallAsRemovable = true;
        device = "nodev";
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = false;
    };
    kernelParams = [ "console=ttyAMA0,115200" ];
  };

  zramSwap.enable = true;

  networking = {
    hostName = "neit-fabric";
    useDHCP = lib.mkDefault true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
    };
  };

  time.timeZone = "UTC";

  users.users.neit = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHe/mmyGdv+Ksa4C240zh0Wf9JchSGjIR4dZNm/vbPm9 lucas.cirille@gmail.com"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ3rckCSXp+umOc08HeDKG51pYZKFyJsUaOdV577C1iX u0_a518@localhost"
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" "@wheel" ];
    };
    # Baja prioridad de CPU/IO para que builds y GC no afecten servicios activos
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  environment.systemPackages = with pkgs; [
    neovim
    tmux
    git
    btop
    ncdu
    lsof
    tree
    curl
    wget
    jq
    dig
    tcpdump
    ghostty.terminfo # Terminfo para sesiones SSH desde Ghostty
  ];

  system.stateVersion = "26.11";
}
