local configs = require("dropbar.configs")
local default_sources = configs.opts.bar.sources
local path = require("dropbar.sources").path

local function java_package(buf)
  local parser = vim.treesitter.get_parser(buf, "java")
  local trees = parser and parser:parse()
  if not trees or not trees[1] then
    return
  end

  local declaration =
    vim.treesitter.query.parse("java", "(package_declaration [(identifier) (scoped_identifier)] @name)")
  for _, name in declaration:iter_captures(trees[1]:root(), buf, 0, -1, { max_start_depth = 1 }) do
    if not name:parent():has_error() then
      local parts = {}
      local identifiers = vim.treesitter.query.parse("java", "(identifier) @part")
      for _, part in identifiers:iter_captures(name, buf) do
        parts[#parts + 1] = vim.treesitter.get_node_text(part, buf)
      end
      return table.concat(parts, ".")
    end
  end
end

local java_path = {
  get_symbols = function(buf, win, cursor)
    local symbols = path.get_symbols(buf, win, cursor)
    local file = symbols[#symbols]
    local package_name = java_package(buf)
    if not file or not package_name then
      return symbols
    end

    local package_symbol = require("dropbar.bar").dropbar_symbol_t:new({
      name = package_name,
      icon = configs.opts.icons.kinds.symbols.Package,
      icon_hl = "DropBarIconKindPackage",
      on_click = function()
        require("neo-tree.command").execute({
          source = "filesystem",
          action = "focus",
          reveal_file = file.data.path,
        })
      end,
    })
    return { package_symbol, file }
  end,
}

return {
  bar = {
    sources = function(buf, win)
      local sources = default_sources(buf, win)
      if vim.bo[buf].filetype == "java" and vim.bo[buf].buftype == "" then
        sources[1] = java_path
      end
      return sources
    end,
  },
}
