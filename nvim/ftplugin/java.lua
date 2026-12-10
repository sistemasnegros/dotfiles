local ok, jdtls = pcall(require, "jdtls")
if not ok then
	return
end

local root = require("jdtls.setup").find_root({ ".project-root", ".git" })
local launcher = vim.fn.exepath("jdtls")
if not root or launcher == "" then
	return
end

local workspace_name = vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 12)
local workspace_dir = vim.fs.joinpath(vim.fn.stdpath("state"), "jdtls", workspace_name)
vim.fn.mkdir(workspace_dir, "p")

-- El lanzador elige la configuración de JDT LS para el sistema y arquitectura.
local cmd = { launcher, "-data", workspace_dir }
local package_dir = vim.fs.dirname(vim.uv.fs_realpath(launcher) or launcher)
local lombok = vim.env.DOTFILES_JDTLS_LOMBOK or vim.fs.joinpath(package_dir, "lombok.jar")
if vim.fn.filereadable(lombok) == 1 then
	table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
end

local config = {
	cmd = cmd,
	root_dir = root,

	settings = {
		java = {
			-- signatureHelp = { enabled = true },
			extendedClientCapabilities = jdtls.extendedClientCapabilities,
			maven = {
				downloadSources = true,
			},
			referencesCodeLens = {
				enabled = true,
			},
			references = {
				includeDecompiledSources = true,
			},
			-- inlayHints = {
			-- 	parameterNames = {
			-- 		enabled = "all", -- literals, all, none
			-- 	},
			-- },
			-- format = {
			-- 	enabled = true,
			-- },
		},
	},

	init_options = {
		bundles = {},
	},
}
jdtls.start_or_attach(config)
