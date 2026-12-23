return function()
  return {
    { "nvim-lua/plenary.nvim" },
    { "folke/lazy.nvim", lazy = false },
    { "folke/tokyonight.nvim", lazy = false, priority = 1000 },

    -- Replaced nvim-web-devicons with mini.icons (lighter and compatible)
    {
      "nvim-mini/mini.icons",
      lazy = true,
      opts = {},
      init = function()
        package.preload["nvim-web-devicons"] = function()
          require("mini.icons").mock_nvim_web_devicons()
          return package.loaded["nvim-web-devicons"]
        end
      end,
    },

    {
      "kylechui/nvim-surround",
      event = "VeryLazy",
    },

    {
      "folke/flash.nvim",
      opts = {},
      keys = {
        {
          "s",
          mode = { "n", "x", "o" },
          function()
            require("flash").jump()
          end,
          desc = "Flash",
        },
        {
          "S",
          mode = { "n", "x", "o" },
          function()
            require("flash").treesitter()
          end,
          desc = "Flash Treesitter",
        },
        {
          "r",
          mode = "o",
          function()
            require("flash").remote()
          end,
          desc = "Remote Flash",
        },
        {
          "R",
          mode = { "o", "x" },
          function()
            require("flash").treesitter_search()
          end,
          desc = "Treesitter Search",
        },
        {
          "<c-s>",
          mode = { "c" },
          function()
            require("flash").toggle()
          end,
          desc = "Toggle Flash Search",
        },
      },
    },

    {
      "nvim-treesitter/nvim-treesitter",
      lazy = false,
      build = ":TSUpdate",
      config = function()
        local ensure_installed = {
          "bash",
          "c",
          "c_sharp",
          "commonlisp",
          "cpp",
          "css",
          "dockerfile",
          "doxygen",
          "editorconfig",
          "git_config",
          "gitattributes",
          "gitcommit",
          "gitignore",
          "git_rebase",
          "go",
          "gomod",
          "gosum",
          "gotmpl",
          "gowork",
          "html",
          "java",
          "javascript",
          "jsdoc",
          "json",
          "just",
          "kdl",
          "luadoc",
          "lua",
          "make",
          "markdown",
          "markdown_inline",
          "python",
          "robots_txt",
          "rust",
          "sql",
          "ssh_config",
          "toml",
          "tsx",
          "typescript",
          "vimdoc",
          "xml",
          "yaml",
          "zig",
          "hcl",
          "ini",
        }

        -- 使用插件默认 install_dir（stdpath("data")/site）；
        -- headless 下跳过安装，避免检查/CI 触发下载。
        if #vim.api.nvim_list_uis() > 0 then
          require("nvim-treesitter").install(ensure_installed)
        end

        vim.api.nvim_create_autocmd("FileType", {
          group = vim.api.nvim_create_augroup("devil_treesitter", { clear = true }),
          callback = function(args)
            pcall(vim.treesitter.start, args.buf)
          end,
        })
      end,
    },

    {
      "nvim-treesitter/nvim-treesitter-context",
      event = { "BufReadPost", "BufNewFile" },
    },

    {
      "mason-org/mason.nvim",
      cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonUninstallAll", "MasonLog" },
      init = function()
        local sep = (vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1) and ";" or ":"
        local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")
        if vim.uv.fs_stat(mason_bin) and not (vim.env.PATH or ""):find(mason_bin, 1, true) then
          vim.env.PATH = mason_bin .. sep .. (vim.env.PATH or "")
        end
      end,
      opts = function()
        return require("devil.plugins.configs.mason")
      end,
    },

    {
      "neovim/nvim-lspconfig",
      event = { "BufReadPre", "BufNewFile" },
      dependencies = { "saghen/blink.cmp" },
      config = function()
        require("devil.plugins.configs.lsp")
      end,
    },

    {
      "folke/snacks.nvim",
      priority = 1000,
      lazy = false,
      opts = function()
        return require("devil.plugins.configs.snacks")
      end,
      keys = {
        {
          "<c-\\>",
          function()
            Snacks.terminal.toggle()
          end,
          desc = "Toggle Terminal",
          mode = { "n", "t" },
        },
        {
          "<leader>pt",
          function()
            local hidden = vim.tbl_filter(function(term)
              return not term:win_valid()
            end, Snacks.terminal.list())
            if #hidden == 0 then
              vim.notify("No hidden terminals")
              return
            end
            vim.ui.select(hidden, {
              prompt = "Hidden terminals",
              format_item = function(term)
                return term:buf_valid() and vim.api.nvim_buf_get_name(term.buf) or "Closed terminal"
              end,
            }, function(term)
              if not term then
                return
              end
              if term:buf_valid() then
                term:show()
              else
                vim.notify("The selected terminal has closed")
              end
            end)
          end,
          desc = "Pick hidden terminal",
        },
        {
          "<leader>cR",
          function()
            Snacks.rename.rename_file()
          end,
          desc = "Rename File",
        },
        {
          "<leader>z",
          function()
            Snacks.zen()
          end,
          desc = "Toggle Zen Mode",
        },
        {
          "<leader>Z",
          function()
            Snacks.zen.zoom()
          end,
          desc = "Toggle Zoom",
        },
        {
          "<leader>ps",
          function()
            Snacks.profiler.startup({})
          end,
          desc = "Startup Profiler",
        },
        {
          "<leader>un",
          function()
            Snacks.notifier.hide()
          end,
          desc = "Dismiss All Notifications",
        },
        {
          "<leader>uN",
          function()
            Snacks.notifier.show_history()
          end,
          desc = "Notification History",
        },
        {
          "<leader>N",
          function()
            Snacks.win({
              file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
              width = 0.6,
              height = 0.6,
              wo = {
                spell = false,
                wrap = false,
                signcolumn = "yes",
                statuscolumn = " ",
                conceallevel = 3,
              },
            })
          end,
          desc = "Neovim News",
        },
      },
    },

    {
      "stevearc/quicker.nvim",
      ft = "qf",
      opts = {
        keys = {
          {
            ">",
            function()
              require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
            end,
            desc = "Expand quickfix context",
          },
          {
            "<",
            function()
              require("quicker").collapse()
            end,
            desc = "Collapse quickfix context",
          },
        },
      },
      keys = {
        {
          "<leader>qq",
          function()
            require("quicker").toggle()
          end,
          desc = "Toggle quickfix",
        },
        {
          "<leader>ql",
          function()
            require("quicker").toggle({ loclist = true })
          end,
          desc = "Toggle loclist",
        },
      },
    },

    {
      "folke/trouble.nvim",
      cmd = "Trouble",
      dependencies = "nvim-mini/mini.icons",
      opts = {
        focus = true,
      },
      keys = {
        {
          "<leader>xx",
          "<cmd>Trouble diagnostics toggle<cr>",
          desc = "Diagnostics (Trouble)",
        },
        {
          "<leader>xX",
          "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
          desc = "Buffer Diagnostics (Trouble)",
        },
        {
          "<leader>cs",
          "<cmd>Trouble symbols toggle focus=false<cr>",
          desc = "Symbols (Trouble)",
        },
        {
          "<leader>cl",
          "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
          desc = "LSP Definitions / references / ... (Trouble)",
        },
        {
          "<leader>xL",
          "<cmd>Trouble loclist toggle<cr>",
          desc = "Location List (Trouble)",
        },
        {
          "<leader>xQ",
          "<cmd>Trouble qflist toggle<cr>",
          desc = "Quickfix List (Trouble)",
        },
        {
          "[t",
          function()
            local trouble = require("trouble")
            if trouble.is_open() then
              trouble.prev({ skip_groups = true, jump = true })
            else
              vim.notify("No Trouble window is open", vim.log.levels.INFO)
            end
          end,
          desc = "Previous Trouble Item",
        },
        {
          "]t",
          function()
            local trouble = require("trouble")
            if trouble.is_open() then
              trouble.next({ skip_groups = true, jump = true })
            else
              vim.notify("No Trouble window is open", vim.log.levels.INFO)
            end
          end,
          desc = "Next Trouble Item",
        },
      },
    },
  }
end
