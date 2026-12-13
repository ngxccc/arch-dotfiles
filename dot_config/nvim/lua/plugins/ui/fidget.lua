return {
  "j-hui/fidget.nvim",
  event = "LspAttach",
  opts = {
    progress = {
      suppress_on_insert = true,
      ignore_done_already = true,
      ignore = { "pyright" },
      display = {
        progress_icon = { pattern = "dots", period = 1 },
        done_ttl = 0.5,
      },
    },
    notification = {
      window = {
        winblend = 0,
      },
      configs = {
        default = {
          ttl = 3,
        },
      },
    },
  },
}
