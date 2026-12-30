vim.lsp.config["lua_ls"] = {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			runtime = {
				version = "LuaJIT",
			},
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME,
				},
			},
		},
	},
}

vim.lsp.config["asm_lsp"] = {
	cmd = { "asm-lsp" },
	filetypes = { "asm", "nasm", "vmasm" },
	root_markers = { ".asm-lsp.toml", ".git" },
}

if vim.fn.executable("v") == 0 then
	vim.lsp.config("vls", { cmd = { "vls" } })
end

vim.lsp.enable({ "lua_ls", "gopls", "biome", "clangd", "html", "vls", "asm_lsp" })
