-- Kitty includes ANSI styling, shell markers and soft wraps in its history.
local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
for i, line in ipairs(lines) do
	lines[i] = line:gsub("\27%].-\27\\", ""):gsub("\27%].-\7", ""):gsub("\27%[[0-?]*[ -/]*[@-~]", ""):gsub("\r", "")
end
vim.bo.readonly = false
vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
vim.cmd("setlocal readonly nowrap nomodified nomodifiable")
vim.opt.clipboard = "unnamedplus"
vim.keymap.set("n", "q", "<Cmd>quit<CR>", { buffer = true })
