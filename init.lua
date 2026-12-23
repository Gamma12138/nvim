assert(vim.fn.has("nvim-0.13") == 1, "nvim-lite requires Neovim 0.13 or newer")
vim.loader.enable()

---@param path string
---@param repository string
---@param branch string
local function bootstrap(path, repository, branch)
  if not vim.uv.fs_stat(path) then
    vim.notify(("Bootstrapping %s is being installed, please wait..."):format(repository), vim.log.levels.INFO)
    local output = vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      ("https://github.com/%s"):format(repository),
      ("--branch=%s"):format(branch),
      path,
    })
    if vim.v.shell_error ~= 0 or not vim.uv.fs_stat(path) then
      error(("Failed to bootstrap %s: %s"):format(repository, output), 0)
    end
  end
  vim.opt.rtp:prepend(path)
end

local lazy_path = ("%s/lazy/lazy.nvim"):format(vim.fn.stdpath("data"))
bootstrap(lazy_path, "folke/lazy.nvim", "stable")

require("devil.core")

require("devil.plugins")

require("devil.core.keymaps")

require("devil.core.commands")
require("devil.core.colorscheme")
