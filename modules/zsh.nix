{ pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      plugins = [
        "git"
        "sudo"
      ];
      theme = "robbyrussell";
    };

    shellAliases = {
      nv = "nvim";
    };

    # Evita el asistente interactivo de primera ejecución si no existe ~/.zshrc
    interactiveShellInit = ''
      zsh-newuser-install() { :; }
    '';
  };

  users.defaultUserShell = pkgs.zsh;
}
