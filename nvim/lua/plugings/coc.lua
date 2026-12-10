if not Plugin_status["neoclide/coc.nvim"] then
	return {}
end
return {
	"neoclide/coc.nvim",
	branch = "release",

	config = function()
		-- Some servers have issues with backup files, see #649

		vim.opt.updatetime = 300
		vim.opt.signcolumn = "yes"

		-- let g:coc_global_extensions = ['coc-json', 'coc-git']
		vim.g.coc_global_extensions = {
			"coc-tsserver",
			"coc-svelte",
			"coc-spell-checker",
			"coc-snippets",
			"coc-prettier",
			"coc-html",
			"coc-git",
			"coc-emmet",
			"coc-cspell-dicts",
			"coc-go",
			"coc-sh",
			"coc-css",
			"coc-json",
			"coc-git",
			"coc-lua",
			"coc-pyright",
			"@yaegassy/coc-astro",
			-- 'coc-eslint',
		}

		local keyset = vim.keymap.set
		-- Autocomplete
		function _G.check_back_space()
			local col = vim.fn.col(".") - 1
			return col == 0 or vim.fn.getline("."):sub(col, col):match("%s") ~= nil
		end

		local opts = { silent = true, noremap = true, expr = true, replace_keycodes = false }
		-- keyset("i", "<TAB>", 'coc#pum#visible() ? coc#pum#next(1) : v:lua.check_back_space() ? "<TAB>" : coc#refresh()', opts)
		-- keyset("i", "<S-TAB>", [[coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"]], opts)

		-- Make <CR> to accept selected completion item or notify coc.nvim to format
		-- <C-g>u breaks current undo, please make your own choice
		keyset("i", "<cr>", [[coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"]], opts)

		-- Use <c-j> to trigger snippets
		keyset("i", "<c-j>", "<Plug>(coc-snippets-expand-jump)")
		-- Use <c-space> to trigger completion
		keyset("i", "<c-space>", "coc#refresh()", { silent = true, expr = true })

		-- Use `[g` and `]g` to navigate diagnostics
		-- Use `:CocDiagnostics` to get all diagnostics of current buffer in location list
		keyset("n", "gN", "<Plug>(coc-diagnostic-prev)", { silent = true })
		keyset("n", "gn", "<Plug>(coc-diagnostic-next)", { silent = true })

		-- GoTo code navigation
		keyset("n", "gd", "<Plug>(coc-definition)", { silent = true })
		keyset("n", "gy", "<Plug>(coc-type-definition)", { silent = true })
		keyset("n", "gi", "<Plug>(coc-implementation)", { silent = true })
		keyset("n", "gr", "<Plug>(coc-references)", { silent = true })

		-- Use K to show documentation in preview window
		function _G.show_docs()
			local cw = vim.fn.expand("<cword>")
			if vim.fn.index({ "vim", "help" }, vim.bo.filetype) >= 0 then
				vim.api.nvim_command("h " .. cw)
			elseif vim.api.nvim_eval("coc#rpc#ready()") then
				vim.fn.CocActionAsync("doHover")
			else
				vim.api.nvim_command("!" .. vim.o.keywordprg .. " " .. cw)
			end
		end

		keyset("n", "K", "<CMD>lua _G.show_docs()<CR>", { silent = true })

		-- Highlight the symbol and its references on a CursorHold event(cursor is idle)
		vim.api.nvim_create_augroup("CocGroup", {})
		vim.api.nvim_create_autocmd("CursorHold", {
			group = "CocGroup",
			command = "silent call CocActionAsync('highlight')",
			desc = "Highlight symbol under cursor on CursorHold",
		})

		-- Symbol renaming
		keyset("n", "<leader>rn", "<Plug>(coc-rename)", { silent = true })

		-- Formatting selected code
		--keyset("x", "gf", "<Plug>(coc-format-selected)", { silent = true })
		keyset("n", "gf", ": Format <CR>", { silent = true })

		-- Update signature help on jump placeholder
		vim.api.nvim_create_autocmd("User", {
			group = "CocGroup",
			pattern = "CocJumpPlaceholder",
			command = "call CocActionAsync('showSignatureHelp')",
			desc = "Update signature help on jump placeholder",
		})

		local opts = { silent = true, nowait = true }
		keyset("x", "ga", "<Plug>(coc-codeaction-selected)", opts)
		keyset("n", "ga", "<Plug>(coc-codeaction-selected)", opts)

		-- Remap keys for apply code actions at the cursor position.
		keyset("n", "<leader>ac", "<Plug>(coc-codeaction-cursor)", opts)
		-- Remap keys for apply source code actions for current file.
		keyset("n", "<leader>as", "<Plug>(coc-codeaction-source)", opts)
		-- Apply the most preferred quickfix action on the current line.
		keyset("n", "<leader>qf", "<Plug>(coc-fix-current)", opts)

		-- Remap keys for apply refactor code actions.
		-- keyset("n", "<leader>re", "<Plug>(coc-codeaction-refactor)", { silent = true })
		keyset("x", "<leader>r", "<Plug>(coc-codeaction-refactor-selected)", { silent = true })
		keyset("n", "<leader>r", "<Plug>(coc-codeaction-refactor-selected)", { silent = true })

		-- Add `:Format` command to format current buffer
		vim.api.nvim_create_user_command("Format", "call CocAction('format')", {})

		-- " Add `:Fold` command to fold current buffer
		vim.api.nvim_create_user_command("Fold", "call CocAction('fold', <f-args>)", { nargs = "?" })

		-- Add `:OR` command for organize imports of the current buffer
		vim.api.nvim_create_user_command("OR", "call CocActionAsync('runCommand', 'editor.action.organizeImport')", {})

		-- Crea un augroup para asegurar que no se dupliquen autocmds
		local format_group = vim.api.nvim_create_augroup("FormatOnSave", { clear = true })

		vim.api.nvim_create_autocmd("BufWritePre", {
			group = format_group,
			pattern = "*.go",
			callback = function()
				vim.fn.CocAction("format")
				vim.fn.CocAction("runCommand", "editor.action.organizeImport")
				vim.cmd("write") -- Guarda el archivo nuevamente
			end,
		})
	end,
}
