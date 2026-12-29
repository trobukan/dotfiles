vim.keymap.set("t", "<Esc>", "<C-\\><C-n>")
vim.keymap.set("n", "<Esc>", ":noh<CR>")

-- > | Navigation
vim.keymap.set({ "n" }, "<C-h>", "<C-w>h")
vim.keymap.set({ "n" }, "<C-j>", "<C-w>j")
vim.keymap.set({ "n" }, "<C-k>", "<C-w>k")
vim.keymap.set({ "n" }, "<C-l>", "<C-w>l")

-- > | Explorer
vim.keymap.set("n", "<leader>e", function()
	require("plugins").mini.files.open()
end, { desc = "Explorer" })

-- > | Terminal
vim.keymap.set("n", "<C-/>", function()
	require("plugins").floatty.toggle()
end)

vim.keymap.set("t", "<C-/>", function()
	require("plugins").floatty.toggle()
end)

-- > | Help
vim.keymap.set("n", "<leader>h", ":Pick help<CR>", { desc = "Help" })

local function leader(keys, action, desc)
	vim.keymap.set("n", "<leader>" .. keys, action, { desc = desc })
end

leader("fb", "<Cmd>Pick buffers<CR>", "Buffers")
leader("ff", "<Cmd>Pick files<CR>", "Files")
leader("fg", "<Cmd>Pick grep_live<CR>", "Live grep")
leader("fw", function()
	require("mini.pick").builtin.grep({ pattern = vim.fn.expand("<cword>"), method = "plain" })
end, "Search word under cursor")
leader("fr", "<Cmd>Pick oldfiles<CR>", "Recent files")
leader("fd", "<Cmd>Pick diagnostic<CR>", "Diagnostics")
leader("fs", "<Cmd>Pick lsp scope='document_symbol'<CR>", "Document symbols")
leader("fk", "<Cmd>Pick keymaps<CR>", "Keymaps")
leader("bd", function()
	require("mini.bufremove").delete()
end, "Delete buffer, keep layout")

local lazygit
leader("gg", function()
	lazygit = lazygit
		or require("floatty").setup({
			cmd = { "lazygit" },
			cwd = function()
				return vim.fs.root(0, ".git") or vim.fn.getcwd()
			end,
			on_open = function(config, buf)
				vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf })
				vim.keymap.set({ "t", "n" }, "<C-/>", config.toggle, { buffer = buf })
				vim.api.nvim_create_autocmd("TermClose", {
					buffer = buf,
					callback = function()
						if vim.v.event.status == 0 then
							vim.schedule(function()
								if vim.api.nvim_buf_is_valid(buf) then
									vim.api.nvim_buf_delete(buf, { force = true })
								end
								vim.cmd.checktime()
							end)
						end
					end,
				})
			end,
		})
	lazygit.toggle()
end, "LazyGit")
leader("gd", "<Cmd>lua MiniDiff.toggle_overlay()<CR>", "Toggle diff")
leader("gb", "<Cmd>vertical Git blame -- %<CR>", "Blame file")
leader("gl", "<Cmd>Pick git_commits<CR>", "Commit history")
vim.keymap.set("n", "<leader>gs", "ghgh", { remap = true, desc = "Stage hunk" })
vim.keymap.set("n", "<leader>gr", "gHgh", { remap = true, desc = "Reset hunk" })

leader("cf", function()
	require("conform").format({ lsp_format = "fallback", timeout_ms = 2000 })
end, "Format file")
leader("cw", "<Cmd>lua MiniTrailspace.trim()<CR>", "Trim trailing whitespace")
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(event)
		local function map(keys, fn, desc)
			vim.keymap.set("n", keys, fn, { buffer = event.buf, desc = desc })
		end
		map("gd", vim.lsp.buf.definition, "Definition")
		map("gD", vim.lsp.buf.declaration, "Declaration")
		map("gi", vim.lsp.buf.implementation, "Implementation")
		map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
		map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
		map("<leader>ci", function()
			local filter = { bufnr = event.buf }
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
		end, "Toggle inlay hints")
	end,
})

for key, action in pairs({ r = "run", f = "file", t = "test", b = "build", l = "last" }) do
	leader("r" .. key, function()
		require("config.runner").run(action)
	end, "Run: " .. action)
end

local function session_name()
	local cwd = vim.fn.getcwd()
	return vim.fs.basename(cwd) .. "-" .. vim.fn.sha256(cwd):sub(1, 10) .. ".vim"
end
leader("ss", function()
	require("mini.sessions").write(session_name())
end, "Save directory session")
leader("sr", function()
	require("mini.sessions").read(session_name())
end, "Restore directory session")
leader("sl", "<Cmd>lua MiniSessions.select()<CR>", "List sessions")
