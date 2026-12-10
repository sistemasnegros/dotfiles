if not Plugin_status["sindrets/diffview.nvim"] then
	return {}
end
return {
	"dlyongemallo/diffview.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local actions = require("diffview.actions")
		require("diffview").setup({
			-- keymaps = {
			-- 	file_history_panel = {
			-- 		{
			-- 			"n",
			-- 			"<C-w>",
			-- 			actions.goto_file_tab,
			-- 			{ desc = "Open the file in a new tabpage" },
			-- 		},
			-- 	},
			-- },
		})
	end,
}
