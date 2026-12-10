if not Plugin_status["rcarriga/nvim-dap-ui"] then
	return {}
end

return {
	"rcarriga/nvim-dap-ui",
	dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio", "leoluz/nvim-dap-go" },

	config = function()
		local dap = require("dap")
		local dapui = require("dapui")
		dapui.setup()

		vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle Breakpoint " })
		vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Continue Debugging" })
		vim.keymap.set("n", "<leader>ds", dap.step_over, { desc = "Step Over" })

		-- require("dap-go").setup({
		-- 	dap_configurations = {
		-- 		{
		-- 			type = "go",
		-- 			name = "Debug main in src/",
		-- 			request = "launch",
		-- 			program = "${file}",
		-- 			cwd = "${workspaceFolder}/src", -- ¡Esto es CLAVE!
		-- 		},
		-- 	},
		-- })

		dap.listeners.before.attach.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.launch.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.event_terminated.dapui_config = function()
			dapui.close()
		end
		dap.listeners.before.event_exited.dapui_config = function()
			dapui.close()
		end

		require("dap").adapters.go = {
			type = "server",
			host = "127.0.0.1",
			port = 38697,
		}

		require("dap").configurations.go = {
			{
				type = "go",
				name = "Attach to backend",
				mode = "remote",
				request = "attach",
				port = 38697,
				host = "127.0.0.1",
				processId = nil,
				program = "${workspaceFolder}/src",
			},
		}

		-- dap.adapters.go = {
		-- 	type = "server",
		-- 	port = "${port}",
		-- 	executable = {
		-- 		command = "dlv",
		-- 		args = { "dap", "-l", "127.0.0.1:${port}" },
		-- 	},
		-- }
		--
		-- local workspace = vim.fn.getcwd()
		--
		-- dap.configurations.go = {
		-- 	{
		-- 		type = "go",
		-- 		name = "Debug Fiber Server",
		-- 		request = "launch",
		-- 		program = workspace .. "/src",
		-- 		cwd = workspace .. "/src",
		-- 		env = {
		-- 			ENV_FILE = ".env.dev",
		-- 		},
		-- 	},
		-- }
		-- local function is_my_project()
		-- 	-- Detecta si estás en tu proyecto por la existencia de algún archivo único
		-- 	return vim.fn.filereadable(".air.toml") == 1
		-- end

		-- if is_my_project() then
		-- dap.configurations.go = {
		-- 	{
		-- 		type = "go",
		-- 		name = "Debug backend desde /src con ENV_FILE",
		-- 		request = "launch",
		-- 		program = "${workspaceFolder}/src",
		-- 		cwd = "${workspaceFolder}/src",
		-- 		env = {
		-- 			ENV_FILE = ".env.dev",
		-- 		},
		-- 	},
		-- }
		-- end
	end,
}
