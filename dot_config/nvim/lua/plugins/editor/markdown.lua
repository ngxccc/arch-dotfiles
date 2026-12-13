return {
  {
    "selimacerbas/markdown-preview.nvim",
    dependencies = { "selimacerbas/live-server.nvim" },
    ft = { "markdown" },
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreview<cr>", desc = "Toggle Markdown Preview (Browser)" },
      { "<leader>mS", "<cmd>MarkdownPreviewStop<cr>", desc = "Stop Markdown Preview Server" },
    },
    config = function()
      require("markdown_preview").setup({
        instance_mode = "takeover",
        open_browser = true,
        default_theme = "dark",
        debounce_ms = 300,
      })
    end,
  },
}