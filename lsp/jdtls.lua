-- Java: Eclipse JDT Language Server, installed from tarball in ~/.local/share/jdtls
local share = vim.fn.expand('~/.local/share')
---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		-- jdtls needs a separate workspace data dir per project
		local data = vim.fn.stdpath('cache') .. '/jdtls/' .. vim.fn.sha256(root):sub(1, 16)
		return vim.lsp.rpc.start({
			share .. '/jdtls/bin/jdtls',
			-- SDKMAN default java; jdtls needs 25+
			'--java-executable', vim.fn.expand('~/.sdkman/candidates/java/current/bin/java'),
			'--jvm-arg=-javaagent:' .. share .. '/jdtls/lombok.jar',
			'-data', data,
		}, dispatchers, { cwd = root })
	end,
	filetypes = { 'java' },
	root_markers = {
		{ 'settings.gradle', 'settings.gradle.kts', 'mvnw', 'gradlew' },
		{ 'pom.xml', 'build.gradle', 'build.gradle.kts' },
		'.git',
	},
	settings = {
		java = {
			inlayHints = { parameterNames = { enabled = 'all' } },
			referencesCodeLens = { enabled = true },
			implementationsCodeLens = { enabled = true },
		},
	},
}
