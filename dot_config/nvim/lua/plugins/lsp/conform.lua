return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  config = function()
    local formatters = {
      lua = { "stylua" },
      python = { "ruff_format" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      javascript = { "oxfmt", "prettier", stop_after_first = true },
      typescript = { "oxfmt", "prettier", stop_after_first = true },
      javascriptreact = {
        "oxfmt",
        "prettier",
        stop_after_first = true,
      },
      typescriptreact = {
        "oxfmt",
        "prettier",
        stop_after_first = true,
      },
      css = { "prettier" },
      html = { "prettier" },
      json = { "oxfmt", "prettier", stop_after_first = true },
      jsonc = { "oxfmt", "prettier", stop_after_first = true },
      markdown = { "rumdl", "prettier" },
      go = { "goimports", "gofumpt" },
      sql = { "sql_formatter" },
      rust = { "rustfmt", lsp_format = "fallback" },
      toml = { "taplo" },
    }

    require("conform").setup({
      formatters_by_ft = formatters,
      format_on_save = function(bufnr)
        if require("config.bigfile").is_big_file(bufnr) then
          return nil
        end
        return {
          timeout_ms = 1000,
          lsp_fallback = true,
        }
      end,
      formatters = {
        oxfmt = {
          condition = function(_, ctx)
            return require("config.project_config").has_config(
              ctx.dirname,
              { ".oxfmtrc.json", ".oxfmtrc" }
            )
          end,
        },
        prettier = {
          condition = function(_, ctx)
            if not ctx.filename or ctx.filename == "" then
              return true
            end

            local pc = require("config.project_config")
            local has_prettier = pc.has_config(ctx.dirname, {
              ".prettierrc",
              ".prettierrc.json",
              ".prettierrc.yml",
              ".prettierrc.yaml",
              ".prettierrc.json5",
              ".prettierrc.js",
              ".prettierrc.cjs",
              ".prettierrc.mjs",
              "prettier.config.js",
              "prettier.config.cjs",
              "prettier.config.mjs",
            })
            if has_prettier then
              return true
            end

            return not pc.has_config(ctx.dirname, { ".oxfmtrc.json", ".oxfmtrc" })
          end,
        },
        sql_formatter = {
          prepend_args = { "-l", "postgresql" },
        },
      },
    })
  end,
}
