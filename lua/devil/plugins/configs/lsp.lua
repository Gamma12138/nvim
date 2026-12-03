local utils = require("devil.core.utils")

---Return whether the current machine is Linux on ARM64/AArch64.
---@return boolean
local function is_linux_arm64()
  local uname = vim.uv.os_uname()
  local sysname = (uname.sysname or ""):lower()
  local machine = (uname.machine or ""):lower()
  return sysname == "linux" and (machine:match("^arm64") ~= nil or machine:match("^aarch64") ~= nil)
end

---Find an executable in PATH while skipping Mason-managed directories.
---@param name string
---@return string|nil
local function find_system_bin(name)
  local path_sep = (vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1) and ";" or ":"
  local mason_root = vim.fs.normalize(vim.fn.stdpath("data") .. "/mason")

  for _, dir in ipairs(vim.split(vim.env.PATH or "", path_sep, { trimempty = true })) do
    local normalized_dir = vim.fs.normalize(dir)
    if not vim.startswith(normalized_dir, mason_root) then
      local candidate = vim.fs.joinpath(normalized_dir, name)
      if vim.fn.executable(candidate) == 1 then
        return candidate
      end
    end
  end

  return nil
end

-- Mason's clangd is not installable on some ARM platforms, at least Linux aarch64.
local system_clangd = nil
if is_linux_arm64() then
  system_clangd = find_system_bin("clangd")
  if not system_clangd then
    vim.notify_once(
      "Linux ARM64 platform detected but no non-Mason clangd was found in PATH; skipping clangd setup.",
      vim.log.levels.WARN
    )
  end
end

local capabilities = utils.capabilities
local has_blink, blink = pcall(require, "blink.cmp")
if has_blink then
  capabilities = blink.get_lsp_capabilities(capabilities)
end

require("mason-lspconfig").setup({
  automatic_enable = false,
  ensure_installed = {},
})

local function vue_plugin_location()
  local executable = vim.uv.fs_realpath(vim.fn.exepath("vue-language-server"))
  if not executable then
    return
  end

  local server_dir = vim.env.VUE_LANGUAGE_SERVER_PATH
  if not server_dir then
    server_dir = vim.fs.dirname(vim.fs.dirname(executable))
    -- npm wrappers can live in prefix/bin while the package lives in prefix/lib.
    local global_package = vim.fs.joinpath(server_dir, "lib/node_modules/@vue/language-server")
    server_dir = vim.uv.fs_realpath(global_package) or server_dir
  end
  local location = vim.fs.root(server_dir, "node_modules/@vue/typescript-plugin/index.js")
  if not location then
    vim.notify_once(
      "Vue LSP: cannot find @vue/typescript-plugin. Set VUE_LANGUAGE_SERVER_PATH to the @vue/language-server package directory.",
      vim.log.levels.WARN
    )
  end
  return location
end

local vue_plugin = vue_plugin_location()
local eslint_root_dir = vim.lsp.config.eslint.root_dir

