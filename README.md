# kickstart.nixvim — minimal

A small Neovim configuration built on [nixvim](https://github.com/nix-community/nixvim):
one core module, seven main plugin modules, and a custom extension, with no
plugin manager, Mason, or `lazy.nvim`.
Plugins and grammars are packaged by Nix. This repo ignores `flake.lock`, so
different checkouts or fresh runs can resolve different input revisions. To
reuse the same revisions across machines, keep the lock file in the flake
that consumes this one.

## Use it

Add this to your flake (nixpkgs input follows are the consumer's business):

```nix
{
  inputs.kickstart-nixvim.url = "github:shaoyanji/kickstart.nixvim";
}
```

Then include this in your Home Manager modules, with `inputs` in scope:

```nix
{
  imports = [inputs.kickstart-nixvim.homeManagerModules.default];
  programs.nixvim.enable = true;
}
```

`nixosModules.default` and `darwinModules.default` are the same module for the
other two hosts.

Standalone, with Nix and flakes enabled:

```bash
nix run github:shaoyanji/kickstart.nixvim
```

## What is in it

| Path | Contents |
| :--- | :--- |
| `nixvim.nix` | the import list, options, keymaps, yank highlight, diagnostics |
| `config/plugins/lsp.nix` | `nixd` (alejandra formatting), `lua_ls`, basedpyright, ts_ls, gopls, rust_analyzer, clangd, bashls, yamlls, jsonls, marksman, tinymist, plus lazydev |
| `config/plugins/cmp.nix` | blink.cmp on the Lua matcher, sources `lsp` `path` `snippets` `buffer`, friendly-snippets via LuaSnip |
| `config/plugins/treesitter.nix` | 28 nixpkgs grammars, native indent |
| `config/plugins/telescope.nix` | picker with `fzf-native` and `ui-select` |
| `config/plugins/conform.nix` | format on save (except C and C++), per-language formatters (alejandra, prettierd, ruff, shfmt, rustfmt, gofmt, typstyle, stylua), LSP fallback |
| `config/plugins/ui.nix` | which-key, mini.statusline/pairs/surround (surround on `gs`), gitsigns |
| `config/plugins/navigation.nix` | flash, oil, trouble |
| `config/plugins/custom/` | Cloak, Typst, nvim-lint (markdownlint, statix, deadnix), Minuet ghost text, and the Sidekick CLI integration |

This config uses Neovim's default LSP mappings, including `K`, `grn`, `gra`,
`grr`, `gri`, and `gO`. The table below lists this config's own mappings:

| Key | Action |
| :--- | :--- |
| `<leader>sf` / `sg` / `sd` / `sk` / `sh` | files, grep, diagnostics, keymaps, help |
| `<leader><leader>` | open buffers |
| `<leader>f` | format buffer |
| `<leader>q` | diagnostics to the window's location list |
| `<leader>bd` | delete buffer |
| `]c` / `[c` | next / previous git hunk |
| `<leader>hs` / `hr` / `hS` / `hR` / `hp` / `hb` / `hd` / `hD` | stage, reset hunk; stage, reset buffer; preview, blame, diff, diff against `~` |
| `<leader>tb` | toggle current-line blame |
| `s` / `S` / `r` / `R` / `<C-s>` (command mode) | flash jump, treesitter, remote, treesitter search, toggle |
| `gsa` / `gsd` / `gsr` / `gsf` / `gsF` / `gsh` / `gsn` | mini.surround add, delete, replace, find, find left, highlight, update lines |
| `-` | open the parent directory in oil |
| `<leader>xx` / `xX` / `xs` / `xl` / `xL` / `xQ` | Trouble: diagnostics, buffer diagnostics, symbols, LSP, loclist, quickfix |
| `<C-hjkl>` | window focus |
| `<Esc>` | clear search highlight |
| `<Esc><Esc>` | exit terminal mode |
| `<Tab>` (insert mode) | accept ghost text, jump to the next snippet stop, or insert a tab |
| `<A-a>` / `<A-l>` / `<A-]>` / `<A-[>` | accept / accept line / next / previous ghost text |
| `<leader>aa` / `<leader>as` | toggle the Sidekick CLI / send context or the selection to it |

## AI completion

`config/plugins/custom/ai.nix` puts [minuet](https://github.com/milanglacier/minuet-ai.nvim)
ghost text in supported filetypes. It chooses one provider at startup, in this
order (empty variables are treated as unset):

1. `MINUET_PROVIDER` explicitly selects a provider.
2. Otherwise, `GEMINI_API_KEY` selects hosted Gemini (`gemini`).
3. Otherwise, `INFRON_API_KEY` selects hosted Infron chat (`openai_compatible`).
4. Otherwise, `openai_fim_compatible` uses a LAN fill-in-the-middle (FIM)
   endpoint by default.

**Hosted completion sends surrounding code to the provider.** A Gemini or
Infron key inherited from your shell can enable hosted requests without any
config edits. To keep completion on your LAN, set
`MINUET_PROVIDER=openai_fim_compatible` and leave `MINUET_ENDPOINT` unset or
point it at your own LAN server. The LAN default is a separate machine, not an
in-process or offline model, and it does not require a cloud account.

The FIM provider reads these settings:

```lua
vim.env.MINUET_ENDPOINT      -- default http://eisen.lan/v1/completions
vim.env.MINUET_MODEL         -- default qwen3.6-35b-a3b
vim.env.MINUET_API_KEY_NAME  -- default TERM; a local server ignores the header
```

A hosted FIM service that uses the same `/completions` shape can use the same
provider. For example, to use DeepSeek's FIM endpoint, select FIM explicitly
so an inherited Gemini or Infron key cannot override it. Set
`DEEPSEEK_API_KEY` separately in your environment; the config stores only its
name, not its value:

```sh
export MINUET_PROVIDER=openai_fim_compatible
export MINUET_ENDPOINT=https://api.deepseek.com/beta/completions
export MINUET_MODEL=deepseek-flash
export MINUET_API_KEY_NAME=DEEPSEEK_API_KEY
```

The Infron chat provider uses `MINUET_CHAT_ENDPOINT`, `MINUET_CHAT_MODEL`,
and `MINUET_CHAT_API_KEY_NAME`. Gemini uses `MINUET_GEMINI_MODEL` and
`MINUET_GEMINI_API_KEY_NAME`. The key-name overrides change where the selected
provider reads its credential, not the startup selection order above.

Minuet requests one candidate per trigger, with a six-second request timeout.
It shows suggestions as ghost text, separate from blink.cmp's completion menu.

## Check

```bash
nix flake check     # builds the editor, starts it headless, runs it as a test
nix fmt             # alejandra
```

CI runs `nix flake check --print-build-logs` on pushes to `main` and on pull
requests (`.github/workflows/ci.yml`).
