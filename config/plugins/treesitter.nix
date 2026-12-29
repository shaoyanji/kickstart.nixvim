{pkgs, ...}: {
  plugins.treesitter = {
    enable = true;

    indent.enable = true;

    # Grammars come from nixpkgs, never from `:TSInstall`.
    grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
      bash
      c
      cpp
      css
      diff
      gitcommit
      gitignore
      go
      html
      javascript
      json
      json5
      just
      lua
      markdown
      markdown_inline
      nix
      python
      query
      regex
      rust
      toml
      tsx
      typescript
      typst
      vim
      vimdoc
      yaml
    ];

    settings.highlight.enable = true;
  };
}
