return {
	-- Mason manages LSP servers, formatters, linters, and CLI tools
	{
		"mason-org/mason.nvim",
		lazy = false,
		dependencies = {
			"WhoIsSethDaniel/mason-tool-installer.nvim",
		},
		config = function()
			require("mason").setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})

			require("mason-tool-installer").setup({
				ensure_installed = {
					"prettier",
					"stylua",
					"shellcheck",
					"shfmt",
					"black",
					"isort",
					"pylint",
					"eslint_d",
					"tree-sitter-cli",
				},
				auto_update = false,
				run_on_start = true,
			})
		end,
	},

	-- nvim-lspconfig provides server definitions for Neovim's native vim.lsp.config API
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local cmp_nvim_lsp = require("cmp_nvim_lsp")
			local capabilities = cmp_nvim_lsp.default_capabilities()

			-- Global defaults for all LSP servers
			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			-- Lua Language Server configuration for Neovim config development
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						diagnostics = { globals = { "vim" } },
						workspace = {
							checkThirdParty = false,
							library = vim.api.nvim_get_runtime_file("", true),
						},
						telemetry = { enable = false },
					},
				},
			})

			-- Point pylsp's Jedi engine at the project's .venv/venv or active $VIRTUAL_ENV
			vim.lsp.config("pylsp", {
				before_init = function(_, config)
					local venv = vim.env.VIRTUAL_ENV
					if (not venv or venv == "") and config.root_dir then
						for _, dir in ipairs({ ".venv", "venv" }) do
							local candidate = config.root_dir .. "/" .. dir
							if vim.uv.fs_stat(candidate .. "/bin/python") then
								venv = candidate
								break
							end
						end
					end
					if venv and venv ~= "" then
						config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
							pylsp = {
								plugins = {
									jedi = { environment = venv .. "/bin/python" },
								},
							},
						})
					end
				end,
			})

			-- Shared LSP keymaps via native LspAttach autocmd
			local lsp_attach_group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true })
			vim.api.nvim_create_autocmd("LspAttach", {
				group = lsp_attach_group,
				callback = function(event)
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local bufnr = event.buf
					local opts = { buffer = bufnr, noremap = true, silent = true }
					local keymap = vim.keymap.set

					keymap("n", "<leader>gd", "<cmd>Telescope lsp_definitions<CR>", opts)
					keymap("n", "K", vim.lsp.buf.hover, opts)
					keymap("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)
					keymap("n", "<leader>D", vim.lsp.buf.type_definition, opts)
					keymap("n", "<leader>ds", "<cmd>Telescope lsp_document_symbols<CR>", opts)
					keymap("n", "<leader>ws", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", opts)
					keymap("n", "gr", "<cmd>Telescope lsp_references<CR>", opts)
					keymap("n", "<leader>ca", vim.lsp.buf.code_action, opts)
					keymap("n", "<leader>rn", vim.lsp.buf.rename, opts)

					-- Diagnostics
					keymap("n", "<leader>d", vim.diagnostic.open_float, opts)
					keymap("n", "[d", function()
						vim.diagnostic.jump({ count = -1, float = true })
					end, opts)
					keymap("n", "]d", function()
						vim.diagnostic.jump({ count = 1, float = true })
					end, opts)

					-- Inlay hints toggle if supported by the server
					if client and client:supports_method("textDocument/inlayHint") then
						keymap("n", "<leader>ih", function()
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
						end, opts)
					end

					vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
				end,
			})
		end,
	},

	-- mason-lspconfig v2 installs servers and auto-enables them via native vim.lsp.enable()
	{
		"mason-org/mason-lspconfig.nvim",
		lazy = false,
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		opts = {
			ensure_installed = {
				"ts_ls",
				"tailwindcss",
				"lua_ls",
				"cssls",
				"html",
				"jsonls",
				"eslint",
				"bashls",
				"dockerls",
				"yamlls",
				"pylsp",
				"angularls",
			},
			automatic_enable = true,
		},
	},
}
