local M = {}
local last
local makefiles = { "GNUmakefile", "makefile", "Makefile" }

function M.resolve(action, file, ft)
	local dir = vim.fs.dirname(file)
	local root = vim.fs.root(file, { { "go.mod", "Cargo.toml", "pyproject.toml", ".git", unpack(makefiles) } }) or dir
	if action ~= "file" then
		for _, name in ipairs(makefiles) do
			local path = root .. "/" .. name
			if vim.fn.filereadable(path) == 1 then
				for _, line in ipairs(vim.fn.readfile(path)) do
					if line:match("^" .. action .. "%s*:") then
						return { "make", action }, root
					end
				end
				if action == "build" then
					return { "make" }, root
				end
				break
			end
		end
	end

	if ft == "go" then
		if action == "file" then
			return { "go", "run", file }, dir
		elseif action == "run" then
			return { "go", "run", "." }, dir
		end
		return { "go", action, "./..." }, root
	elseif ft == "rust" and action ~= "file" and vim.uv.fs_stat(root .. "/Cargo.toml") then
		return { "cargo", action }, root
	elseif ft == "python" or ft == "lua" then
		if action == "file" or action == "run" then
			local main = root .. (ft == "lua" and "/main.lua" or "/main.py")
			return { ft, action == "run" and vim.fn.filereadable(main) == 1 and main or file }, root
		elseif ft == "python" and action == "test" then
			return { "python", "-m", "unittest", "discover" }, root
		end
	elseif action ~= "test" and (ft == "c" or ft == "cpp" or ft == "rust" or file:match("%.[sS]$")) then
		local compiler = ({ cpp = "c++", rust = "rustc" })[ft] or "cc"
		local output = vim.fn.tempname()
		local cmd = { compiler, "-g", file, "-o", output }
		if action == "build" then
			vim.notify("Building " .. output)
			return cmd, dir
		end
		-- Keep paths out of shell source, including spaces and quotes.
		return { "sh", "-c", '"$1" -g "$2" -o "$3" && exec "$3"', "runner", compiler, file, output }, dir
	end
end

local terminal = require("floatty").setup({
	window = { title = " Run " },
	on_open = function(config, buf)
		local id = config.id
		vim.keymap.set({ "n", "t" }, "<C-/>", function()
			config.toggle({ id = id })
		end, { buffer = buf })
	end,
})

local function running(term)
	if not term or not vim.api.nvim_buf_is_valid(term.buf) then
		return
	end
	local job = vim.b[term.buf].terminal_job_id
	if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
		return job
	end
end

local function show(task)
	terminal.id, terminal.cmd, terminal.cwd = task.action, task.cmd, task.cwd
	terminal.window.title = " " .. task.action .. " "
	terminal.toggle()
end

function M.stop()
	local active = {}
	for action, term in pairs(terminal.terms) do
		local job = running(term)
		if job then
			table.insert(active, { action = action, job = job })
		end
	end
	if #active == 0 then
		return vim.notify("No running tasks")
	end
	local function stop(task)
		if task and running(terminal.terms[task.action]) == task.job then
			vim.fn.jobstop(task.job)
		end
	end
	if #active == 1 then
		return stop(active[1])
	end
	vim.ui.select(active, {
		prompt = "Stop task:",
		format_item = function(task)
			return task.action
		end,
	}, stop)
end

function M.output()
	local term = last and terminal.terms[last.action]
	if not term or not vim.api.nvim_buf_is_valid(term.buf) then
		return vim.notify("No task output available")
	end
	show(last)
end

function M.run(action)
	local task = last
	if action == "last" and not task then
		return vim.notify("No previous command")
	end
	local id = action == "last" and task.action or action
	local term = terminal.terms[id]
	if running(term) then
		terminal.window.title = " " .. id .. " "
		terminal.toggle({ id = id })
		return
	end
	if vim.bo.modified and vim.bo.buftype == "" then
		vim.cmd.update()
	end
	if action ~= "last" then
		local file = vim.api.nvim_buf_get_name(0)
		if file == "" or vim.bo.buftype ~= "" then
			return vim.notify("Open a source file first", vim.log.levels.WARN)
		end
		local cmd, cwd = M.resolve(action, file, vim.bo.filetype)
		if not cmd then
			return vim.notify("No " .. action .. " command. Define a Makefile target.", vim.log.levels.WARN)
		end
		task = { action = action, cmd = cmd, cwd = cwd }
	end
	if term and vim.api.nvim_buf_is_valid(term.buf) then
		vim.api.nvim_buf_delete(term.buf, { force = true })
	end
	last = task
	show(task)
end

return M
