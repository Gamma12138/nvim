require("mason-nvim-dap").setup({ handlers = {} })

vim.api.nvim_set_hl(0, "DapBreakpoint", { ctermbg = 0, fg = "#993939", bg = "#31353f" })
vim.api.nvim_set_hl(0, "DapLogPoint", { ctermbg = 0, fg = "#61afef", bg = "#31353f" })
vim.api.nvim_set_hl(0, "DapStopped", { ctermbg = 0, fg = "#98c379", bg = "#31353f" })

local function define_sign(name, text, highlight)
  vim.fn.sign_define(name, { text = text, texthl = highlight, linehl = highlight, numhl = highlight })
end

define_sign("DapBreakpoint", "󰝥", "DapBreakpoint")
define_sign("DapBreakpointCondition", "󰟃", "DapBreakpoint")
define_sign("DapBreakpointRejected", "", "DapBreakpoint")
define_sign("DapLogPoint", "", "DapLogPoint")
define_sign("DapStopped", "", "DapStopped")
