if not Plugin_status["mg979/vim-visual-multi"] then
	return {}
end
return {
	"mg979/vim-visual-multi",
	lazy = false,
	branch = "master",
	init = function()
		vim.g.VM_maps = {
			["Find Under"] = "<C-d>",
			["Find Subword Under"] = "<C-d>",
			["Add Cursor Up"] = "<A-Up>",
			["Add Cursor Down"] = "<A-Down>",
		}
		vim.g.VM_theme = "nord"
		--vim.g.VM_leader = "<Leader>m"
	end,
}
