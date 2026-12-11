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
      version = "0.7.*",
      lazy = false,
      build = function()
        require("blink.pairs").build():wait()
      end,
      opts = {
        mappings = {
          -- Keep the existing insert-mode shortcut for the beginning of the line.
          wrap = { ["<C-b>"] = false },
        },
      },
    },

    {
      "milanglacier/minuet-ai.nvim",
      event = "InsertEnter",
      opts = {
        provider = "openai_fim_compatible",
        request_timeout = 3,
        blink = {
          enable_auto_complete = false,
        },
        cmp = {
          enable_auto_complete = false,
        },
        virtualtext = {
          auto_trigger_ft = {},
          keymap = {
            accept = "<A-y>",
            accept_line = "<A-l>",
            accept_n_lines = "<A-z>",
            prev = "<A-[>",
            next = "<A-]>",
            dismiss = "<A-e>",
          },
          show_on_completion_menu = false,
        },
        provider_options = {
          openai_fim_compatible = {
            api_key = "DEEPSEEK_API_KEY",
            name = "Deepseek",
            end_point = "https://api.deepseek.com/beta/completions",
            model = "deepseek-v4-flash",
            optional = {
              max_tokens = 256,
              top_p = 0.9,
            },
          },
        },
      },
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
      lazy = true,
      dependencies = {
        { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
        { "theHamsta/nvim-dap-virtual-text", opts = {} },
      },
      keys = {
        {
          "<leader>dc",
          function()
            require("dap").continue()
          end,
          desc = "Continue debug",
        },
        {
          "<leader>db",
          function()
            require("dap").toggle_breakpoint()
          end,
          desc = "Toggle breakpoint",
        },
        {
          "<leader>dB",
          function()
            require("dap").clear_breakpoints()
          end,
          desc = "Clear all breakpoints",
        },
        {
          "<leader>dj",
          function()
            require("dap").step_over()
          end,
          desc = "Step over",
        },
        {
          "<leader>dk",
          function()
            require("dap").step_out()
          end,
          desc = "Step out",
        },
        {
          "<leader>dl",
          function()
            require("dap").step_into()
          end,
          desc = "Step into",
        },
        {
          "<leader>dh",
          function()
            require("dapui").eval()
          end,
          desc = "Popups dapUI eval",
        },
        {
          "<leader>de",
          function()
            local dap = require("dap")
            local dapui = require("dapui")

            local function close_ui()
              dap.close()
              dap.repl.close()
              dapui.close()
            end

            if dap.session() then
              dap.terminate({ on_done = close_ui })
            else
              close_ui()
            end
          end,
          desc = "End debugger",
        },
      },
      config = function()
        require("devil.plugins.configs.dap")
      end,
    },
  }
end
