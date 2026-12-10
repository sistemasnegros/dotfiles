if not Plugin_status["nvimdev/dashboard-nvim"] then
	return {}
end
return {
	"nvimdev/dashboard-nvim",
	event = "VimEnter",
	config = function()
		require("dashboard").setup({})
	end,
	dependencies = { { "nvim-tree/nvim-web-devicons" } },
}
