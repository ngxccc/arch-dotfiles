return {
  {
    "selimacerbas/markdown-preview.nvim",
    dependencies = { "selimacerbas/live-server.nvim" },
    ft = { "markdown" },
    cmd = { "MdKite" },
    keys = {
      { "<leader>mp", "<cmd>MdKite start<cr>", desc = "Toggle Markdown Preview (Browser)" },
      { "<leader>mS", "<cmd>MdKite stop<cr>", desc = "Stop Markdown Preview Server" },
    },
    config = function()
      require("mdkite").setup({
        instance_mode = "takeover",
        open_browser = true,
        default_theme = "dark",
        debounce_ms = 300,
      })
    end,
  },
}