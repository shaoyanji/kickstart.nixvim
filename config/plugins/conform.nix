{pkgs, ...}: {
  # Conform only shells out; each formatter binary has to be on PATH.
  # gofmt comes from nixvim's gopls module, which pulls in go.
  extraPackages = with pkgs; [
    alejandra
    prettierd
    ruff
    rustfmt
    shfmt
    stylua
    typstyle
  ];

  plugins.conform-nvim = {
    enable = true;

    settings = {
      notify_on_error = false;
      # C and C++ have no single style; everything else falls back to its LSP.
      format_on_save = ''
        function(bufnr)
          if vim.bo[bufnr].filetype == "c" or vim.bo[bufnr].filetype == "cpp" then
            return nil
          end
          return { timeout_ms = 500, lsp_format = "fallback" }
        end
      '';
      formatters_by_ft = {
        bash = ["shfmt"];
        css = ["prettierd"];
        go = ["gofmt"];
        html = ["prettierd"];
        javascript = ["prettierd"];
        javascriptreact = ["prettierd"];
        json = ["prettierd"];
        lua = ["stylua"];
        markdown = ["prettierd"];
        nix = ["alejandra"];
        python = ["ruff_organize_imports" "ruff_format"];
        rust = ["rustfmt"];
        sh = ["shfmt"];
        typescript = ["prettierd"];
        typescriptreact = ["prettierd"];
        typst = ["typstyle"];
        yaml = ["prettierd"];
      };
    };
  };

  keymaps = [
    {
      mode = "";
      key = "<leader>f";
      action.__raw = ''
        function()
          require('conform').format { async = true, lsp_format = "fallback" }
        end
      '';
      options.desc = "[F]ormat buffer";
    }
  ];
}
