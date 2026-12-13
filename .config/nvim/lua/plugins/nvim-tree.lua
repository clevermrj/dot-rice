return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    {
      "<leader>e",
      function()
        require("nvim-tree.api").tree.toggle({ focus = false, find_file = true })
      end,
      desc = "Toggle file tree",
    },
    { "<leader>E", "<cmd>NvimTreeFocus<cr>", desc = "Focus file tree" },
  },
  opts = {
    hijack_netrw = false, -- leave :Ex / <leader>cd to netrw consistently
    view = { width = 32 },
    renderer = {
      group_empty = true,
      highlight_git = true,
      indent_markers = { enable = true },
    },
    git = { enable = true },
    filters = { dotfiles = false },
  },
}
