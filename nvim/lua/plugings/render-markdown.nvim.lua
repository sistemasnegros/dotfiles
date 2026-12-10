if not Plugin_status["MeanderingProgrammer/render-markdown.nvim"] then
	return {}
end
return {
	"MeanderingProgrammer/render-markdown.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" }, -- nvim-treesitter not required in Neovim 0.12+ (uses vim.treesitter core)
	opts = {},

	config = function()
		require("render-markdown").setup({
			file_types = { "markdown", "copilot-chat" },
			-- Keep the sign column reserved for diagnostics and Git changes.
			sign = { enabled = false },
			code = {
				-- Snacks.image renders Mermaid; concealing its fences hides the image.
				disable = { "mermaid" },
			},
			overrides = {
				filetype = {
					markdown = {
						-- Stable reading outside Insert; show source while editing.
						render_modes = { "n", "v", "V", "\22", "c", "t" },
						anti_conceal = { enabled = false },
						win_options = {
							concealcursor = { rendered = "nvc" },
						},
					},
				},
			},
		})
	end,
}