local servers = {
  bashls = {},
  cssls = {},
  cssmodules_ls = {},
  docker_language_server = {},
  emmet_language_server = {},
  html = {},
  jdtls = { enabled = vim.fn.executable("jdtls") == 1 },
  kotlin_lsp = {},

  hls = {
    settings = {
      haskell = {
        formattingProvider = "ormolu",
        cabalFormattingProvider = "cabalfmt",
        plugin = {
          stan = { globalOn = false },
        },
      },
    },
  },

  lemminx = {},
  marksman = {},
  neocmake = {},
  nixd = {},
  ruff = {},
  tailwindcss = {},
  tombi = {},

  clangd = {
    cmd = system_clangd and { system_clangd } or nil,
    enabled = not is_linux_arm64() or system_clangd ~= nil,
    settings = {
      clangd = {
        InlayHints = {
          Designators = true,
          Enabled = true,
          ParameterNames = true,
          DeducedTypes = true,
        },
        fallbackFlags = { "-std=c++20" },
      },
    },
  },

  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        workspace = {
          maxPreload = 100000,
          preloadFileSize = 10000,
          checkThirdParty = false,
        },
        hint = {
          enable = true,
          arrayIndex = "Auto",
          await = true,
          paramName = "All",
          paramType = true,
          semicolon = "SameLine",
          setType = false,
        },
        telemetry = { enable = false },
      },
    },
  },

  gopls = {
    settings = {
      gopls = {
        experimentalPostfixCompletions = true,
        analyses = {
          shadow = true,
          nilness = true,
          unusedparams = true,
          unusedwrite = true,
          useany = true,
        },
        gofumpt = true,
        hints = {
          rangeVariableTypes = true,
          parameterNames = true,
          constantValues = true,
          assignVariableTypes = true,
          compositeLiteralFields = true,
          compositeLiteralTypes = true,
          functionTypeParameters = true,
        },
        usePlaceholders = true,
        completeUnimported = true,
        staticcheck = true,
        directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
        semanticTokens = false,
        noSemanticTokens = true,
      },
    },
  },

  zls = {
    settings = {
      zls = {
        enable_snippets = true,
        enable_argument_placeholders = true,
        enable_ast_check_diagnostics = true,
        enable_build_on_save = true,
        enable_inlay_hints = true,
        inlay_hints_show_variable_type_hints = true,
        inlay_hints_show_parameter_name = true,
        inlay_hints_show_builtin = true,
        warn_style = false,
        highlight_global_var_declarations = false,
        semantic_tokens = "none",
      },
    },
  },

  tsc = {
    settings = {
      ["js/ts"] = {
        inlayHints = {
          parameterNames = { enabled = "all" },
          variableTypes = { suppressWhenTypeMatchesName = true },
        },
      },
    },
  },

  -- Vue 3 forwards embedded TypeScript requests to a JS tsserver with the Vue plugin.
  ts_ls = {
    enabled = vue_plugin ~= nil,
    filetypes = { "vue" },
    init_options = {
      plugins = {
        {
          name = "@vue/typescript-plugin",
          location = vue_plugin,
          languages = { "vue" },
        },
      },
    },
  },

  eslint = {
    root_dir = function(bufnr, on_dir)
      eslint_root_dir(bufnr, function(root)
        local cmd = "vscode-eslint-language-server"
        if vim.fn.executable(vim.fs.joinpath(root, "node_modules/.bin", cmd)) == 1 or vim.fn.executable(cmd) == 1 then
          on_dir(root)
        end
      end)
    end,
  },

  jsonls = {
    settings = {
      json = {
        schemas = require("schemastore").json.schemas({ ignore = {} }),
        validate = { enable = true },
        format = { enable = true },
      },
    },
  },

  -- NOTE: rust_analyzer is managed by rustaceanvim, not lspconfig.
  -- Do not enable it here to avoid duplicate LSP clients.
  rust_analyzer = {
    enabled = false,
    settings = {
      rust_analyzer = {
        checkOnSave = {
          command = "clippy",
        },
        inlayHints = {
          chainingHints = { enable = true },
          typeHints = { enable = true },
          parameterHints = { enable = true },
        },
      },
    },
  },

  svelte = {
    settings = {
      typescript = {
        inlayHints = {
          parameterNames = { enabled = "all" },
          parameterTypes = { enabled = true },
          variableTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          enumMemberValues = { enabled = true },
        },
      },
    },
  },

  vue_ls = {
    enabled = vue_plugin ~= nil,
    settings = {
      vue = {
        inlayHints = {
          inlineHandlerLeading = true,
          missingProps = true,
          optionsWrapper = true,
          vBindShorthand = true,
        },
      },
    },
  },

  ty = {
    settings = {
      ty = {
        diagnosticsMode = "openFilesOnly",
        inlayHints = { variableTypes = true, callArgumentNames = true },
        completions = { autoImport = true },
      },
    },
  },

  yamlls = {
    settings = {
      yaml = {
        schemaStore = { enable = false, url = "" },
        schemas = require("schemastore").yaml.schemas(),
      },
    },
  },
}

for name, opts in pairs(servers) do
  local enabled = opts.enabled
  opts.enabled = nil

  local should_enable = true

  if enabled == false then
    should_enable = false
  else
    -- Skip servers whose executable is not available
    local cmd = opts.cmd
    if not cmd then
      local default_cfg = vim.lsp.config[name]
      if default_cfg then
        cmd = default_cfg.cmd
      end
    end
    if cmd and type(cmd) == "table" and vim.fn.executable(cmd[1]) ~= 1 then
      should_enable = false
    end
  end

  if should_enable then
    -- Merge capabilities (unless specifically overridden like in clangd)
    if not opts.capabilities then
      opts.capabilities = capabilities
    end

    -- Wrap on_attach to ensure core utils.on_attach is always called
    local original_on_attach = opts.on_attach
    opts.on_attach = function(client, bufnr)
      -- Call the common setup (keymaps, inlay hints helper, etc.)
      utils.on_attach(client, bufnr)

      -- Call server-specific on_attach if it exists
      if original_on_attach then
        original_on_attach(client, bufnr)
      end
    end

    -- Explicitly configure and enable
    vim.lsp.config(name, opts)
    vim.lsp.enable(name)
  end
end
