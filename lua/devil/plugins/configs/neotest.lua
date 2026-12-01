return {
  adapters = {
    require("neotest-python")({
      dap = { justMyCode = false },
    }),
    require("neotest-go"),
    require("rustaceanvim.neotest"),
    require("neotest-jest"),
  },
}
