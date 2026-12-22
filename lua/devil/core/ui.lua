require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      default = "msg",
      typed_cmd = "cmd",
      progress = "msg",
    },
    dialog = { height = 0.5 },
    msg = { height = 0.5 },
    pager = { height = 0.999 },
  },
})
