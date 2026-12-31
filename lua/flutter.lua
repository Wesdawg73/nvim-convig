local M = {}

-- Check if we're in a Flutter project
function M.is_flutter_project()
	local cwd = vim.fn.getcwd()
	return vim.fn.isdirectory(cwd .. "/lib") == 1 and vim.fn.filereadable(cwd .. "/pubspec.yaml") == 1
end

-- Start Android emulator only
function M.start_android_emulator()
	if not M.is_flutter_project() then
		print("Not a Flutter project")
		return
	end
	-- Replace with your emulator name
	local emulator_name = "Pixel_6_API_33"
	print("Starting emulator: " .. emulator_name)
	vim.fn.jobstart("emulator -avd " .. emulator_name .. " -netdelay none -netspeed full", { detach = true })
end

-- Build Flutter app
function M.flutter_build()
	if not M.is_flutter_project() then
		print("Not a Flutter project")
		return
	end
	print("Building Flutter app...")
	vim.fn.jobstart("flutter build apk", { detach = true })
end

-- Hot reload
function M.flutter_hotreload()
	if not M.is_flutter_project() then
		print("Not a Flutter project")
		return
	end
	print("Hot reloading Flutter app...")
	vim.fn.jobstart("flutter hot reload", { detach = true })
end

-- Setup flutter-tools.nvim
function M.setup_flutter_tools()
	require("flutter-tools").setup({
		flutter_path = "flutter", -- adjust if flutter isn't in PATH
		widget_guides = { enabled = true },
		dev_log = { enabled = true, open_cmd = "tabedit" },
		outline = { open_cmd = "30vsplit" },
	})
end

return M
