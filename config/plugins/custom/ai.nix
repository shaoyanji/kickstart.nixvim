# Ghost text from a FIM endpoint, or from a chat model when the route has no
# infill.
#
# The FIM shape is `/completions` with `suffix` filled in — a llama.cpp `--jinja`
# build, this fleet's Strata MoE on eisen, or a hosted FIM API. A hosted
# provider that speaks the same shape needs no code path of its own, only three
# values, so they are variables with a local default rather than a second
# backend. With no server reachable the plugin fails one request and the editor
# behaves as if it were absent.
#
# Local (the default, no account, no token):
#
#   MINUET_ENDPOINT   http://eisen.lan/v1/completions
#   MINUET_MODEL      qwen3.6-35b-a3b
#   MINUET_API_KEY_NAME  TERM   (a local server ignores the header)
#
# Hosted, e.g. DeepSeek's beta FIM (`prompt` + `suffix`, 4K max, billed per
# call like chat — 4K tokens is the ceiling, not a target):
#
#   vim.env.MINUET_ENDPOINT = "https://api.deepseek.com/beta/completions"
#   vim.env.MINUET_MODEL = "deepseek-flash"
#   vim.env.MINUET_API_KEY_NAME = "DEEPSEEK_API_KEY"
#
# Infron (llm.onerouter.pro) is the second path, and it has no infill endpoint:
# `/v1/completions` is a 404 upstream for deepseek/deepseek-v4-flash-0731:free,
# and the qwen free id answers a plain prompt there but rejects every `suffix`
# with "suffix is not currently supported" (measured 2026-11-18). What the route
# does serve is `/v1/chat/completions`, so minuet's `openai_compatible` provider
# carries the text before the cursor and the text after it in one chat turn.
# That is not infill — the model reads the following code as prompt text rather
# than through a suffix channel, so a suggestion can repeat what is already
# below the cursor — but it is the only ghost text this route can produce. Both
# ids it names are `:free`, which the router bills at zero: the account balance
# is not touched. A chat completion shaped like the prompt below returned
# `return a + b`, the line a FIM endpoint would have produced.
#
# Which provider runs is decided once, at setup: MINUET_PROVIDER wins if set,
# otherwise gemini when GEMINI_API_KEY is in the environment, otherwise the
# hosted chat route when INFRON_API_KEY is, otherwise the local FIM. Exporting
# the key is therefore the whole switch, and an editor on a machine without it
# never calls the network.
#
# Gemini is the Google-AI-Studio lane: a free API key from aistudio.google.com
# and nothing else. It answers through the chat channel like infron does, but
# the free tier is Google's own — no router balance, no `:free` id to keep
# current. gemini-4-hydrogen is the Gemini 4 id the public API serves
# (measured 2026-12-03: the id resolves, the -high variant is agy-internal
# and 404s here); it demand-spikes into 503s, so gemini-3.1-flash-lite is
# the documented fallback — set MINUET_GEMINI_MODEL to trade down.
#
# The key name is indirection on purpose: minuet resolves a variable name
# (`get_api_key` does `vim.env[name]`), so the secret never lands in this file or
# in a store path, and exporting the variable is the whole switch.
#
# Per machine, set them without touching this file:
#
#   programs.nixvim.extraConfigLuaPre = ''
#     vim.env.MINUET_ENDPOINT = "https://eisen.cloudforest-kardashev.ts.net/v1/completions"
#     vim.env.MINUET_MODEL = "qwen3.6-35b-a3b"
#   ''
{lib, pkgs, ...}: {
  plugins.minuet = {
    enable = true;

    settings = {
      provider = lib.mkLuaInline ''
        (function()
          if (vim.env.MINUET_PROVIDER or "") ~= "" then return vim.env.MINUET_PROVIDER end
          if (vim.env.GEMINI_API_KEY or "") ~= "" then return "gemini" end
          if (vim.env.INFRON_API_KEY or "") ~= "" then return "openai_compatible" end
          return "openai_fim_compatible"
        end)()
      '';

      # One candidate per trigger. The default is 3, and on a CPU-bound host or
      # a billed endpoint that is three forward passes per pause for one line of
      # ghost text; cycling candidates is what `<A-]>` is for.
      n_completions = 1;

      # A hosted round trip is slower than a request to a machine on the LAN; the
      # plugin's default gives up while the answer is still in flight.
      request_timeout = 6;

      provider_options = {
        openai_fim_compatible = {
          # A variable name, not a key: a local server ignores the header and the
          # client only requires that the variable exists.
          api_key = lib.mkLuaInline "vim.env.MINUET_API_KEY_NAME or 'TERM'";
          name = "fim";
          model = lib.mkLuaInline "vim.env.MINUET_MODEL or 'qwen3.6-35b-a3b'";
          end_point = lib.mkLuaInline "vim.env.MINUET_ENDPOINT or 'http://eisen.lan/v1/completions'";
          stream = true;
          optional = {
            # Ghost text is worth about one screen line: past that the operator is
            # reading a diff, not accepting a completion.
            max_tokens = 128;
            temperature = 0.2;
          };
        };

        openai_compatible = {
          # `name` is the label minuet prints in its notifications, not a model.
          name = "infron";
          api_key = lib.mkLuaInline "vim.env.MINUET_CHAT_API_KEY_NAME or 'INFRON_API_KEY'";
          model = lib.mkLuaInline "vim.env.MINUET_CHAT_MODEL or 'deepseek/deepseek-v4-flash-0731:free'";
          end_point = lib.mkLuaInline "vim.env.MINUET_CHAT_ENDPOINT or 'https://llm.onerouter.pro/v1/chat/completions'";
          stream = true;
          optional = {
            max_tokens = 128;
            temperature = 0.2;
          };
        };

        gemini = {
          api_key = lib.mkLuaInline "vim.env.MINUET_GEMINI_API_KEY_NAME or 'GEMINI_API_KEY'";
          model = lib.mkLuaInline "vim.env.MINUET_GEMINI_MODEL or 'gemini-4-hydrogen'";
          stream = true;
          optional = {
            generationConfig = {
              maxOutputTokens = 128;
              # thinking burns latency budget ghost text does not have.
              thinkingConfig.thinkingBudget = 0;
            };
          };
        };
      };

      virtualtext = {
        enabled = true;
        # FIM costs a forward pass on a CPU-bound host, so the trigger list is
        # the filetypes this config actually edits rather than "*".
        auto_trigger_ft = [
          "nix"
          "lua"
          "python"
          "rust"
          "go"
          "sh"
          "typescript"
          "javascript"
          "c"
          "cpp"
          "yaml"
          "json"
          "markdown"
        ];
        keymap = {
          accept = "<A-a>";
          accept_line = "<A-l>";
          next = "<A-]>";
          prev = "<A-[>";
        };
      };
    };
  };

  # The agent lane: sidekick drives an AI coding CLI in a terminal split.
  # gemini-cli is bundled here; agy — Google's Antigravity CLI, the successor
  # of gemini-cli and the route to the Gemini 4 models — is not in nixpkgs
  # (it self-installs to ~/.local/bin), so its tool entry is declared and
  # sidekick picks it up wherever agy is already on PATH. Both sign in with a
  # personal Google account; the free tier is the whole point.
  extraPackages = with pkgs; [
    gemini-cli
    curl
  ];

  plugins.sidekick = {
    enable = true;
    # nixpkgs wires copilot-language-server (unfree) into runtimeDeps for the
    # NES feature; NES is off here, so strip it rather than license it.
    package = pkgs.vimPlugins.sidekick-nvim.overrideAttrs (old: {
      runtimeDeps = builtins.filter (
        dep: !(builtins.match "copilot-language-server.*" (dep.pname or "") != null)
      ) (old.runtimeDeps or [ ]);
    });
    settings = {
      # NES (next-edit-suggestions) is backed by the Copilot language server;
      # neither gemini-cli nor agy provides a NES feed, so keep it off.
      nes.enabled = false;
      cli.tools = {
        agy.cmd = [ "agy" ];
      };
    };
  };

  keymaps = [
    {
      # Ghost text is the copilot-shaped interaction: type, pause, Tab.
      # Falls through to a snippet jump, then a literal tab, when no
      # suggestion is visible.
      mode = "i";
      key = "<Tab>";
      action.__raw = ''
        function()
          local ok, vt = pcall(require, "minuet.virtualtext")
          if ok and vt.action.is_visible() then
            vt.action.accept()
            return ""
          end
          local ok2, ls = pcall(require, "luasnip")
          if ok2 and ls.jumpable(1) then
            ls.jump(1)
            return ""
          end
          return "\t"
        end
      '';
      options = {
        expr = true;
        desc = "Accept ghost text, jump snippet, or insert tab";
      };
    }
    {
      mode = "n";
      key = "<leader>aa";
      action.__raw = "function() require('sidekick.cli').toggle({ focus = true }) end";
      options = {
        desc = "Toggle AI agent (sidekick)";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>as";
      action.__raw = "function() require('sidekick.cli').send({ msg = '{this}' }) end";
      options = {
        desc = "Send this/selection to AI agent";
      };
    }
  ];
}
