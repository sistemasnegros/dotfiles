if not Plugin_status["folke/todo-comments.nvim"] then
	return {}
end

return {
	"folke/todo-comments.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"folke/trouble.nvim",
	},
	event = { "BufReadPost", "BufNewFile" },
	opts = {},
	keys = {
		{
			"]t",
			function()
				require("todo-comments").jump_next()
			end,
			desc = "Next Todo Comment",
		},
		{
			"[t",
			function()
				require("todo-comments").jump_prev()
			end,
			desc = "Previous Todo Comment",
		},
		{
			"<leader>st",
			"<cmd>Trouble todo toggle focus=false<cr>",
			desc = "Todo (Trouble)",
		},
		{
			"<leader>sT",
			"<cmd>TodoQuickFix keywords=TODO,FIX,FIXME<cr>",
			desc = "Todo/Fix/Fixme (Quickfix)",
		},
	},
}
