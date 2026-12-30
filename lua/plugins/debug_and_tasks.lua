-- Debugging (DAP) & Async Task Runner (Overseer) Flow
-- Integrates codelldb for C/C++ binaries and Overseer for async build/test/solver runs.

return {
  -- 1. Extend nvim-dap with explicit C/C++ Launch & Attach profiles via codelldb
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")

      local c_configs = {
        {
          name = "Launch executable (codelldb)",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Attach to running process (codelldb)",
          type = "codelldb",
          request = "attach",
          pid = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
      }

      dap.configurations.c = dap.configurations.c or c_configs
      dap.configurations.cpp = dap.configurations.cpp or c_configs
    end,
  },

  -- 2. Overseer: async task runner (compile C/C++, run Make, Python scripts, Docker labs)
  {
    "stevearc/overseer.nvim",
    optional = true,
    opts = {
      task_list = {
        direction = "bottom",
        min_height = 12,
        max_height = 20,
        default_detail = 1,
      },
    },
  },
}
