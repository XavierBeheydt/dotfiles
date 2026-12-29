-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Open gh-dash in a floating window
vim.keymap.set("n", "<leader>go", function()
  Snacks.terminal({ "gh", "dash" }, { cwd = LazyVim.root.git() })
end, { desc = "GitHub Dashboard (gh-dash)" })
