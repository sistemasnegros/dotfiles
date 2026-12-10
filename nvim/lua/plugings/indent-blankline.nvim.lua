if not Plugin_status["lukas-reineke/indent-blankline.nvim"] then
	return {}
end
return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	config = function()
		require("ibl").setup({
			scope = {
				enabled = true,
				show_start = false,
			},
			exclude = {
				filetypes = {
					"dashboard",
					"lspinfo",
					"packer",
					"checkhealth",
					"help",
					"man",
					"gitcommit",
					"TelescopePrompt",
					"TelescopeResults",
					"''",
				},
			},
		})
	end,
}
