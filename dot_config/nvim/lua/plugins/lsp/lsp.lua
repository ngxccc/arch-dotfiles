return {
  {
    "williamboman/mason.nvim",
    cmd = {
      "Mason",
      "MasonInstall",
      "MasonUninstall",
      "MasonUninstallAll",
      "MasonUpdate",
      "MasonLog",
    },
    config = function()
      require("mason").setup({ ui = { border = "rounded" } })
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    cmd = { "MasonToolsInstall", "MasonToolsUpdate", "MasonToolsClean" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "stylua",
          "lua-language-server",
          "selene",
          "pyright",
          "ruff",
          "vtsls",
          "eslint-lsp",
          "prettier",
          "oxfmt",
          "oxlint",
          "html-lsp",
          "css-lsp",
          "tailwindcss-language-server",
          "json-lsp",
          "prisma-language-server",
          "sqls",
          "sql-formatter",
          "shfmt",
          "shellcheck",
          "bash-language-server",
          "hadolint",
          "dockerfile-language-server",
          "actionlint",
          "rumdl",
          "marksman",
          "yaml-language-server",
          "yamllint",
          "tree-sitter-cli",
          "gopls",
          "gofumpt",
          "goimports",
          "golangci-lint",
          "ast-grep",
          "taplo",
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "b0o/schemastore.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      vim.diagnostic.config({
        virtual_text = false,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "✘",
            [vim.diagnostic.severity.WARN] = "▲",
            [vim.diagnostic.severity.HINT] = "⚑",
            [vim.diagnostic.severity.INFO] = "»",
          },
        },
      })

      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      local servers = require("config.lsp_servers")
      for server, config in pairs(servers) do
        local ok, err = pcall(function()
          vim.lsp.config(server, config)
          vim.lsp.enable(server)
        end)
        if not ok then
          vim.notify(
            ("Failed to configure LSP server '%s': %s"):format(server, err),
            vim.log.levels.ERROR
          )
        end
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client then
            return
          end

          local bufname = vim.api.nvim_buf_get_name(ev.buf)
          if bufname:match("^diffview://") or vim.bo[ev.buf].buftype ~= "" then
            vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
            return
          end

          if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end

          if require("config.bigfile").is_big_file(ev.buf) then
            vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
            return
          end

          pcall(vim.keymap.del, "n", { "gra", "gri", "grn", "grr", "grt", "grx" }, { buf = ev.buf })

          if client:supports_method("textDocument/codeLens") then
            vim.lsp.codelens.enable(true, { bufnr = ev.buf })
          end

          for _, map in ipairs(require("config.keymaps.lsp_attach")) do
            vim.keymap.set(map[1], map[2], map[3], {
              buf = ev.buf,
              silent = true,
              desc = map[4],
            })
          end
        end,
      })
    end,
  },
}
