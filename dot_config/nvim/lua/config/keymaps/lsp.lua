vim.keymap.set(
  "n",
  "gl",
  vim.diagnostic.open_float,
  { desc = "Show Line Diagnostics" }
)
vim.keymap.set(
  "n",
  "[d",
  function()
    vim.diagnostic.jump({ count = -1 })
  end,
  { desc = "Go to Previous Diagnostic" }
)
vim.keymap.set(
  "n",
  "]d",
  function()
    vim.diagnostic.jump({ count = 1 })
  end,
  { desc = "Go to Next Diagnostic" }
)

local function copy_line_diagnostics()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(0, { lnum = line })
  if #diagnostics == 0 then
    vim.notify("No diagnostics on current line", vim.log.levels.WARN)
    return
  end
  local messages = {}
  for _, d in ipairs(diagnostics) do
    table.insert(
      messages,
      string.format("[%s] %s", d.code or d.source or "LSP", d.message)
    )
  end
  local text = table.concat(messages, "\n")
  vim.fn.setreg("+", text)
  vim.notify(
    "Copied " .. #diagnostics .. " diagnostic(s) to clipboard",
    vim.log.levels.INFO
  )
end

vim.keymap.set(
  "n",
  "<leader>yd",
  copy_line_diagnostics,
  { desc = "Yank Line Diagnostics" }
)

local function get_active_file_path()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    return nil
  end
  return path
end

vim.keymap.set("n", "<leader>yp", function()
  require("config.path").yank(get_active_file_path(), "rel")
end, { desc = "Yank Relative Path" })

vim.keymap.set("n", "<leader>yP", function()
  require("config.path").yank(get_active_file_path(), "abs")
end, { desc = "Yank Absolute Path" })

vim.keymap.set("n", "<leader>yn", function()
  require("config.path").yank(get_active_file_path(), "name")
end, { desc = "Yank File Name" })

vim.keymap.set(
  "n",
  "<leader>li",
  ":checkhealth vim.lsp<CR>",
  { desc = "LSP Info Healthcheck" }
)
vim.keymap.set("n", "<leader>lr", function()
  vim.cmd("silent! checktime")
  pcall(vim.diagnostic.reset)
  if vim.fn.exists(":VtsExec") == 2 then
    pcall(vim.cmd, "VtsExec restart_tsserver")
  end
  local clients = vim.lsp.get_clients()
  if #clients > 0 then
    local seen = {}
    for _, client in ipairs(clients) do
      if not seen[client.name] then
        seen[client.name] = true
        pcall(vim.cmd, "lsp restart " .. client.name)
      end
    end
  end
  if not vim.bo.modified and vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
    pcall(vim.cmd, "edit")
  end
  local ok_lint, lint = pcall(require, "lint")
  if ok_lint then
    lint.try_lint()
  end
  vim.notify("Reloaded buffers, LSP & lint cache", vim.log.levels.INFO)
end, { desc = "Reload Buffers, LSP & Lint" })

vim.keymap.set(
  "n",
  "<leader>qo",
  ":copen<CR>",
  { silent = true, desc = "Quickfix Open" }
)
vim.keymap.set(
  "n",
  "<leader>qc",
  ":cclose<CR>",
  { silent = true, desc = "Quickfix Close" }
)
vim.keymap.set(
  "n",
  "<leader>qn",
  ":cnext<CR>zz",
  { desc = "Quickfix Next item" }
)
vim.keymap.set(
  "n",
  "<leader>qp",
  ":cprev<CR>zz",
  { desc = "Quickfix Prev item" }
)

vim.keymap.set(
  "n",
  "<leader>lo",
  "<cmd>lopen<CR>zz",
  { desc = "Location List Open" }
)
vim.keymap.set(
  "n",
  "<leader>lc",
  "<cmd>lclose<CR>",
  { desc = "Location List Close" }
)
vim.keymap.set(
  "n",
  "<leader>ln",
  "<cmd>lnext<CR>zz",
  { desc = "Location List Next item" }
)
vim.keymap.set(
  "n",
  "<leader>lp",
  "<cmd>lprev<CR>zz",
  { desc = "Location List Prev item" }
)
