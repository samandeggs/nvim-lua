---@type LazySpec
local spec

spec = {
  { import = "astrocommunity.scrolling.nvim-scrollbar" },
  {
    "petertriho/nvim-scrollbar",
    opts = function(_, opts)
      local core = require "astrocore"
      local theme = require "tokyonight.colors.night"

      local colors = theme

      opts = core.extend_tbl(opts, {
        show_in_active_only = true,
        handle = {
          highlight = "CursorColumn",
          color = colors.blue,
          blend = 80,
        },
        marks = {
          Cursor = {
            text = "-",
          },
        },
      })

      return opts
    end,
  },
}

return spec
