return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000, -- load before every other plugin
        config = function()
            require("tokyonight").setup({
                transparent = true, -- covers Normal, NormalNC, SignColumn, floats, etc.
            })
            vim.cmd.colorscheme "tokyonight"
        end
    },
    {
        "nvim-lualine/lualine.nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            options = {
                theme = 'tokyonight',
            },
        }
    },
}
