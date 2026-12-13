return {
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    config = function()
      require("tiny-inline-diagnostic").setup({
        preset = "classic",
        options = {
          show_source = true,
          multiple_diag_under_cursor = true,
        },
      })
    end,
  },

  {
    "dmmulroy/ts-error-translator.nvim",
    event = "VeryLazy",
    config = function()
      require("ts-error-translator").setup({
        auto_attach = true,
      })
    end,
  },
}
