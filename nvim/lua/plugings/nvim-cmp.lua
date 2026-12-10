if not Plugin_status["hrsh7th/nvim-cmp"] then
	return {}
end

return {
	"hrsh7th/nvim-cmp",
	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		-- "quangnguyen30192/cmp-nvim-ultisnips",
		-- "saadparwaiz1/cmp_luasnip",
		"dcampos/cmp-snippy",
		{
			"zbirenbaum/copilot-cmp",
			enabled = Plugin_status["zbirenbaum/copilot.lua"],
			dependencies = {
				"zbirenbaum/copilot.lua", -- Required for copilot-cmp to work
			},
			config = function()
				require("copilot").setup(require("copilot-privacy").opts({
					suggestion = { enabled = false },
					panel = { enabled = false },
				}))
				require("copilot_cmp").setup()
			end,
		},
	},
	config = function()
		local cmp = require("cmp")
		-- local luasnip = require("luasnip")
		local snippy = require("snippy")

		local icons = {
			Text = " ",
			Method = " ",
			Function = " ",
			Constructor = " ",
			Field = " ",
			Variable = " ",
			Class = " ",
			Interface = " ",
			Module = " ",
			Property = " ",
			Unit = " ",
			Value = " ",
			Enum = " ",
			Keyword = " ",
			Snippet = " ",
			Color = " ",
			File = " ",
			Reference = " ",
			Folder = " ",
			EnumMember = " ",
			Constant = " ",
			Struct = " ",
			Event = " ",
			Operator = " ",
			TypeParameter = " ",
			Copilot = " ",
		}

		-- tab copilot
		local has_words_before = function()
			if vim.api.nvim_buf_get_option(0, "buftype") == "prompt" then
				return false
			end
			local line, col = unpack(vim.api.nvim_win_get_cursor(0))
			return col ~= 0 and vim.api.nvim_buf_get_text(0, line - 1, 0, line - 1, col, {})[1]:match("^%s*$") == nil
		end

		local sources = {
			{ name = "lazydev", group_index = 0 },
			{ name = "nvim_lsp", group_index = 2 },
			{ name = "snippy", group_index = 2, max_item_count = 10 },
		}
		if Plugin_status["zbirenbaum/copilot.lua"] then
			table.insert(sources, 1, { name = "copilot", group_index = 2 })
		end

		cmp.setup({
			snippet = {
				-- REQUIRED - you must specify a snippet engine
				expand = function(args)
					-- vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
					-- require("luasnip").lsp_expand(args.body) -- For `luasnip` users.
					require("snippy").expand_snippet(args.body) -- For `snippy` users.
					-- vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
					-- vim.snippet.expand(args.body) -- For native neovim snippets (Neovim v0.10+)
				end,
			},
			formatting = {
				fields = { "menu", "abbr", "kind" },
				format = function(_, vim_item)
					vim_item.kind = string.format("%s %s", icons[vim_item.kind], vim_item.kind)
					return vim_item
				end,
			},
			window = {
				completion = {
					max_height = 25,
					scrollbar = true,
					border = "rounded",
				},

				documentation = {
					max_height = 25,
					scrollbar = true,
					border = "rounded",
				}, -- o "single", "double", "solid", etc.

				-- documentation = cmp.config.window.bordered(),
			},
			mapping = cmp.mapping.preset.insert({
				["<C-b>"] = cmp.mapping.scroll_docs(-4),
				["<C-f>"] = cmp.mapping.scroll_docs(4),
				["<C-Space>"] = cmp.mapping.complete(),
				["<C-e>"] = cmp.mapping.abort(),

				-- ["<CR>"] = cmp.mapping.confirm({ select = true, behavior = cmp.ConfirmBehavior.Replace }),

				-- ["<CR>"] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
				-- "       ['<C-n>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }, { 'i', 'c' }),
				-- "       ['<C-p>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }, { 'i', 'c' }),

				-- ["<CR>"] = cmp.mapping(function(fallback)
				-- 	if cmp.visible() then -- copilot
				-- 		cmp.confirm({
				-- 			select = false,
				-- 			behavior = cmp.ConfirmBehavior.Replace,
				-- 		})
				-- 	elseif snippy.can_expand_or_advance() then
				-- 		snippy.expand_or_advance()
				-- 	else
				-- 		fallback()
				-- 	end
				-- end, { "i", "s" }),
				["<CR>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						-- Solo confirmar si hay un ítem explícitamente seleccionado
						if cmp.get_selected_entry() then
							cmp.confirm({
								select = false,
								behavior = cmp.ConfirmBehavior.Replace,
							})
						else
							fallback() -- Si no hay selección, hacer el comportamiento normal de Enter
						end
					elseif snippy.can_expand_or_advance() then
						snippy.expand_or_advance()
					else
						fallback()
					end
				end, { "i", "s" }),

				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() and has_words_before() then -- copilot
						-- cmp.select_next_item()
						fallback()
					elseif snippy.can_expand_or_advance() then
						snippy.expand_or_advance()
					else
						fallback()
					end
				end, { "i", "s" }),

				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					elseif snippy.can_jump(-1) then
						snippy.previous()
					else
						fallback()
					end
				end, { "i", "s" }),
				-- snippet
				-- 	["<CR>"] = cmp.mapping(function(fallback)
				-- 		if cmp.visible() then
				-- 			if luasnip.expandable() then
				-- 				luasnip.expand()
				-- 			else
				-- 				cmp.confirm({
				-- 					select = true,
				-- 					behavior = cmp.ConfirmBehavior.Replace,
				-- 				})
				-- 			end
				-- 		else
				-- 			fallback()
				-- 		end
				-- 	end),
				--
				-- 	["<Tab>"] = cmp.mapping(function(fallback)
				-- 		if cmp.visible() then
				-- 			-- cmp.select_next_item()
				-- 			fallback()
				-- 		elseif luasnip.locally_jumpable(1) then
				-- 			luasnip.jump(1)
				-- 		else
				-- 			fallback()
				-- 		end
				-- 	end, { "i", "s" }),
				--
				-- 	["<S-Tab>"] = cmp.mapping(function(fallback)
				-- 		if cmp.visible() then
				-- 			cmp.select_prev_item()
				-- 		elseif luasnip.locally_jumpable(-1) then
				-- 			luasnip.jump(-1)
				-- 		else
				-- 			fallback()
				-- 		end
				-- 	end, { "i", "s" }),
			}),
			sources = cmp.config.sources(sources, {
				{ name = "buffer" },
				{ name = "path" },
			}),
		})

		-- To use git you need to install the plugin petertriho/cmp-git and uncomment lines below
		-- Set configuration for specific filetype.
		--[[ cmp.setup.filetype('gitcommit', {
    sources = cmp.config.sources({
      { name = 'git' },
    }, {
      { name = 'buffer' },
    })
 })
 require("cmp_git").setup() ]]
		--

		-- Use buffer source for `/` and `?` (if you enabled `native_menu`, this won't work anymore).
		cmp.setup.cmdline({ "/", "?" }, {
			mapping = cmp.mapping.preset.cmdline(),
			sources = {
				{ name = "buffer" },
			},
		})

		-- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
		cmp.setup.cmdline(":", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = cmp.config.sources({
				{ name = "path" },
			}, {
				{ name = "cmdline" },
			}),
			matching = { disallow_symbol_nonprefix_matching = false },
		})

		-- Set up lspconfig.
		-- local capabilities = require('cmp_nvim_lsp').default_capabilities()
		-- Replace <YOUR_LSP_SERVER> with each lsp server you've enabled.
		-- require('lspconfig')['tsserver'].setup {
		--   capabilities = capabilities
		-- }
	end,
}
