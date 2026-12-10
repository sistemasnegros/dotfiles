return {
	"nickjvandyke/opencode.nvim",
	enabled = Plugin_status["nickjvandyke/opencode.nvim"],
	-- event = "BufReadPre", -- this will only start session saving when an actual file was opened
	dependencies = {
		{ "folke/snacks.nvim", opts = { input = {}, picker = {}, terminal = {} } },
	},
	keys = {
		-- {
		-- 	"<leader>it",
		-- 	function()
		-- 		require("opencode").toggle()
		-- 	end,
		-- 	mode = { "n" },
		-- 	desc = "Toggle OpenCode",
		-- },
		{
			"<leader>it",
			function()
				local wins_before = vim.api.nvim_list_wins()

				require("opencode").toggle()

				vim.defer_fn(function()
					local wins_after = vim.api.nvim_list_wins()

					-- buscar la ventana nueva
					for _, win in ipairs(wins_after) do
						if not vim.tbl_contains(wins_before, win) then
							vim.api.nvim_set_current_win(win)

							-- si es terminal, entrar en insert
							local buf = vim.api.nvim_win_get_buf(win)
							if vim.bo[buf].buftype == "terminal" then
								vim.cmd("startinsert")
							end

							return
						end
					end
				end, 30) -- 👈 delay real, schedule NO basta
			end,
			mode = { "n" },
			desc = "Toggle OpenCode (auto focus terminal)",
		},
		{
			"<leader>ia",
			function()
				require("opencode").select({ submit = true })
			end,
			mode = { "n", "x" },
			desc = "OpenCode select",
		},
		{
			"<leader>iq",
			function()
				require("opencode").ask("", { submit = true })
			end,
			mode = { "n", "x" },
			desc = "OpenCode ask",
		},
		{
			"<leader>ii",
			function()
				require("opencode").ask("@this: ", { submit = true })
			end,
			mode = { "n", "x" },
			desc = "OpenCode ask with context",
		},
		{
			"<leader>ib",
			function()
				require("opencode").ask("@file ", { submit = true })
			end,
			mode = { "n", "x" },
			desc = "OpenCode ask about buffer",
		},
		{
			"<leader>ip",
			function()
				require("opencode").prompt("@this", { submit = true })
			end,
			mode = { "n", "x" },
			desc = "OpenCode prompt",
		},
		-- Built-in prompts
		-- {
		-- 	"<leader>ape",
		-- 	function()
		-- 		require("opencode").prompt("explain", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode explain",
		-- },
		-- {
		-- 	"<leader>apf",
		-- 	function()
		-- 		require("opencode").prompt("fix", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode fix",
		-- },
		-- {
		-- 	"<leader>apd",
		-- 	function()
		-- 		require("opencode").prompt("diagnose", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode diagnose",
		-- },
		-- {
		-- 	"<leader>apr",
		-- 	function()
		-- 		require("opencode").prompt("review", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode review",
		-- },
		-- {
		-- 	"<leader>apt",
		-- 	function()
		-- 		require("opencode").prompt("test", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode test",
		-- },
		-- {
		-- 	"<leader>apo",
		-- 	function()
		-- 		require("opencode").prompt("optimize", { submit = true })
		-- 	end,
		-- 	mode = { "n", "x" },
		-- 	desc = "OpenCode optimize",
		-- },
		{
			"<C-w>q",
			function()
				vim.cmd("hide")
			end,
			mode = { "t" },
			desc = "Hide OpenCode window",
		},
		{
			"<C-w><Right>",
			function()
				vim.cmd("wincmd l")
			end,
			mode = { "t" },
			desc = "Go to right window (from OpenCode)",
		},
	},
	config = function()
		vim.g.opencode_opts = {
			provider = {
				snacks = {
					win = {
						position = "left",
						focus = true, -- 👈 clave
					},
				},
			},
		}
		vim.o.autoread = true
	end,
}
