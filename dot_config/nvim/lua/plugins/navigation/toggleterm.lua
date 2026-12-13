return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec" },
  keys = {
    { [[<C-t>]], desc = "Toggle terminal" },
  },
  config = function()
    require("toggleterm").setup({
      size = 20,
      open_mapping = [[<C-t>]],
      hide_numbers = true,
      shade_terminals = true,
      shading_factor = 2,
      start_in_insert = true,
      insert_mappings = true,
      persist_size = true,
      direction = "horizontal",
      close_on_exit = true,
    })

    local function set_terminal_keymaps()
      vim.wo[0].winpinned = true
      vim.keymap.set("t", "<esc><esc>", [[<C-\><C-n>]], { buf = 0, desc = "Escape Terminal Mode" })
      vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], { buf = 0, desc = "Go to Left Window" })
      vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], { buf = 0, desc = "Go to Lower Window" })
      vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], { buf = 0, desc = "Go to Upper Window" })
      vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], { buf = 0, desc = "Go to Right Window" })
      vim.keymap.set("t", "<C-Up>", [[<Cmd>resize +2<CR>]], { buf = 0, desc = "Resize Terminal Height +" })
      vim.keymap.set("t", "<C-Down>", [[<Cmd>resize -2<CR>]], { buf = 0, desc = "Resize Terminal Height -" })
      vim.keymap.set("t", "<C-Left>", [[<Cmd>vertical resize -2<CR>]], { buf = 0, desc = "Resize Terminal Width -" })
      vim.keymap.set("t", "<C-Right>", [[<Cmd>vertical resize +2<CR>]], { buf = 0, desc = "Resize Terminal Width +" })
    end

    vim.api.nvim_create_autocmd("TermOpen", {
      group = vim.api.nvim_create_augroup("UserTerminalKeymaps", { clear = true }),
      pattern = "term://*",
      callback = set_terminal_keymaps,
    })
  end,
}