return {
	"zbirenbaum/copilot.lua",
	enabled = Plugin_status["zbirenbaum/copilot.lua"],
	cmd = "Copilot",
	event = "InsertEnter",
	config = function()
		require("copilot").setup(require("copilot-privacy").opts())
	end,
}
