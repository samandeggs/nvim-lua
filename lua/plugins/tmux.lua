---@type LazySpec
local spec

-- TODO: provide OPENAI_API_KEY environment variable and set up appropriate opts
spec = {
  {
    "aserowy/tmux.nvim",
    config = function()
      require("tmux").setup {
        navigation = {
          enable_default_keybindings = false,
          cycle_navigation = false,
        },
        resize = {
          enable_default_keybindings = false,
        },
        swap = {
          enable_default_keybindings = false,
          cycle_navigation = false,
        },
        copy_sync = {
          -- BUG: https://github.com/aserowy/tmux.nvim/issues/110
          -- BUG: https://github.com/aserowy/tmux.nvim/issues/119
          enable = false,

          -- sync_clipboard = false,
          -- sync_registers = true,
          -- sync_registers_keymap_put = false,
          -- sync_registers_keymap_reg = false,
          -- sync_deletes = true,
          -- sync_unnamed = true,
        },
      }

      -- FIX: migrate to astronvim v4
      local modes = { "n", "i", "v", "x" }

      for _, mode in ipairs(modes) do
        -- reorder splits --TODO: evaluate winshift or try this:
        -- set_keymap(mode, "<S-A-Up>", "<CMD>wincmd K<CR>")
        -- set_keymap(mode, "<S-A-Right>", "<CMD>wincmd L<CR>")
        -- set_keymap(mode, "<S-A-Down>", "<CMD>wincmd J<CR>")
        -- set_keymap(mode, "<S-A-Left>", "<CMD>wincmd H<CR>")

        -- manage splits
        vim.keymap.set("n", "<Leader>_", ":split<CR>", { silent = true, desc = "Horizonal split" })
        vim.keymap.set("n", "<Leader>|", ":vsplit<CR>", { silent = true, desc = "Vertical split" })

        -- FIX: https://github.com/aserowy/tmux.nvim/issues/142#issue-4364901469
        -- navigate splits
        vim.keymap.set(mode, "<A-Up>", "<CMD>lua require('tmux').move_top()<CR>", { desc = "Move to the split north" })
        vim.keymap.set(
          mode,
          "<A-Right>",
          "<CMD>lua require('tmux').move_right()<CR>",
          { desc = "Move to the split east" }
        )
        vim.keymap.set(
          mode,
          "<A-Down>",
          "<CMD>lua require('tmux').move_bottom()<CR>",
          { desc = "Move to the split south" }
        )
        vim.keymap.set(
          mode,
          "<A-Left>",
          "<CMD>lua require('tmux').move_left()<CR>",
          { desc = "Move to the split west" }
        )

        -- resize splits
        -- NOTE: defined in configuration for `smart-splits.nvim`
      end
    end,
  },
}

return spec
