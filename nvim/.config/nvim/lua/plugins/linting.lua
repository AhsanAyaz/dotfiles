return {
	"mfussenegger/nvim-lint",
	event = {
		"BufReadPre",
		"BufNewFile",
	},
	config = function()
		local lint = require("lint")

		-- Resolve site-packages from active $VIRTUAL_ENV or nearest project .venv/venv
		local function find_venv_site_packages(bufnr)
			local venv = vim.env.VIRTUAL_ENV
			if not venv or venv == "" then
				local buf_path = vim.api.nvim_buf_get_name(bufnr)
				local start_dir = buf_path ~= "" and vim.fs.dirname(buf_path) or vim.fn.getcwd()
				local found = vim.fs.find({ ".venv", "venv" }, { path = start_dir, upward = true })[1]
				venv = found
			end
			if not venv or venv == "" then
				return nil
			end
			local matches = vim.fn.glob(venv .. "/lib/python*/site-packages", false, true)
			return matches[1]
		end

		-- Teach Mason's isolated pylint about the project's virtualenv site-packages
		local pylint = lint.linters.pylint
		pylint.args = {
			function()
				local sp = find_venv_site_packages(0)
				if sp then
					return string.format("--init-hook=import site; site.addsitedir(%q)", sp)
				end
				return "--init-hook=pass"
			end,
			"-f",
			"json",
			"--from-stdin",
			function()
				return vim.api.nvim_buf_get_name(0)
			end,
		}

		lint.linters_by_ft = {
			javascript = { "eslint_d" },
			typescript = { "eslint_d" },
			javascriptreact = { "eslint_d" },
			typescriptreact = { "eslint_d" },
			svelte = { "eslint_d" },
			python = { "pylint" },
		}

		local function try_lint_available()
			local names = lint._resolve_linter_by_ft(vim.bo.filetype)
			local available = {}
			for _, name in ipairs(names) do
				local linter = lint.linters[name]
				if type(linter) == "function" then
					linter = linter()
				end
				if linter then
					local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
					if cmd and vim.fn.executable(cmd) == 1 then
						table.insert(available, name)
					end
				end
			end
			if #available > 0 then
				lint.try_lint(available)
			end
		end

		local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = lint_augroup,
			callback = try_lint_available,
		})

		vim.keymap.set("n", "<leader>l", try_lint_available, { desc = "Trigger linting for current file" })
	end,
}
