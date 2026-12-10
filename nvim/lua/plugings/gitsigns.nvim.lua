if not Plugin_status["lewis6991/gitsigns.nvim"] then
	return {}
end
return {
	"lewis6991/gitsigns.nvim",
	config = function()
		require("gitsigns").setup({
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
				untracked = { text = "┆" },
			},
			signs_staged = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
				untracked = { text = "┆" },
			},
		})
		-- local gitsigns = require('gitsigns')
		-- map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
		map("n", "<leader>gp", ":Gitsigns preview_hunk <cr>")
		map("n", "<leader>gu", ":Gitsigns toggle_current_line_blame <cr>")
	end,
}
