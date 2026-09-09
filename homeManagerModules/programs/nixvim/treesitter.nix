{
  plugins = {
    treesitter = {
      enable = true;
      folding.enable = true;
      settings = {
        ensure_installed = "all";
        indent.enable = true;
      };
    };
    treesitter-refactor.enable = false;
  };
}
