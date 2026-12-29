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
	id = 1,
	window = { title = " Run " },
	on_open = function(config, buf)
		vim.keymap.set({ "n", "t" }, "<C-/>", config.toggle, { buffer = buf })
	end,
})

function M.run(action)
	local term = terminal.terms[1]
	if term and vim.api.nvim_buf_is_valid(term.buf) then
		local job = vim.b[term.buf].terminal_job_id
		if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
			terminal.toggle()
			return
		end
		vim.api.nvim_buf_delete(term.buf, { force = true })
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
		last = { cmd = cmd, cwd = cwd }
	end
	if not last then
		return vim.notify("No previous command")
	end
	terminal.cmd, terminal.cwd = last.cmd, last.cwd
	terminal.toggle()
end

return M
