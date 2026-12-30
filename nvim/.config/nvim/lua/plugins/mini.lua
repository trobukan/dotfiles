require("mini.statusline").setup({})
require("mini.starter").setup({})
require("mini.completion").setup({})
require("mini.notify").setup({})
require("mini.icons").setup({
	style = "ascii",
})
require("mini.pairs").setup({})
require("mini.pick").setup({})
require("mini.extra").setup()
require("mini.ai").setup()
require("mini.surround").setup()
require("mini.move").setup()
require("mini.bufremove").setup()
require("mini.bracketed").setup()
require("mini.trailspace").setup()
require("mini.sessions").setup({ file = "" })
require("mini.git").setup()
require("mini.diff").setup({ view = { style = "sign" } })

local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		hex_color = hipatterns.gen_highlighter.hex_color(),
	},
})

local miniclue = require("mini.clue")
miniclue.setup({
	window = {
		delay = 400,
	},
	triggers = {
		-- Leader triggers
		{ mode = { "n", "x" }, keys = "<Leader>" },

		-- `[` and `]` keys
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },

		-- Built-in completion
		{ mode = "i", keys = "<C-x>" },

		-- `g` key
		{ mode = { "n", "x" }, keys = "g" },

		-- Marks
		{ mode = { "n", "x" }, keys = "'" },
		{ mode = { "n", "x" }, keys = "`" },

		-- Registers
		{ mode = { "n", "x" }, keys = '"' },
		{ mode = { "i", "c" }, keys = "<C-r>" },

		-- Window commands
		{ mode = "n", keys = "<C-w>" },

		-- `z` key
		{ mode = { "n", "x" }, keys = "z" },
	},

	clues = {
		{ mode = "n", keys = "<Leader>f", desc = "+Find" },
		{ mode = "n", keys = "<Leader>b", desc = "+Buffers" },
		{ mode = "n", keys = "<Leader>g", desc = "+Git" },
		{ mode = "n", keys = "<Leader>c", desc = "+Code" },
		{ mode = "n", keys = "<Leader>r", desc = "+Run" },
		{ mode = "n", keys = "<Leader>s", desc = "+Sessions" },
		{ mode = "n", keys = "<Leader>d", desc = "+Debug" },
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),
	},
})

local M = {}

M.files = require("mini.files")
M.files.setup({})

return M
