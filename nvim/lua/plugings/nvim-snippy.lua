if not Plugin_status["dcampos/nvim-snippy"] then
	return {}
end
return {
	"dcampos/nvim-snippy",
	dependencies = {
		"honza/vim-snippets",
	},
}
