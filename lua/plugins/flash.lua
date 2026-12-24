---@type LazySpec
local spec

spec = {
  { import = "astrocommunity.motion.flash-nvim" },
  {
    "folke/flash.nvim",
    opts = {
      labels = "arstneiogmdhpl", --- these are the keys that are shown, these are my homerow
      label = {
        uppercase = false,
        rainbow = {
          enabled = true,
          shade = 4,
        },
      },
      search = {
        multi_window = false,
        max_length = 5,
      },
      modes = {
        search = {
          enabled = false,
          highlight = {
            backdrop = true,
          },
          search = {
            multi_window = false,
          },
        },
        char = {
          --- FIX: https://github.com/folke/flash.nvim/issues/310
          enabled = false,

          -- jump_labels = true,
          -- search = {
          --   multi_window = false,
          -- },
        },
        treesitter = {
          label = {
            after = false,
          },
          search = {
            multi_window = false,
          },
        },
        treesitter_search = {
          label = {
            after = false,
          },
          search = {
            multi_window = false,
          },
        },
      },
    },
  },
}

return spec
