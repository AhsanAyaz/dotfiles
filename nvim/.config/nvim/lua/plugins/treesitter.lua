return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.setup({})

			local ensure_installed = {
				"bash",
				"c",
				"css",
				"html",
				"javascript",
				"json",
				"lua",
				"markdown",
				"markdown_inline",
				"python",
				"query",
				"regex",
				"ruby",
				"scss",
				"typescript",
				"vim",
				"vimdoc",
			}

			-- Install only missing parsers asynchronously
			local installed = ts.get_installed()
			local installed_set = {}
			for _, lang in ipairs(installed) do
				installed_set[lang] = true
			end
			local to_install = {}
			for _, lang in ipairs(ensure_installed) do
				if not installed_set[lang] then
					table.insert(to_install, lang)
				end
			end
			if #to_install > 0 then
				ts.install(to_install)
			end

			-- Enable native Neovim 0.12 tree-sitter highlighting for buffers with an available parser
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("UserTreesitterHighlight", { clear = true }),
				callback = function(args)
					pcall(vim.treesitter.start, args.buf)
				end,
			})
		end,
	},
}
