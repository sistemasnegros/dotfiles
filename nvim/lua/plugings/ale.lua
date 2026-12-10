if not Plugin_status["dense-analysis/ale"] then
	return {}
end

return {
	"dense-analysis/ale",
	config = function()
		-- Configuration goes here.
		local g = vim.g

		-- g.ale_ruby_rubocop_auto_correct_all = 1

		g.ale_linters = {
			-- ruby = { 'rubocop', 'ruby' },
			-- lua = { 'lua_language_server' }
			javascript = { "eslint" },
			typescript = { "eslint" },
			go = { "golangci-lint" },
		}

		g.ale_virtualtext_cursor = "current"

		--let g:ale_sign_error = '>>'
		-- let g:ale_sign_warning = '--'
		g.ale_sign_error = ">>"
		g.ale_sign_warning = "--"
		g.ale_sign_column_always = 1

		g.ale_echo_msg_error_str = "E"
		g.ale_echo_msg_warning_str = "Q"
		g.ale_echo_msg_format = "[%linter%] %s [%severity%]"

		-- g.ale_echo_msg_format = '[%linter%] %s [%severity%]'

		g.ale_fixers = {
			go = { "gofumpt" },
		}
	end,
}
