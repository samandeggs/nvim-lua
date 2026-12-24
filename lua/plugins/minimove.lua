---@type LazySpec
local spec

spec = {
  {
    "echasnovski/mini.move",
    keys = {
      { "<S-C-Up>", mode = "n", desc = "Move line up" },
      { "<S-C-Right>", mode = "n", desc = "Move line right" },
      { "<S-C-Down>", mode = "n", desc = "Move line down" },
      { "<S-C-Left>", mode = "n", desc = "Move line left" },
      { "<S-C-Up>", mode = "v", desc = "Move selection up" },
      { "<S-C-Right>", mode = "v", desc = "Move selection right" },
      { "<S-C-Down>", mode = "v", desc = "Move selection down" },
      { "<S-C-Left>", mode = "v", desc = "Move selection left" },
    },
    opts = {
      mappings = {
        up = "<S-C-Up>",
        right = "<S-C-Right>",
        down = "<S-C-Down>",
        left = "<S-C-Left>",
        line_up = "<S-C-Up>",
        line_right = "<S-C-Right>",
        line_down = "<S-C-Down>",
        line_left = "<S-C-Left>",
      },
    },
  },
}

return spec
