return {
	"nomnivore/ollama.nvim",

	dependencies = {
		"nvim-lua/plenary.nvim",
	},

	cmd = {
		"Ollama",
		"OllamaModel",
		"OllamaServe",
		"OllamaServeStop",
	},

	keys = {
		{
			"<leader>oo",
			":<c-u>lua require('ollama').prompt()<cr>",
			desc = "ollama prompt",
			mode = { "n", "v" },
		},
		{
			"<leader>oG",
			":<c-u>lua require('ollama').prompt('Generate_Code')<cr>",
			desc = "ollama generate code",
			mode = { "n", "v" },
		},
	},

	opts = {
		opts = {
			model = "deepseek-coder:6.7b",
			url = "http://127.0.0.1:11434",

			serve = {
				on_start = false,
				command = "ollama",
				args = { "serve" },
				stop_command = "pkill",
				stop_args = { "-SIGTERM", "ollama" },
			},

			prompts = {
				Sample_Prompt = {
					prompt = "This is a sample prompt that receives $input and $sel.",
					input_label = "> ",
					model = "mistral",
					action = "display",
				},
			},
		},
	},

	config = function(_, opts)
		require("ollama").setup(opts)

		-- =========================
		-- SAFE BUFFER FIX (no `...`, no crash)
		-- =========================

		vim.api.nvim_create_autocmd("User", {
			pattern = "Ollama*",
			callback = function()
				local buf = vim.api.nvim_get_current_buf()

				if vim.api.nvim_buf_is_valid(buf) then
					vim.bo.modifiable = true
					vim.bo.readonly = false
				end
			end,
		})

		-- =========================
		-- OPTIONAL SAFETY WRAP (no varargs)
		-- =========================

		local orig_set_lines = vim.api.nvim_buf_set_lines

		vim.api.nvim_buf_set_lines = function(buf, start, end_, strict, replacement)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end

			local ok = pcall(function()
				local old_mod = vim.bo[buf].modifiable
				local old_ro = vim.bo[buf].readonly

				vim.bo[buf].modifiable = true
				vim.bo[buf].readonly = false

				orig_set_lines(buf, start, end_, strict, replacement)

				vim.bo[buf].modifiable = old_mod
				vim.bo[buf].readonly = old_ro
			end)

			if not ok then
				-- fallback (no crash ever)
				return orig_set_lines(buf, start, end_, strict, replacement)
			end
		end
	end,
}
