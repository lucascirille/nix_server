{ pkgs, lib, ... }:
{
  # Identidad y recursos centralizados del servidor (al escalar el VPS, ajustar solo `resources`)
  neit.server = {
    name = "Survival NeoForge";
    dns = "losdolobu.duckdns.org";
    # Capacidad actual: Oracle Cloud Ampere ARM64 (4 vCPU, 24 GB RAM).
    resources = {
      cpus = 4;
      containerMemoryGb = 16;
      jvmHeapGb = 12;
      viewDistance = 12;
      simulationDistance = 6;
    };
  };

  # Arranque UEFI removible y consola serie requeridos por Oracle Cloud Ampere (ARM64)
  boot = {
    growPartition = true; # Expande automáticamente la partición GPT sda2 al agrandar el Boot Volume en OCI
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

  # Swap comprimido en RAM para absorber picos de GC de Java sin desgastar el disco de OCI
  zramSwap.enable = true;

  # Expande automáticamente el filesystem ext4 tras `boot.growPartition` al escalar el Boot Volume
  fileSystems."/".autoResize = true;

  networking = {
    hostName = "neit-fabric";
    useDHCP = lib.mkDefault true;
    firewall = {
      enable = true;
      # Solo SSH aquí; los puertos de Minecraft (25565/24454) y Nginx (80/443) se abren en sus módulos
      allowedTCPPorts = [ 22 ];
    };
  };

  # Host en UTC para logs/timers consistentes; el contenedor de Minecraft usa ART por separado
  time.timeZone = "UTC";

  users.users.neit = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHe/mmyGdv+Ksa4C240zh0Wf9JchSGjIR4dZNm/vbPm9 lucas.cirille@gmail.com"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ3rckCSXp+umOc08HeDKG51pYZKFyJsUaOdV577C1iX u0_a518@localhost"
    ];
  };

  # Acceso sin contraseña aceptable porque SSH solo permite claves públicas y bloquea root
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
      # Otorga privilegios equivalentes a root sobre el nix-daemon a @wheel (requerido para deploys remotos)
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

  # No cambiar tras el aprovisionamiento inicial; controla defaults de estado histórico en NixOS
  system.stateVersion = "26.11";
}
