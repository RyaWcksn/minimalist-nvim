-- Kotlin: kotlin-lsp (github.com/Kotlin/kotlin-lsp), standalone archive in ~/.local/share/kotlin-lsp, bundles its own JRE

-- Run gradle/maven for the module that owns `uri`, in a terminal split.
local function run(uri, gradle_args, maven_args)
	local file = vim.uri_to_fname(uri)
	local module = vim.fs.root(file, { 'build.gradle.kts', 'build.gradle', 'pom.xml' })
	if not module then return vim.notify('kotlin_lsp: no build file for ' .. file, vim.log.levels.ERROR) end
	local maven = vim.uv.fs_stat(module .. '/pom.xml') ~= nil
	local wrapper = maven and 'mvnw' or 'gradlew'
	local wrapper_dir = vim.fs.root(module, wrapper)
	local cmd = { wrapper_dir and (wrapper_dir .. '/' .. wrapper) or (maven and 'mvn' or 'gradle') }
	vim.list_extend(cmd, maven and maven_args or gradle_args)
	vim.cmd('botright new')
	vim.fn.jobstart(cmd, { term = true, cwd = module })
end

---@type vim.lsp.Config
return {
	cmd = { vim.fn.expand('~/.local/share/kotlin-lsp/bin/intellij-server'), '--stdio' },
	filetypes = { 'kotlin' },
	root_markers = {
		{ 'settings.gradle', 'settings.gradle.kts' },
		{ 'build.gradle', 'build.gradle.kts', 'pom.xml' },
		'.git',
	},
	-- server sends no codelens unless asked
	init_options = { runMainCodeLens = true, runTestCodeLens = true },
	commands = {
		-- shortcut: gradle `run` uses the application plugin's mainClass, not the lens's mainClass
		['intellij.jvm.runMain'] = function(command)
			local a = command.arguments[1]
			if not a.noDebug then return vim.notify('kotlin_lsp: no Kotlin debugger set up, use Run', vim.log.levels.WARN) end
			run(a.uri, { 'run' }, { 'compile', 'exec:java', '-Dexec.mainClass=' .. a.mainClass })
		end,
		-- testId is "pkg.Class" or "pkg.Class#method"
		['intellij.jvm.runTest'] = function(command)
			local a = command.arguments[1]
			if not a.noDebug then return vim.notify('kotlin_lsp: no Kotlin debugger set up, use Run Test', vim.log.levels.WARN) end
			run(a.uri, { 'test', '--tests', (a.testId:gsub('#', '.')) },
				{ 'test', '-Dtest=' .. a.testId:gsub('^.*%.', '') })
		end,
	},
}
