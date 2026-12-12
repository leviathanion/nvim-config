vim.o.termguicolors = true
vim.o.completeopt = { "menu", "menuone", "noselect" }
vim.o.pumheight = 10
vim.o.scrolloff = 8
vim.o.scrolloffpad = 1
vim.o.sidescrolloff = 8

vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.shiftround = true
vim.o.expandtab = true
vim.o.smartindent = true

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = false
vim.o.mouse = "a"
vim.o.writebackup = false
vim.o.swapfile = false
vim.o.updatetime = 300
vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = true
vim.o.cmdheight = 0
vim.o.showtabline = 2
vim.o.showmode = false
vim.o.errorbells = true
vim.o.visualbell = true

vim.wo.number = true
vim.wo.cursorline = true
vim.wo.signcolumn = "yes"
vim.wo.colorcolumn = "80"

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_nvim_net_plugin = 1
vim.g.loaded_nvim_dir_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1
vim.g.loaded_tarPlugin = 1

return {
  useMirror = false,
  mirrorURL = "https://hub.fgit.gq/",
}
