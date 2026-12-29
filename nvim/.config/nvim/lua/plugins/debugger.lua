local dap = require("dap")
local ui = require("dapui")
ui.setup()

dap.adapters.delve = {
	type = "server",
	port = "${port}",
	executable = { command = "dlv", args = { "dap", "--listen=127.0.0.1:${port}" } },
}
dap.adapters.codelldb = {
	type = "server",
	port = "${port}",
	executable = { command = "codelldb", args = { "--port", "${port}" } },
}

dap.configurations.go = {
	{
		name = "Go: current package",
		type = "delve",
		request = "launch",
		mode = "debug",
		program = "${fileDirname}",
		cwd = "${fileDirname}",
	},
	{
		name = "Go: package tests",
		type = "delve",
		request = "launch",
		mode = "test",
		program = "${fileDirname}",
		cwd = "${fileDirname}",
	},
}

for _, ft in ipairs({ "c", "cpp", "rust" }) do
	dap.configurations[ft] = {
		{
			name = "LLDB: launch executable",
			type = "codelldb",
			request = "launch",
			cwd = "${workspaceFolder}",
			program = function()
				local dir = vim.fn.getcwd() .. (ft == "rust" and "/target/debug/" or "/")
				local path = vim.fn.input("Executable: ", dir, "file")
				return vim.fn.executable(path) == 1 and path or dap.ABORT
			end,
		},
	}
end

dap.listeners.after.event_initialized.dotfiles = function()
	ui.open()
end
dap.listeners.before.event_terminated.dotfiles = function()
	ui.close()
end
dap.listeners.before.event_exited.dotfiles = dap.listeners.before.event_terminated.dotfiles

local function map(key, fn, desc)
	vim.keymap.set("n", key, function()
		fn()
	end, { desc = desc })
end
map("<F5>", dap.continue, "Debug: start or continue")
map("<F9>", dap.toggle_breakpoint, "Debug: toggle breakpoint")
map("<F10>", dap.step_over, "Debug: step over")
map("<F11>", dap.step_into, "Debug: step into")
map("<S-F11>", dap.step_out, "Debug: step out")
map("<leader>du", ui.toggle, "Toggle debugger UI")
map("<leader>dt", dap.terminate, "Stop debugging")
