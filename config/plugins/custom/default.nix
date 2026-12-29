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

  # prettierd does not wrap prose, so line length (MD013) would flag every
  # formatted paragraph.
  extraConfigLua = ''
    table.insert(require('lint').linters.markdownlint.args, '--disable')
    table.insert(require('lint').linters.markdownlint.args, 'MD013')
  '';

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
