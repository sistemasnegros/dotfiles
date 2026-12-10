if not Plugin_status["akinsho/bufferline.nvim"] then
	return {}
end

return {
	"akinsho/bufferline.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	-- event = "BufReadPre",
	opts = {
		options = {
			diagnostics = "coc",
		},
	},

	config = function(_, opts)
		require("bufferline").setup(opts)
		map("n", "<C-Right>", ": BufferLineCycleNext <cr>")
		map("n", "<C-Left>", ": BufferLineCyclePrev <cr>")
		map("n", "<leader>q", ": bd <cr>")
	end,
}
