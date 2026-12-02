-- vim-tmux-navigator for herdr, Neovim side.
-- Inside herdr, ctrl+h/j/k/l moves between Neovim splits; at the edge of the
-- Neovim layout it asks herdr to focus the neighbouring herdr pane instead.
-- herdr passes these keys into Neovim via ~/.dotfiles/herdr/navigate.sh.
-- Outside herdr this does nothing and vim-tmux-navigator keeps handling tmux.
if vim.env.HERDR_ENV ~= "1" then
  return
end

-- Keep vim-tmux-navigator from installing its own ctrl+hjkl mappings.
vim.g.tmux_navigator_no_mappings = 1

local function navigate(wincmd, direction)
  return function()
    local before = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. wincmd)
    if vim.api.nvim_get_current_win() == before then
      -- --current targets this Neovim's own pane via $HERDR_PANE_ID.
      vim.system({ "herdr", "pane", "focus", "--current", "--direction", direction })
    end
  end
end

local maps = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(maps) do
  vim.keymap.set("n", "<C-" .. key .. ">", navigate(key, direction), {
    silent = true,
    desc = "Navigate split / herdr pane " .. direction,
  })
end
