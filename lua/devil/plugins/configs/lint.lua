local lint = require("lint")

lint.linters_by_ft = {
  css = { "stylelint" },
  lua = { "selene" },
}

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  group = vim.api.nvim_create_augroup("devil_lint", { clear = true }),
  desc = "Lint code on write post",
  callback = function(args)
    if vim.bo[args.buf].filetype ~= "java" then
      lint.try_lint()
      return
    end

    local root = vim.fs.root(args.buf, ".git")
    local rules = vim.fs.find({ "checkstyle.xml", "config/checkstyle/checkstyle.xml" }, {
      path = vim.fs.dirname(vim.api.nvim_buf_get_name(args.buf)),
      upward = true,
      stop = root and vim.fs.dirname(root),
      type = "file",
      follow = true,
    })[1]
    if rules then
      lint.try_lint("checkstyle", {
        wrap_linter = function(linter)
          linter.args = { "-f", "sarif", "-c", rules }
          local parse = linter.parser
          linter.parser = function(output, bufnr, cwd)
            -- Checkstyle emits file:/path, while nvim-lint expects file:///path.
            local sarif = output:gsub('("uri"%s*:%s*"file:)/([^/])', "%1///%2")
            return parse(sarif, bufnr, cwd)
          end
          return linter
        end,
      })
    else
      vim.diagnostic.reset(lint.get_namespace("checkstyle"), args.buf)
    end
  end,
})
