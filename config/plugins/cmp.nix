{
  plugins.luasnip = {
    enable = true;
    # Lazy-load the VS Code style snippets that friendly-snippets ships.
    fromVscode = [{}];
  };
  plugins.friendly-snippets.enable = true;

  plugins.blink-cmp = {
    enable = true;

    settings = {
      keymap.preset = "default";
      appearance.nerd_font_variant = "mono";
      # The Rust matcher downloads a prebuilt binary at runtime; the Lua one is
      # the reason this config has no network dependency after activation.
      fuzzy.implementation = "lua";
      signature.enabled = true;
      snippets.preset = "luasnip";
      sources.default = [
        "lsp"
        "path"
        "snippets"
        "buffer"
      ];
    };
  };
}
