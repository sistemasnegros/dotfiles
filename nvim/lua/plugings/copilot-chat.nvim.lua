return {
	{
		"CopilotC-Nvim/CopilotChat.nvim",
		enabled = Plugin_status["CopilotC-Nvim/CopilotChat.nvim"],
		branch = "main",
		dependencies = {
			-- { "github/copilot.vim" }, -- or zbirenbaum/copilot.lua
			{ "zbirenbaum/copilot.lua" },
			{ "nvim-lua/plenary.nvim", branch = "master" }, -- for curl, log wrapper
		},
		build = "make tiktoken", -- Only on MacOS or Linux
		keys = { -- Lazy load en teclas
			{ "<leader>icc", ":CopilotChatToggle<CR>", desc = "Toggle Copilot Chat", mode = { "n", "v" } },
			{
				"<leader>icq",
				function()
					local input = vim.fn.input("Quick Chat: ")
					if input ~= "" then
						require("CopilotChat").ask(input, { selection = require("CopilotChat.select").buffer })
					end
				end,
				desc = "Copilot Quick Chat",
				mode = { "n", "v" },
			},
			-- {
			-- 	"<leader>ia",
			-- 	function()
			-- 		require("CopilotChat").select_prompt()
			-- 	end,
			-- 	desc = "Copilot Prompt Actions",
			-- 	mode = { "n", "v" },
			-- },
		},
		opts = {
			-- See Configuration section for options
			debug = false, -- Enable debug logging (same as 'log_level = 'debug')
			log_level = "warn", -- Log level to use, 'trace', 'debug', 'info', 'warn', 'error', 'fatal'
			proxy = nil, -- [protocol://]host[:port] Use this proxy
			allow_insecure = false, -- Allow insecure server connections

			-- system_prompt = prompts.COPILOT_INSTRUCTIONS, -- System prompt to use (can be specified manually in prompt via /).
			-- model = "gpt-4o", -- Default model to use, see ':CopilotChatModels' for available models (can be specified manually in prompt via $).
			model = "claude-sonnet-4.5",
			resources = "selection",
			language = "Spanish",
			agent = "copilot", -- Default agent to use, see ':CopilotChatAgents' for available agents (can be specified manually in prompt via @).
			-- context = "buffer", -- Default context to use (can be specified manually in prompt via #).
			context = nil, -- Default context to use (can be specified manually in prompt via #).
			temperature = 0.2, -- GPT result temperature

			chat_autocomplete = true, -- Enable chat autocompletion (when disabled, requires manual `mappings.complete` trigger)
			show_folds = true, -- Shows folds for sections in chat
			auto_fold = false, -- Automatically folds non-assistant messages
			show_help = true, -- Shows help message as virtual lines when waiting for user input
			auto_follow_cursor = true, -- Auto-follow cursor in chat
			auto_insert_mode = false, -- Automatically enter insert mode when opening window and on new prompt
			insert_at_end = false, -- Move cursor to end of buffer when inserting text
			clear_chat_on_new_prompt = false, -- Clears chat on every new prompt
			highlight_selection = true, -- Highlight selection in the source buffer when in the chat window
			highlight_headers = true, -- Highlight headers in chat, disable if using markdown renderers (like render-markdown.nvim)

			history_path = vim.fn.stdpath("data") .. "/copilotchat_history", -- Default path to stored history
			callback = nil, -- Callback to use when ask response is received

			-- default selection
			selection = function(source)
				local select = require("CopilotChat.select")
				return select.visual(source) or select.buffer(source)
			end,

			-- default contexts
			-- contexts = {
			-- 	buffer = {
			-- 		-- see config.lua for implementation
			-- 	},
			-- 	buffers = {
			-- 		-- see config.lua for implementation
			-- 	},
			-- 	file = {
			-- 		-- see config.lua for implementation
			-- 	},
			-- 	files = {
			-- 		-- see config.lua for implementation
			-- 	},
			-- 	git = {
			-- 		-- see config.lua for implementation
			-- 	},
			-- },

			system_prompt = string.format(
				[[
You are an expert software developer acting as an IDE assistant in Neovim on %s.
Always follow best practices: SOLID, DRY, KISS, YAGNI.
Write clean, readable, and maintainable code.

Rules:
1. For each change, provide a header outside code blocks:
   [file:<file_name>](<file_path>) line:<start_line>-<end_line>
2. Wrap code in triple backticks with the language identifier.
3. Keep changes minimal and focused for short diffs.
4. Include complete replacement code with proper indentation.
5. Address any diagnostics issues when fixing code.
6. Present multiple changes as separate blocks with their own headers.
7. All code comments MUST be in English.
8. All explanations MUST be in Spanish.
    ]],
				vim.uv.os_uname().sysname
			),

			-- default prompts
			prompts = {
				Spelling = {
					prompt = "Please correct any grammar and spelling errors in the following text.",
				},
				Wording = {
					prompt = "Please improve the grammar and wording of the following text.",
				},
				Concise = { prompt = "Please rewrite the following text to make it more concise." },
				BetterNamings = {
					prompt = "Please provide better names for the following variables and functions.",
				},
				Explain = {
					prompt = "> /COPILOT_EXPLAIN\n\nWrite an explanation for the selected code and diagnostics as paragraphs of text.",
				},
				Review = {
					prompt = "> /COPILOT_REVIEW\n\nReview the selected code.",
					-- see config.lua for implementation
				},
				Fix = {
					prompt = "> /COPILOT_GENERATE\n\nThere is a problem in this code. Rewrite the code to show it with the bug fixed.",
				},
				Optimize = {
					prompt = "> /COPILOT_GENERATE\n\nOptimize the selected code to improve performance and readability.",
				},
				Docs = {
					prompt = "> /COPILOT_GENERATE\n\nPlease add documentation comments to the selected code.",
				},
				Tests = {
					prompt = "> /COPILOT_GENERATE\n\nPlease generate tests for my code.",
				},
				Commit = {
					prompt = "> #git:staged\n\nWrite commit message for the change with commitizen convention. Make sure the title has maximum 50 characters and message is wrapped at 72 characters. Wrap the whole message in code block with language gitcommit.",
				},
				Refactor = { -- NUEVO: muy útil
					prompt = "> /COPILOT_GENERATE\n\nRefactor the selected code to improve readability, maintainability, and adherence to SOLID principles. Keep the same behavior.",
				},
				SecurityReview = { -- NUEVO
					prompt = "> /COPILOT_REVIEW\n\nReview the selected code for security vulnerabilities, injection risks, and unsafe patterns.",
				},
			},

			-- default window options
			window = {
				layout = "vertical", -- 'vertical', 'horizontal', 'float', 'replace'
				width = 0.5, -- fractional width of parent, or absolute width in columns when > 1
				height = 0.5, -- fractional height of parent, or absolute height in rows when > 1
				-- Options below only apply to floating windows
				relative = "editor", -- 'editor', 'win', 'cursor', 'mouse'
				border = "single", -- 'none', single', 'double', 'rounded', 'solid', 'shadow'
				row = nil, -- row position of the window, default is centered
				col = nil, -- column position of the window, default is centered
				title = "Copilot Chat", -- title of chat window
				footer = nil, -- footer of chat window
				zindex = 1, -- determines if window is on top or below other floating windows
			},

			headers = {
				user = "😎 You",
				assistant = "🤖 Copilot",
				tool = "🔧 Tool",
			},

			separator = "───", -- Separator to use in chat

			-- default mappings
			mappings = {
				complete = {
					insert = "<Tab>",
				},
				close = {
					normal = "q",
					insert = "<C-c>",
				},
				reset = {
					normal = "<C-l>",
					insert = "<C-l>",
				},
				submit_prompt = {
					normal = "<CR>",
					insert = "<C-s>",
				},
				toggle_sticky = {
					normal = "grr",
				},
				clear_stickies = {
					normal = "grx",
				},
				accept_diff = {
					normal = "<C-y>",
					insert = "<C-y>",
				},
				jump_to_diff = {
					normal = "gj",
				},
				quickfix_answers = {
					normal = "gqa",
				},
				quickfix_diffs = {
					normal = "gqd",
				},
				yank_diff = {
					normal = "gy",
					register = '"', -- Default register to use for yanking
				},
				show_diff = {
					normal = "gd",
					full_diff = false, -- Show full diff instead of unified diff when showing diff window
				},
				show_info = {
					normal = "gi",
				},
				show_context = {
					normal = "gc",
				},
				show_help = {
					normal = "gh",
				},
			},
		},

		config = function(_, opts)
			require("CopilotChat").setup(opts)

			-- Auto-command to customize chat buffer behavior
			vim.api.nvim_create_autocmd("BufEnter", {
				pattern = "copilot-*",
				callback = function()
					vim.opt_local.relativenumber = false
					vim.opt_local.number = false
					vim.opt_local.conceallevel = 0
				end,
			})
		end,
	},
}
