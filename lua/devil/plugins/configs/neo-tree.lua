return {
  close_if_last_window = true,
  popup_border_style = "single",
  open_files_do_not_replace_types = { "terminal", "trouble", "qf" },

  sources = {
    "filesystem",
    "buffers",
  },
  source_selector = {
    winbar = true,
    statusline = false,
    sources = {
      { source = "filesystem" },
      { source = "buffers" },
    },
  },

  default_component_configs = {
    icon = {
      folder_empty = "󰜌",
    },
    modified = {
      symbol = "[+]",
    },
    symlink_target = {
      enabled = false,
    },
  },

  window = {
    mappings = {
      ["<space>"] = { "toggle_node", nowait = false },
      ["<esc>"] = "revert_preview",
      ["w"] = "none", -- nvim-window-picker is not installed
      ["a"] = {
        "add",
        config = { show_path = "relative" },
      },
    },
  },

  filesystem = {
    filtered_items = {
      visible = true,
      hide_by_name = { "node_modules", ".vscode" },
      always_show = { ".gitignore" },
      never_show = { ".DS_Store", ".git", ".idea" },
    },
    follow_current_file = {
      enabled = true,
      leave_dirs_open = false,
    },
    group_empty_dirs = true,
    scan_mode = "deep", -- Avoid losing sibling subtrees when grouping directories (neo-tree#2099).
    hijack_netrw_behavior = "open_current",
    use_libuv_file_watcher = false,
  },

  buffers = {
    follow_current_file = {
      enabled = true,
      leave_dirs_open = false,
    },
    group_empty_dirs = true,
    show_unloaded = true,
  },

  event_handlers = {
    {
      event = "file_opened",
      handler = function(_)
        require("neo-tree.command").execute({ action = "close" })
      end,
    },
    {
      event = "neo_tree_popup_input_ready",
      handler = function(_)
        vim.cmd("startinsert")
      end,
    },
  },
}
