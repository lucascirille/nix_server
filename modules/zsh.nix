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
    };

    shellAliases = {
      nv = "nvim";
    };

    # Evita el asistente interactivo de primera ejecución si no existe ~/.zshrc
    interactiveShellInit = ''
      zsh-newuser-install() { :; }
    '';
  };

  programs.starship = {
    enable = true;
    settings = {
      format = "$username$hostname$directory$git_branch$git_status$cmd_duration$line_break$character";

      username = {
        show_always = true;
        style_user = "bold cyan";
        style_root = "bold red";
        format = "[$user]($style)";
      };

      hostname = {
        # Muestra siempre user@host (incluso dentro de tmux) para distinguir el VPS de la máquina local
        ssh_only = false;
        style = "bold magenta";
        format = "[@$hostname]($style) ";
      };

      directory = {
        style = "bold blue";
        truncation_length = 3;
        truncate_to_repo = true;
      };

      git_branch = {
        symbol = " ";
        style = "bold green";
      };

      git_status = {
        style = "yellow";
      };

      cmd_duration = {
        min_time = 500;
        format = "⏱ [$duration](bold yellow) ";
      };

      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
    };
  };

  users.defaultUserShell = pkgs.zsh;
}
