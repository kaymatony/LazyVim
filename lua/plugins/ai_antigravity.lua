-- Antigravity AI Chat & Inline Coding Flow (powered by codecompanion.nvim + Gemini API)
-- Set GEMINI_API_KEY (or ANTIGRAVITY_API_KEY) in ~/.zshrc before launching Neovim.

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "codecompanion" },
      },
    },
    cmd = {
      "CodeCompanion",
      "CodeCompanionChat",
      "CodeCompanionActions",
      "CodeCompanionCmd",
    },
    keys = {
      { "<leader>ac", "<cmd>CodeCompanionChat Toggle<CR>", mode = { "n", "v" }, desc = "Antigravity: Toggle AI Chat" },
      { "<leader>aa", "<cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "Antigravity: Action Palette" },
      { "<leader>ai", ":CodeCompanion ", mode = { "n", "v" }, desc = "Antigravity: Inline Prompt" },
      { "<leader>aA", "<cmd>CodeCompanionChat Add<CR>", mode = "v", desc = "Antigravity: Add selection to Chat" },
    },
    opts = function()
      local api_key_env = (vim.env.ANTIGRAVITY_API_KEY and vim.env.ANTIGRAVITY_API_KEY ~= "")
          and "ANTIGRAVITY_API_KEY"
        or "GEMINI_API_KEY"

      return {
        interactions = {
          chat = {
            adapter = "gemini_legacy",
            roles = {
              llm = function(adapter)
                return "Antigravity (" .. adapter.formatted_name .. ")"
              end,
              user = "kaymatony",
            },
            keymaps = {
              send = {
                modes = { n = { "<CR>", "<C-s>" }, i = "<C-s>" },
              },
              close = {
                modes = { n = "<C-c>", i = "<C-c>" },
              },
            },
          },
          inline = { adapter = "gemini_legacy" },
          cmd = { adapter = "gemini_legacy" },
        },
        adapters = {
          http = {
            gemini_legacy = function()
              return require("codecompanion.adapters").extend("gemini_legacy", {
                env = {
                  api_key = api_key_env,
                },
                schema = {
                  model = {
                    default = "gemini-3-flash-preview",
                  },
                },
              })
            end,
          },
        },
        display = {
          chat = {
            window = {
              layout = "vertical",
              width = 0.38,
            },
          },
        },
      }
    end,
  },
}
