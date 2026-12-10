if not Plugin_status["folke/lazydev.nvim"] then
	return {}
end

return {
	"folke/lazydev.nvim",
	ft = "lua",
	dependencies = {
		"neovim/nvim-lspconfig",
		"hrsh7th/nvim-cmp",
	},
	opts = {
		library = {
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
		integrations = {
			cmp = true,
			lspconfig = true,
			coq = false,
		},
		enabled = function(root_dir)
			return not vim.uv.fs_stat(root_dir .. "/.luarc.json")
		end,
	},
}
