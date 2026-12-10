if not Plugin_status["neovim/nvim-lspconfig"] then
	return {}
end
return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"b0o/SchemaStore.nvim",
		{
			"ray-x/lsp_signature.nvim",
			event = "InsertEnter",
			opts = {
				bind = true,
				handler_opts = {
					border = "rounded",
					-- inlay_hints = { enabled = true },
				},
			},
		},
	},
	config = function()
		require("mason").setup()
		require("mason-lspconfig").setup({
			ensure_installed = {
				"jsonls",
				"clangd",
			},
		})

		local capabilities = vim.lsp.protocol.make_client_capabilities()
		local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
		if ok_cmp then
			capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
		end
		capabilities.textDocument.completion.completionItem.snippetSupport = true

		-- vue vue-language-server
		vim.lsp.config("vue_ls", {
			capabilities = capabilities,
			filetypes = {
				"vue",
			},
		})

		vim.lsp.enable("vue_ls")

		vim.lsp.config("eslint", {
			capabilities = capabilities,
			filetypes = {
				"javascript",
				"typescript",
				"typescriptreact",
				"typescript.tsx",
				"javascriptreact",
			},
		})

		vim.lsp.enable("eslint")

		local config_ts_ls_default = {
			capabilities = capabilities,
			-- root_dir = require("lspconfig.util").root_pattern("package.json", "tsconfig.json", ".git"),
			root_markers = { { "package.json", "tsconfig.json" }, ".git" },
			autostart = false, -- Previene inicio automático

			settings = {
				["ts_ls"] = {},
			},
			filetypes = {
				"javascript",
				"typescript",
				"typescriptreact",
				"typescript.tsx",
				"javascriptreact",
			},
			init_options = {
				preferences = {
					importModuleSpecifierPreference = "relative",
				},
			},
		}

		local root = vim.fn.getcwd()
		local config_path = root .. "/nvim.config.lua"

		local config_ts_ls = config_ts_ls_default
		-- check if config_path exists
		if vim.fn.filereadable(config_path) == 1 then
			local contents = vim.secure.read(config_path)
			if type(contents) == "string" then
				local chunk = loadstring(contents, "@" .. config_path)
				local ok, project_config = pcall(chunk or function() end)
				if ok and type(project_config) == "table" and type(project_config.lsp_ts_ls) == "table" then
					config_ts_ls = project_config.lsp_ts_ls
				else
					vim.notify("nvim.config.lua debe devolver una tabla con lsp_ts_ls", vim.log.levels.WARN)
				end
			end
		end

		-- print(vim.inspect(config_ts_ls))

		vim.lsp.config("ts_ls", config_ts_ls)

		vim.lsp.enable("ts_ls")

		vim.lsp.config("lua_ls", {
			capabilities = capabilities,
			-- Server-specific settings. See `:help lsp-quickstart`
			-- root .git, lazy-lock.json, lua_ls.json etc.
			-- root_dir = ,
			settings = {
				Lua = {
					diagnostics = {
						globals = { "vim" },
					},
					hint = {
						enable = true,
					},
				},
			},
		})

		vim.lsp.enable("lua_ls")

		vim.lsp.config("jsonls", {
			capabilities = capabilities,
			filetypes = { "json", "jsonc" },
			before_init = function(_, new_config)
				new_config.settings = new_config.settings or {}
				new_config.settings.json = new_config.settings.json or {}
				new_config.settings.json.schemas = new_config.settings.json.schemas or {}
				vim.list_extend(new_config.settings.json.schemas, require("schemastore").json.schemas())
			end,
			settings = {
				json = {
					format = {
						enable = true,
					},
					validate = {
						enable = true,
					},
				},
			},
		})

		vim.lsp.enable("jsonls")

		-- lemminx
		-- require("lspconfig").lemminx.setup({})
		vim.lsp.config("lemminx", {
			capabilities = capabilities,
			filetypes = { "xml" },
		})
		vim.lsp.enable("lemminx")

		vim.lsp.config("gopls", {
			capabilities = capabilities,
			cmd = { "gopls", "serve" },
			settings = {
				gopls = {
					-- Lint rules come from the project's .golangci.yml through
					-- golangci_lint_ls. gopls keeps only its default analyzers
					-- (compile errors, vet, a small staticcheck subset), so it
					-- never reports a rule the project did not choose.
					staticcheck = false,
					analyses = {
						-- gopls-only (v0.24+), no golangci-lint equivalent.
						ptrtoerror = false,
					},
					hints = {
						assignVariableTypes = false,
						compositeLiteralFields = true,
						compositeLiteralTypes = true,
						constantValues = true,
						functionTypeParameters = true,
						parameterNames = true,
						rangeVariableTypes = false,
					},
				},
			},
		})
		vim.lsp.enable("gopls")

		vim.lsp.config("golangci_lint_ls", {
			capabilities = capabilities,
			filetypes = { "go", "gomod" },
		})
		vim.lsp.enable("golangci_lint_ls")

		vim.lsp.config("typos-lsp", {
			capabilities = capabilities,
			cmd = { "typos-lsp" },
			filetypes = {
				-- "javascript",
				-- "typescript",
				-- "typescriptreact",
				-- "typescript.tsx",
				-- "javascriptreact",
				-- "java",
				-- "go",
				"markdown",
			},
			init_options = {
				-- How typos are rendered in the editor, can be one of an Error, Warning, Info or Hint.
				diagnosticSeverity = "Hint",
			},
			-- root_dir = function(fname)
			-- 	local util = vim.lsp.util
			-- 	return util.find_git_ancestor(fname)
			-- 		or util.find_node_modules_ancestor(fname)
			-- 		or util.find_package_json_ancestor(fname)
			-- 		or vim.fn.getcwd()
			-- end,
			-- O más simple: usar siempre el directorio de trabajo actual
			-- root_dir = vim.fn.getcwd,
			-- Asegurar que sea singleton
			single_file_support = true,
		})

		-- Disabled by default to keep Markdown reading free of spelling diagnostics.
		-- Enable manually when needed: :lua vim.lsp.enable("typos-lsp")

		-- C / C++ con clangd
		vim.lsp.config("clangd", {
			capabilities = capabilities,
			filetypes = { "c", "cpp", "objc", "objcpp" },
			rootPatterns = { ".clangd", ".clang-tidy", "compile_commands.json", ".git" },
			single_file_support = true,
		})
		vim.lsp.enable("clangd")

		-- local capabilities = require("cmp_nvim_lsp").default_capabilities(vim.lsp.protocol.make_client_capabilities())
		-- require("go").setup({
		-- 	-- other setups ....
		-- 	lsp_cfg = {
		-- 		capabilities = capabilities,
		-- 		-- other setups
		-- 	},
		-- })

		-- require("lspconfig").ltex.setup({
		-- 	settings = {
		-- 		ltex = {
		-- 			-- enabled = { "go", "javascript", "typescript", "markdown" },
		-- 			checkFrequency = "save",
		-- 			language = "en-US",
		-- 			additionalRules = {
		-- 				motherTongue = "es",
		-- 			},
		-- 			disabledRules = {
		-- 				-- ["en-US"] = { "MORFOLOGIK_RULE_EN_US", "ARROWS" },
		-- 			},
		--
		-- 			-- diagnosticSeverity = "information",
		-- 			diagnosticSeverity = "hint",
		-- 			sentenceCacheSize = 2000,
		-- 		},
		-- 	},
		-- 	-- filetypes = { "go", "typescript", "javascript", "markdown" },
		-- })

		-- Autocomando para desactivar inlay hints en modo insert y activarlas en modo normal
		-- vim.api.nvim_create_autocmd("ModeChanged", {
		-- 	pattern = { "n:i", "v:i", "n:v" },
		-- 	callback = function()
		-- 		vim.lsp.inlay_hint.enable(false, { 0 }) -- Desactiva inlay hints
		-- 	end,
		-- })
		--
		-- vim.api.nvim_create_autocmd("ModeChanged", {
		-- 	pattern = { "i:n", "i:v", "v:n" }, -- Actúa cuando cambias de modo insert a normal/visual
		-- 	callback = function()
		-- 		vim.lsp.inlay_hint.enable(true, { 0 })
		-- 	end,
		-- })

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspConfig", {}),
			callback = function(ev)
				-- Enable completion triggered by <c-x><c-o>
				vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

				-- Buffer local mappings.
				-- See `:help vim.lsp.*` for documentation on any of the below functions
				local opts = { buffer = ev.buf }

				-- vim.keymap.set(
				-- 	"n",
				-- 	"gd",
				-- 	vim.lsp.buf.definition,
				-- 	vim.tbl_extend("force", opts, { desc = "Go to Definition " })
				-- )

				-- vim.keymap.set(
				-- 	"n",
				-- 	"gi",
				-- 	vim.lsp.buf.implementation,
				-- 	vim.tbl_extend("force", opts, { desc = "Go to Implementation " })
				-- )

				-- vim.keymap.set(
				-- 	"n",
				-- 	"gr",
				-- 	vim.lsp.buf.references,
				-- 	vim.tbl_extend("force", opts, { desc = "Go to References " })
				-- )

				-- vim.keymap.set(
				-- 	"n",
				-- 	"gD",
				-- 	vim.lsp.buf.type_definition,
				-- 	vim.tbl_extend("force", opts, { desc = "Go to Type Definition " })
				-- )

				-- vim.keymap.set(
				-- 	"n",
				-- 	"gs",
				-- 	vim.lsp.buf.document_symbol,
				-- 	vim.tbl_extend("force", opts, { desc = "Document Symbols " })
				-- )

				vim.keymap.set("n", "gar", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename " }))

				vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover " }))

				vim.keymap.set(
					"n",
					"<C-k>",
					vim.lsp.buf.signature_help,
					vim.tbl_extend("force", opts, { desc = "Signature Help " })
				)

				vim.keymap.set(
					{ "n", "v" },
					"gaa",
					vim.lsp.buf.code_action,
					vim.tbl_extend("force", opts, { desc = "Code Action " })
				)

				vim.keymap.set({ "n", "v" }, "gaa", vim.lsp.buf.code_action, opts)
				-- vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
				-- vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
				-- vim.keymap.set('n', '<space>wl', function()
				--   print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
				-- end, opts)

				vim.keymap.set("n", "gaf", function()
					vim.lsp.buf.format({ async = true })
				end, vim.tbl_extend("force", opts, { desc = "Format " }))

				-- lsp_signature
				require("lsp_signature").on_attach({
					-- ... setup options here ...
					-- bind = true,
					handler_opts = {
						border = "rounded",
					},
				}, ev.buf)

				-- vim.keymap.set({ "n", "i" }, "<C-k>", function()
				-- 	require("lsp_signature").toggle_float_win()
				-- end, { silent = true, noremap = true, desc = "Toggle Signature " })
				--
				-- vim.keymap.set("n", "<leader>i", function()
				-- 	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ 0 }), { 0 })
				-- end, { silent = true, noremap = true, desc = "Toggle Inlay Hints " })
			end,
		})
		-- require("mason-null-ls").setup()
	end,
}
