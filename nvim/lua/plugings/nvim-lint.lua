if not Plugin_status["mfussenegger/nvim-lint"] then
	return {}
end
return {
	"mfussenegger/nvim-lint",
	dependencies = {
		"williamboman/mason.nvim",
		-- {
		-- 	"rshkarin/mason-nvim-lint",
		-- 	config = function()
		-- 		require("mason-nvim-lint").setup({
		-- 			ensure_installed = {
		-- 				-- "eslint_d",
		-- 				-- "typos",
		-- 				-- "biome",
		-- 				--"golangci-lint"
		-- 			},
		-- 		})
		-- 	end,
		-- },
	},
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		require("lint").linters_by_ft = {
			-- javascript = { "biome" },
			-- typescript = { "biome" },
			-- javascriptreact = { "biome" },
			-- typescriptreact = { "biome" },
			--
			-- go = { "cspell", "typos" },
			-- go = { "typos" },
		}

		local lint = require("lint")
		lint.linters.typos = require("lint.util").wrap(lint.linters.typos, function(diagnostic)
			diagnostic.severity = vim.diagnostic.severity.HINT
			return diagnostic
		end)

		vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
			callback = function()
				-- try_lint without arguments runs the linters defined in `linters_by_ft`
				-- for the current filetype
				require("lint").try_lint()

				-- You can call `try_lint` with a linter name or a list of names to always
				-- run specific linters, independent of the `linters_by_ft` configuration
				-- require("lint").try_lint("cspell")
				-- require("lint").try_lint("typos")
			end,
		})
	end,
}
