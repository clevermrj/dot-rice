return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                highlight = { enable = true },
                indent = { enable = true },
                ensure_installed = { "javascript", "typescript", "tsx", "html", "lua","c" },
            })
        end,
    },

    -- Add nvim-ts-autotag right below treesitter
    {
        "windwp/nvim-ts-autotag",
        ft = { "javascriptreact", "typescriptreact", "javascript", "typescript", "html" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("nvim-ts-autotag").setup()
        end,
    },

    -- Other plugins...
}
