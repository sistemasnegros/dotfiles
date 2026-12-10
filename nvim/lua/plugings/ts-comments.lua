if not Plugin_status["folke/ts-comments.nvim"] then
	return {}
end
return {
	"folke/ts-comments.nvim",
	event = "VeryLazy",
	opts = {},
}
