require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		go = {
			"goimports",
			"gofumpt",
		},
		json = { "biome" },
		javascript = { "biome" },
		typescript = { "biome" },
		c = { "clang-format" },
		asm = { "asmfmt" },
	},
	formatters = {
		asmfmt = {
			-- asmfmt only understands Go assembly.
			condition = function(_, ctx)
				return ctx.filename:match("%.s$") ~= nil and vim.fs.root(ctx.filename, "go.mod") ~= nil
			end,
		},
	},
	format_on_save = {
		timeout_ms = 1000,
		lsp_format = "fallback",
	},
})
