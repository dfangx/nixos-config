{ config, lib, ... }:
{
  options.fzf.enable = lib.mkEnableOption "Enable fzf";
  config = lib.mkIf config.fzf.enable {
    programs.fzf = {
      enable = true;
      enableBashIntegration = true;
      tmux.enableShellIntegration = true;
      defaultCommand = "fd -H";
      defaultOptions = [
        "--height=90%"
        "--info=inline"
        "--border"
      ];
      changeDirWidget.command = "fd -t d . ${config.home.homeDirectory}";
      fileWidget.command = config.programs.fzf.defaultCommand;
    };
  };
}
