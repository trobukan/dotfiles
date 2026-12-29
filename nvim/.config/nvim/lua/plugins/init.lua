local path_package = vim.fn.stdpath("data") .. "/site/"
local mini_path = path_package .. "pack/deps/start/mini.nvim"

if not vim.uv.fs_stat(mini_path) then
	vim.cmd('echo "Installing `mini.nvim`" | redraw')
	local clone_cmd = {
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/nvim-mini/mini.nvim",
		mini_path,
	}
	local output = vim.fn.system(clone_cmd)
	if vim.v.shell_error ~= 0 then
		error("Failed to install mini.nvim: " .. output)
	end
	vim.cmd("packadd mini.nvim | helptags ALL")
	vim.cmd('echo "Installed `mini.nvim`" | redraw')
end

local MiniDeps = require("mini.deps")
MiniDeps.setup({ path = { package = path_package } })

local add = MiniDeps.add

add({ source = "neovim/nvim-lspconfig" })
add({ source = "stevearc/conform.nvim" })
add({ source = "mason-org/mason.nvim" })
add({ source = "ingur/floatty.nvim" })
add({ source = "mfussenegger/nvim-dap" })
add({ source = "nvim-neotest/nvim-nio" })
add({ source = "rcarriga/nvim-dap-ui" })
add({ source = "romus204/tree-sitter-manager.nvim" })

add({ source = "romus204/go-tagger.nvim" })

add({ source = "lanteignel93/spacecowboy.nvim" })

require("spacecowboy").setup({
	transparent = true,
})
vim.cmd.colorscheme("spacecowboy")

require("go-tagger").setup({
	skip_private = true,
	casing = "snake_case",
	tags = {},
})

require("mason").setup({})
vim.api.nvim_create_user_command("InstallTools", function()
	local tools = {
		["asm-lsp"] = "asm-lsp",
		asmfmt = "asmfmt",
		biome = "biome",
		["clang-format"] = "clang-format",
		clangd = "clangd",
		codelldb = "codelldb",
		dlv = "delve",
		gofumpt = "gofumpt",
		goimports = "goimports",
		gopls = "gopls",
		["vscode-html-language-server"] = "html-lsp",
		["lua-language-server"] = "lua-language-server",
		stylua = "stylua",
	}
	local missing = {}
	for executable, package_name in pairs(tools) do
		if vim.fn.executable(executable) == 0 then
			table.insert(missing, package_name)
		end
	end
	if vim.fn.executable("v") == 0 and vim.fn.executable("vls") == 0 then
		table.insert(missing, "vls")
	end
	if #missing > 0 then
		vim.cmd("MasonInstall " .. table.concat(missing, " "))
	else
		vim.notify("All tools are installed")
	end
end, {})
require("tree-sitter-manager").setup({
	ensure_installed = {
		"html",
		"go",
		"gomod",
		"gotmpl",
		"css",
	},
})

require("plugins.lsp")
require("plugins.conform")
require("plugins.debugger")

return {
	floatty = require("floatty").setup({
		window = {
			border = "single",
		},
	}),
	mini = require("plugins.mini"),
}
