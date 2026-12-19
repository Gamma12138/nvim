return function()
  return {
    {
      "saghen/blink.cmp",
      event = "VeryLazy",
      dependencies = { "saghen/blink.lib", "rafamadriz/friendly-snippets" },
      branch = "main", -- v2 development branch
      build = function()
        require("blink.cmp").build():wait()
      end,
      opts = function()
        return require("devil.plugins.configs.cmp")
      end,
      opts_extend = { "sources.default" },
    },

    {
      "saghen/blink.pairs",
      dependencies = "saghen/blink.lib",
      lazy = false,
      build = function()
        require("blink.pairs").build():wait()
      end,
      opts = {
        mappings = {
          -- Keep the existing insert-mode shortcut for the beginning of the line.
          wrap = { ["<C-b>"] = false },
        },
        highlights = {
          -- Delegate rainbow delimiter coloring to rainbow-delimiters.nvim while keeping matchparen.
          groups = {},
        },
      },
    },

    {
      "HiPhish/rainbow-delimiters.nvim",
      event = { "BufReadPost", "BufNewFile" },
    },

    {
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = {
          "lazy.nvim",
          { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          { path = "snacks.nvim", words = { "Snacks" } },
        },
      },
    },

    { "b0o/SchemaStore.nvim", ft = { "json", "yaml" } },
    { "vuki656/package-info.nvim", event = "BufRead package.json" },

    {
      "mrcjkb/rustaceanvim",
      ft = "rust",
      lazy = false,
      version = "^9",
    },
    {
      "saecki/crates.nvim",
      event = "BufRead Cargo.toml",
      config = function()
        require("crates").setup({})
      end,
    },

    {
      "stevearc/conform.nvim",
      event = { "BufWritePre" },
      cmd = { "ConformInfo" },
      keys = {
        {
          "<leader>f",
          function()
            require("devil.plugins.configs.fmt").format()
          end,
          mode = "",
          desc = "Format buffer",
        },
        {
          "<leader>bf",
          function()
            require("devil.plugins.configs.fmt").format()
          end,
          desc = "Format buffer",
        },
      },
      opts = require("devil.plugins.configs.fmt").opts,
      init = function()
        local function formatexpr()
          return require("devil.plugins.configs.fmt").formatexpr()
        end

        vim.o.formatexpr = formatexpr
        vim.api.nvim_create_autocmd("LspAttach", {
          group = vim.api.nvim_create_augroup("devil_conform", { clear = true }),
          callback = function(ev)
            vim.bo[ev.buf].formatexpr = formatexpr
          end,
        })
      end,
    },

    {
      "mfussenegger/nvim-lint",
      event = "BufWritePost",
      config = function()
        require("devil.plugins.configs.lint")
      end,
    },

    {
      "mfussenegger/nvim-dap",
      dependencies = { "jay-babu/mason-nvim-dap.nvim" },
      cmd = { "DapInstall", "DapUninstall", "DapContinue", "DapToggleRepl" },
      keys = {
        { "<leader>dc", "<cmd>DapContinue<CR>", desc = "Continue debug" },
        { "<leader>db", "<cmd>DapToggleBreakpoint<CR>", desc = "Toggle breakpoint" },
        { "<leader>dB", "<cmd>DapClearBreakpoints<CR>", desc = "Clear all breakpoints" },
        { "<leader>dj", "<cmd>DapStepOver<CR>", desc = "Step over" },
        { "<leader>dk", "<cmd>DapStepOut<CR>", desc = "Step out" },
        { "<leader>dl", "<cmd>DapStepInto<CR>", desc = "Step into" },
        {
          "<leader>dh",
          function()
            require("dap.ui.widgets").hover()
          end,
          desc = "Evaluate expression under cursor",
        },
        { "<leader>de", "<cmd>DapTerminate<CR>", desc = "End debugger" },
      },
      config = function()
        require("devil.plugins.configs.dap")
      end,
    },
  }
end
