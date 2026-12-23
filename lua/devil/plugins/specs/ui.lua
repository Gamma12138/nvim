return function()
  return {
    {
      "lewis6991/gitsigns.nvim",
      event = { "BufReadPre", "BufNewFile" },
      opts = function()
        return require("devil.plugins.configs.others").gitsigns
      end,
    },

    {
      "dlyongemallo/diffview.nvim",
      cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
      keys = {
        { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview open" },
        { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview file history" },
        { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview repo history" },
        { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Diffview close" },
      },
      opts = {},
    },

    {
      "NeogitOrg/neogit",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "dlyongemallo/diffview.nvim",
        "nvim-telescope/telescope.nvim",
      },
      cmd = "Neogit",
      keys = {
        { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
      },
      opts = {},
    },

    {
      "nvim-neo-tree/neo-tree.nvim",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-mini/mini.icons",
        "MunifTanjim/nui.nvim",
      },
      cmd = "Neotree",
      keys = {
        { "<A-m>", "<cmd> Neotree toggle <CR>", desc = "Toggle neotree" },
        { "<leader>fe", "<cmd>Neotree focus filesystem<CR>", desc = "Open file browser" },
      },
      opts = function()
        return require("devil.plugins.configs.neo-tree")
      end,
      init = function()
        -- neo-tree clears netrw's FileExplorer group during setup; netrw is disabled here,
        -- so create the group first to keep v:errmsg free of E216.
        vim.api.nvim_create_augroup("FileExplorer", { clear = false })
        if vim.fn.argc(-1) == 1 then
          local stat = vim.uv.fs_stat(vim.fn.argv(0))
          if stat and stat.type == "directory" then
            require("neo-tree")
            return
          end
        end
        vim.api.nvim_create_autocmd("BufEnter", {
          group = vim.api.nvim_create_augroup("devil_neotree_dir", { clear = true }),
          callback = function(ev)
            if ev.file ~= "" and vim.fn.isdirectory(ev.file) == 1 then
              vim.api.nvim_del_augroup_by_name("devil_neotree_dir")
              require("neo-tree")
            end
          end,
        })
      end,
    },

    {
      "rebelot/heirline.nvim",
      event = "UIEnter",
      opts = function()
        return require("devil.plugins.configs.heirline")
      end,
    },

    {
      "willothy/nvim-cokeline",
      event = "VeryLazy",
      keys = {
        { "<S-h>", "<Plug>(cokeline-focus-prev)", desc = "Cycle focus previous buffer" },
        { "<S-l>", "<Plug>(cokeline-focus-next)", desc = "Cycle focus next buffer" },
        {
          "<leader>bd",
          function()
            Snacks.bufdelete()
          end,
          desc = "Delete buffer",
        },
        {
          "<leader>ba",
          function()
            Snacks.bufdelete.all()
          end,
          desc = "Delete all buffers",
        },
        {
          "<leader>bo",
          function()
            Snacks.bufdelete.other()
          end,
          desc = "Delete other buffers",
        },
        { "<leader>bc", "<Plug>(cokeline-pick-close)", desc = "Pick buffer to close" },
        { "<leader>bh", "<Plug>(cokeline-switch-prev)", desc = "Move buffer left" },
        { "<leader>bl", "<Plug>(cokeline-switch-next)", desc = "Move buffer right" },
        { "<A-1>", "<Plug>(cokeline-focus-1)", desc = "Go to 1 buffer" },
        { "<A-2>", "<Plug>(cokeline-focus-2)", desc = "Go to 2 buffer" },
        { "<A-3>", "<Plug>(cokeline-focus-3)", desc = "Go to 3 buffer" },
        { "<A-4>", "<Plug>(cokeline-focus-4)", desc = "Go to 4 buffer" },
        { "<A-5>", "<Plug>(cokeline-focus-5)", desc = "Go to 5 buffer" },
        { "<A-6>", "<Plug>(cokeline-focus-6)", desc = "Go to 6 buffer" },
        { "<A-7>", "<Plug>(cokeline-focus-7)", desc = "Go to 7 buffer" },
        { "<A-8>", "<Plug>(cokeline-focus-8)", desc = "Go to 8 buffer" },
        { "<A-9>", "<Plug>(cokeline-focus-9)", desc = "Go to 9 buffer" },
      },
      opts = function()
        return require("devil.plugins.configs.cokeline")
      end,
    },

    {
      "Bekaboo/dropbar.nvim",
      event = "LspAttach",
      opts = function()
        return require("devil.plugins.configs.dropbar")
      end,
    },

    {
      "j-hui/fidget.nvim",
      event = "LspAttach",
      opts = {
        notification = {
          override_vim_notify = false,
        },
      },
    },

    {
      "folke/ts-comments.nvim",
      opts = {},
      event = "VeryLazy",
    },

    {
      "folke/todo-comments.nvim",
      event = { "BufReadPost", "BufNewFile" },
      cmd = { "TodoQuickFix", "TodoLocList", "TodoTelescope", "TodoTrouble" },
      keys = {
        { "<leader>xt", "<cmd>TodoTrouble toggle<cr>", desc = "Todo (Trouble)" },
      },
      dependencies = { "nvim-lua/plenary.nvim" },
      opts = {},
    },

    {
      "folke/which-key.nvim",
      event = "VeryLazy",
      cmd = "WhichKey",
    },
  }
end
