if not Plugin_status["stevearc/conform.nvim"] then
	return {}
end

return {
	"stevearc/conform.nvim",
	dependencies = {
		"williamboman/mason.nvim",
		{
			"zapling/mason-conform.nvim",
			config = function()
				require("mason-conform").setup({
					ensure_installed = { "prettier" },
					-- Use the system golangci-lint: a Mason copy would shadow it on
					-- nvim's PATH and may be built with an older Go.
					ignore_install = { "golangci-lint" },
				})
			end,
		},
	},
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		if vim.g.disable_autoformat == nil then
			vim.g.disable_autoformat = false
		end

		local golangci_configs = { ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" }

		local function has_golangci_config(ctx)
			return vim.fs.find(golangci_configs, { path = ctx.dirname, upward = true })[1] ~= nil
		end

		require("conform").setup({
			formatters_by_ft = {
				lua = { "stylua" },

				javascript = { "prettier", stop_after_first = true },
				typescript = { "prettier", stop_after_first = true },
				javascriptreact = { "prettier", stop_after_first = true },
				typescriptreact = { "prettier", stop_after_first = true },

				json = { "prettier", stop_after_first = true },
				jsonc = { "prettier", stop_after_first = true },
				yaml = { "prettier", stop_after_first = true },
				html = { "prettier", stop_after_first = true },
				css = { "prettier", stop_after_first = true },
				markdown = { "prettier", stop_after_first = true },
				svelte = { "prettier", stop_after_first = true },
				-- Must stay a table: mason-conform iterates these entries. Each
				-- formatter's `condition` below picks golangci-lint or the
				-- goimports+gofmt fallback.
				go = { "golangci-lint", "goimports", "gofmt" },
				java = { "google-java-format" },
				sql = { "sleek" },
			},
			default_format_opts = {
				lsp_format = "fallback",
			},
			format_on_save = function(bufnr)
				if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
					return nil
				end

				return {
					timeout_ms = 10000,
					lsp_format = "fallback",
				}
			end,
			formatters = {
				-- Projects with a .golangci.yml format with its `formatters`
				-- section, same as `golangci-lint fmt` in the CLI. fmt reads the
				-- config from its working directory.
				["golangci-lint"] = {
					cwd = require("conform.util").root_file(golangci_configs),
					condition = function(_, ctx)
						return has_golangci_config(ctx)
					end,
				},
				goimports = {
					condition = function(_, ctx)
						return not has_golangci_config(ctx)
					end,
				},
				gofmt = {
					condition = function(_, ctx)
						return not has_golangci_config(ctx)
					end,
				},
				prettier = {
					options = {
						ft_parsers = {
							jsonc = "json",
						},
					},
				},
			},
		})

		pcall(vim.api.nvim_del_user_command, "FormatDisable")
		pcall(vim.api.nvim_del_user_command, "FormatEnable")

		vim.api.nvim_create_user_command("FormatDisable", function(args)
			if args.bang then
				vim.b.disable_autoformat = true
			else
				vim.g.disable_autoformat = true
			end
		end, {
			desc = "Disable autoformat-on-save",
			bang = true,
		})

		vim.api.nvim_create_user_command("FormatEnable", function(args)
			if args.bang then
				vim.b.disable_autoformat = false
			else
				vim.g.disable_autoformat = false
				vim.b.disable_autoformat = false
			end
		end, {
			desc = "Enable autoformat-on-save",
			bang = true,
		})

		local toggle = require("snacks.toggle")
		toggle
			.new({
				id = "auto-format-on-save",
				name = "Auto Format on Save",
				get = function()
					return not vim.g.disable_autoformat
				end,
				set = function(state)
					vim.g.disable_autoformat = not state
				end,
			})
			:map("<leader>uf")
	end,
}
