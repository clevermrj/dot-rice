vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.updatetime = 250     -- CursorHold (LSP reference highlight) after 250ms, not 4s
vim.opt.signcolumn = "yes"   -- keep text from shifting when diagnostics appear
vim.o.winborder = "rounded"  -- rounded borders on all floating windows (hover, diagnostics...)

-- HTML, CSS, JS, JSON → 2 spaces
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "html", "css", "javascript", "json", "lua", "yaml", "text", "markdown", "nix" },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.expandtab = true
  end,
})

-- Python, Java, C → 4 spaces
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "python", "java", "c", "cpp", "go" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.expandtab = true
  end,
})
