local set = vim.opt

set.modeline = false
set.mouse = "a"

set.relativenumber = true
set.number = true

set.tabstop = 2
set.shiftwidth = 2
set.softtabstop = 2
set.autoindent = true
set.expandtab = true

set.list = true
set.listchars = {
  tab = "▸ ",
  space = "·",
  trail = "•",
  nbsp = "␣",
}

set.ignorecase = true
set.smartcase = true

set.termguicolors = true
set.background = "dark"
set.signcolumn = "yes"

set.cursorline = true

set.backspace = "indent,eol,start"

set.splitbelow = true
set.splitright = true

set.iskeyword:append("-")

set.scrolloff = 8

set.swapfile = false
set.backup = false
set.undodir = vim.fn.stdpath("data") .. "/undo"
set.undofile = true

set.incsearch = true

set.updatetime = 250

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
local path_sep = package.config:sub(1, 1) == "\\" and ";" or ":"
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. path_sep .. vim.env.PATH
end

set.cmdheight = 0
set.wrap = false
set.linebreak = false
set.breakindent = false

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("AutoCreateDir", { clear = true }),
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

vim.lsp.log.set_level("OFF")
