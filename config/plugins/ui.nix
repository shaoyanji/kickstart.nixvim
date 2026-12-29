{
  plugins = {
    which-key = {
      enable = true;
      settings = {
        delay = 0;
        spec = [
          {
            __unkeyed-1 = "<leader>s";
            group = "[S]earch";
          }
          {
            __unkeyed-1 = "<leader>a";
            group = "[A]I";
          }
          {
            __unkeyed-1 = "<leader>b";
            group = "[B]uffer";
          }
          {
            __unkeyed-1 = "<leader>h";
            group = "[H]unk";
            mode = ["n" "v"];
          }
          {
            __unkeyed-1 = "<leader>t";
            group = "[T]oggle";
          }
          {
            __unkeyed-1 = "<leader>x";
            group = "[X] Trouble";
          }
        ];
      };
    };

    mini = {
      enable = true;
      modules.statusline.use_icons.__raw = "vim.g.have_nerd_font";
    };

    mini-pairs.enable = true;
    # Moved off the default `sa`/`sd`/`sr`... prefix so flash can own `s`.
    mini-surround = {
      enable = true;
      settings.mappings = {
        add = "gsa";
        delete = "gsd";
        find = "gsf";
        find_left = "gsF";
        highlight = "gsh";
        replace = "gsr";
        update_n_lines = "gsn";
      };
    };

    gitsigns.enable = true;
  };

  keymaps = [
    {
      mode = "n";
      key = "]c";
      action.__raw = "function() require('gitsigns').nav_hunk 'next' end";
      options.desc = "Next git hunk";
    }
    {
      mode = "n";
      key = "[c";
      action.__raw = "function() require('gitsigns').nav_hunk 'prev' end";
      options.desc = "Previous git hunk";
    }
    {
      mode = ["n" "v"];
      key = "<leader>hs";
      action.__raw = "function() if vim.fn.mode():match '[vV\\22]' then require('gitsigns').stage_hunk({ vim.fn.line '.', vim.fn.line 'v' }) else require('gitsigns').stage_hunk() end end";
      options.desc = "Stage/unstage hunk";
    }
    {
      mode = ["n" "v"];
      key = "<leader>hr";
      action.__raw = "function() if vim.fn.mode():match '[vV\\22]' then require('gitsigns').reset_hunk({ vim.fn.line '.', vim.fn.line 'v' }) else require('gitsigns').reset_hunk() end end";
      options.desc = "Reset hunk";
    }
    {
      mode = "n";
      key = "<leader>hS";
      action.__raw = "function() require('gitsigns').stage_buffer() end";
      options.desc = "Stage buffer";
    }
    {
      mode = "n";
      key = "<leader>hR";
      action.__raw = "function() require('gitsigns').reset_buffer() end";
      options.desc = "Reset buffer";
    }
    {
      mode = "n";
      key = "<leader>hp";
      action.__raw = "function() require('gitsigns').preview_hunk() end";
      options.desc = "Preview hunk";
    }
    {
      mode = "n";
      key = "<leader>hb";
      action.__raw = "function() require('gitsigns').blame_line { full = true } end";
      options.desc = "Blame line";
    }
    {
      mode = "n";
      key = "<leader>hd";
      action.__raw = "function() require('gitsigns').diffthis() end";
      options.desc = "Diff against index";
    }
    {
      mode = "n";
      key = "<leader>hD";
      action.__raw = "function() require('gitsigns').diffthis '~' end";
      options.desc = "Diff against last commit";
    }
    {
      mode = "n";
      key = "<leader>tb";
      action.__raw = "function() require('gitsigns').toggle_current_line_blame() end";
      options.desc = "Toggle line blame";
    }
  ];
}
