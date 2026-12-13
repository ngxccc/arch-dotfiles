vim.loader.enable()

if vim.lsp.get_clients then
  vim.lsp.get_active_clients = vim.lsp.get_clients
end

require("config.options")
require("config.bigfile").setup()
require("config.clipboard").setup()
require("config.tabline").setup()
require("config.keybinds")
require("config.lazy")
