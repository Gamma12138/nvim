local M = {}

---@param bufnr integer
---@param range? conform.Range
---@return boolean
local function lsp_can_format(bufnr, range)
  local method = range and "textDocument/rangeFormatting" or "textDocument/formatting"
  return #vim.lsp.get_clients({ bufnr = bufnr, method = method }) > 0
end

---@param bufnr integer
---@return boolean
local function has_formatter(bufnr)
  return #require("conform").list_formatters(bufnr) > 0
end

---Format a buffer with Conform. The configured formatter takes precedence, LSP is the
---fallback, and trailing-whitespace cleanup runs only when neither is available.
---@param opts? conform.FormatOpts
function M.format(opts)
  opts = vim.tbl_extend("keep", opts or {}, { async = true, lsp_format = "fallback" })
  local bufnr = opts.bufnr or 0
  if bufnr == 0 then
    bufnr = vim.api.nvim_get_current_buf()
  end
  if not opts.formatters and not has_formatter(bufnr) and not lsp_can_format(bufnr, opts.range) then
    opts.formatters = { "trim_whitespace" }
  end
  return require("conform").format(opts)
end

---Format options for Conform's BufWritePre hook.
---@param bufnr integer
---@return conform.FormatOpts
function M.save_opts(bufnr)
  if not has_formatter(bufnr) and not lsp_can_format(bufnr) then
    return { formatters = { "trim_whitespace" } }
  end
  return { lsp_format = "fallback" }
end

---`formatexpr` implementation shared by gq and LSP-attached buffers.
function M.formatexpr()
  if vim.tbl_contains({ "i", "R", "ic", "ix" }, vim.fn.mode()) then
    return 1
  end

  local start_lnum = vim.v.lnum
  local end_lnum = start_lnum + vim.v.count - 1
  if start_lnum <= 0 or end_lnum <= 0 then
    return 0
  end

  local range
  if vim.v.count ~= vim.fn.line("$") then
    range = {
      start = { start_lnum, 0 },
      ["end"] = { end_lnum, #vim.fn.getline(end_lnum) },
    }
  end

  M.format({ async = false, range = range })
  return 0
end

M.opts = {
  -- Map of filetype to formatters. LSP formatting is used when no formatter is available.
  formatters_by_ft = {
    c = { "clang_format" },
    clojure = { "zprint" },
    cmake = { "cmake_format" },
    cpp = { "clang_format" },
    cs = { "csharpier" },
    dart = { "dart_format" },
    elixir = { "mix" },
    fish = { "fish_indent" },
    go = { "gofumpt", "goimports-reviser", "golines" },
    java = { "google-java-format" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    json = { "jq" },
    kotlin = { "ktlint" },
    lua = { "stylua" },
    nix = { "nixpkgs_fmt" },
    perl = { "perlimports", "perltidy" },
    php = { "php_cs_fixer" },
    python = function(bufnr)
      if require("conform").get_formatter_info("ruff_format", bufnr).available then
        return { "ruff_format" }
      else
        return { "isort", "black" }
      end
    end,
    scala = { "scalafmt" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    zig = { "zigfmt" },
  },
  -- Use pre-save formatting to keep one predictable formatting trigger.
  format_on_save = function(bufnr)
    return M.save_opts(bufnr)
  end,
  -- Set the log level. Use `:ConformInfo` to see the location of the log file.
  log_level = vim.log.levels.ERROR,
  -- Conform will notify you when a formatter errors
  notify_on_error = true,
  -- Define custom formatters here
  formatters = {},
}

vim.api.nvim_create_user_command("Format", function(args)
  local range = nil
  if args.count ~= -1 then
    local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
    range = {
      start = { args.line1, 0 },
      ["end"] = { args.line2, #end_line },
    }
  end
  M.format({ range = range })
end, { range = true })

return M
