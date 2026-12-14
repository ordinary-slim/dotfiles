return {
  "zk-org/zk-nvim",
  name = "zk",
  cmd = { "ZkDaily", "ZkToday", "ZkYesterday" },
  opts = {
    -- Can be "telescope", "fzf", "fzf_lua", "minipick", "snacks_picker",
    -- or select" (`vim.ui.select`).
    picker = "telescope",

    lsp = {
      -- `config` is passed to `vim.lsp.start(config)`
      config = {
        name = "zk",
        cmd = { "zk", "lsp" },
        filetypes = { "markdown" },
        -- on_attach = ...
        -- etc, see `:h vim.lsp.start()`
      },

      -- automatically attach buffers in a zk notebook that match the given filetypes
      auto_attach = {
        enabled = true,
      },
    },

    tags = {
      -- Configure how multiple tags should be combined in a ZkTags search
      -- Can be "AND" or "OR"
      multi_select_strategy = "AND",
    }
  },
  config = function(_, opts)
    local zk = require("zk")
    zk.setup(opts)

    local function journal_entry(date)
      zk.new({ dir = "journal/daily", date = date })
    end

    for _, cname in ipairs({"ZkDaily", "ZkToday"}) do
      vim.api.nvim_create_user_command(cname, function()
        journal_entry("today")
      end, {
          desc = "Create or open today's journal note",
        })
    end
    vim.api.nvim_create_user_command("ZkYesterday", function()
      journal_entry("yesterday")
    end, {
        desc = "Create or open yesterday's journal note",
      })
  end,
  keys = {
    {
      "<LocalLeader>z",
      "<cmd>ZkNotes<CR>",
      desc = "ZkNotes",
      mode = { "n" },
    }
  }
}
