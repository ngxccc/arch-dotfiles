return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      lua = { "selene" },
      sh = { "shellcheck" },
      bash = { "shellcheck" },
      dockerfile = { "hadolint" },
      markdown = { "rumdl" },
      go = { "golangcilint" },
    }

    -- rumdl 0.3 writes JSON to stdout; nvim-lint defaults to stderr
    lint.linters.rumdl.stream = "stdout"

    local function buf_dir(bufnr)
      local name = vim.api.nvim_buf_get_name(bufnr)
      return name ~= "" and vim.fs.dirname(name) or nil
    end

    local function is_workflow(bufnr)
      local name = vim.api.nvim_buf_get_name(bufnr)
      return name:match("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
    end

    local function has_oxlint_config(bufnr)
      return require("config.project_config").has_config(
        buf_dir(bufnr),
        { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" }
      )
    end

    local function linters_for(bufnr)
      local linters = {}
      local ft = vim.bo[bufnr].filetype
      for _, part in ipairs(vim.split(ft, ".", { plain = true })) do
        vim.list_extend(linters, lint.linters_by_ft[part] or {})
      end

      if ft:match("^ya?ml") then
        if is_workflow(bufnr) then
          if vim.fn.executable("actionlint") == 1 then
            table.insert(linters, "actionlint")
          end
          linters = vim.tbl_filter(function(name)
            return name ~= "yamllint"
          end, linters)
        elseif vim.fn.executable("yamllint") == 1 then
          table.insert(linters, "yamllint")
        end
      elseif
        (
          ft == "javascript"
          or ft == "typescript"
          or ft == "javascriptreact"
          or ft == "typescriptreact"
        )
        and vim.fn.executable("oxlint") == 1
        and has_oxlint_config(bufnr)
      then
        table.insert(linters, "oxlint")
      end

      return linters
    end

    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      group = vim.api.nvim_create_augroup("UserLinting", { clear = true }),
      callback = function(args)
        if require("config.bigfile").is_big_file(args.buf) then
          return
        end
        lint.try_lint(linters_for(args.buf))
      end,
    })
  end,
}
