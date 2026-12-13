vim.loader.enable()

require("config.options")
require("config.bigfile").setup()
require("config.clipboard").setup()
require("config.tabline").setup()
require("config.keybinds")
require("config.lazy")
