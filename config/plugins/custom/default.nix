# Machine-local, taste-local additions. The AI editing surface lands beside
# cloak and typst rather than inside a plugin module: everything else here is
# the shape of the editor, and these are this machine's extensions to it.
{pkgs, ...}: {
  imports = [./ai.nix];

  extraPackages = with pkgs; [
    deadnix
    markdownlint-cli
    statix
  ];

  plugins = {
    # Mask values in dotenv files.
    cloak = {
      enable = true;
      settings = {
        cloak_character = "*";
        enabled = true;
        highlight_group = "Comment";
        patterns = [
          {
            cloak_pattern = "=.+";
            file_pattern = [".env*"];
          }
        ];
      };
    };

    # Lint on save, on open and when leaving insert mode.
    lint = {
      enable = true;
      lintersByFt = {
        markdown = ["markdownlint"];
        nix = ["statix" "deadnix"];
      };
      autoCmd.event = ["BufWritePost" "BufReadPost" "InsertLeave"];
    };

    typst-vim.enable = true;
    typst-preview.enable = true;
  };
}
