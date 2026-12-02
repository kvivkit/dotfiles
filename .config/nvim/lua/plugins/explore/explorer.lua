return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    picker = {
      enabled = true,
      sources = {
        explorer = {
          -- настройки конкретного источника explorer
          -- например, layout = { position = "right" }
        },
        files = { layout = { preset = "ivy" } },
        grep = { layout = { preset = "ivy" } },
        git_log = { layout = { preset = "vertical" } },
        buffers = { layout = { preset = "select", preview = false } },
      },
    },
    explorer = {
      enabled = true,
      replace_netrw = true, -- заменить netrw на explorer
    },
  },
  keys = {
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
    { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
    { "<leader>e", function() Snacks.explorer() end, desc = "File Explorer" },
  },
}
