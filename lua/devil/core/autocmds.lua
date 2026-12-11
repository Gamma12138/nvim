local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

local commonAugroup = augroup("commonAugroup", { clear = true })
local prog = augroup("prog", { clear = true })

autocmd("TermOpen", {
  group = commonAugroup,
  command = "startinsert",
  desc = "when in term mode automatical enter insert mode",
})

autocmd("BufEnter", {
  group = commonAugroup,
  callback = function()
    vim.opt_local.formatoptions:remove("o")
    vim.opt_local.formatoptions:append("r")
  end,
  desc = "newlines with `o` do not continue comments",
})

autocmd("FileType", {
  group = commonAugroup,
  pattern = { "nvim-docs-view" },
  desc = "Auto disable side line number for some filetypes",
  callback = function()
    vim.opt_local.number = false
  end,
})

autocmd("TextYankPost", {
  group = commonAugroup,
  callback = function()
    vim.hl.hl_op()
  end,
  desc = "Highlight on yank",
})

autocmd("BufReadPost", {
  group = commonAugroup,
  callback = function(ev)
    if not vim.api.nvim_win_is_valid(ev.win) or vim.api.nvim_win_get_buf(ev.win) ~= ev.buf then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      vim.api.nvim_win_set_cursor(ev.win, mark)
    end
  end,
  desc = "Go to last loc when opening a buffer",
})

autocmd("FileType", {
  group = prog,
  pattern = { "cs", "kotlin", "php" },
  desc = "Use 4 spaces indent for some filetypes",
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
    vim.bo.expandtab = true
  end,
})
