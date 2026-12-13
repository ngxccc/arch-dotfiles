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
        float = { border = "rounded" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "✘",
            [vim.diagnostic.severity.WARN] = "▲",
            [vim.diagnostic.severity.HINT] = "⚑",
            [vim.diagnostic.severity.INFO] = "»",
          },
        },
      })

      local orig_open_floating_preview = vim.lsp.util.open_floating_preview
      vim.lsp.util.open_floating_preview = function(contents, syntax, opts)
        opts = opts or {}
        opts.border = opts.border or "rounded"
        return orig_open_floating_preview(contents, syntax, opts)
      end

      local capabilities = require("blink.cmp").get_lsp_capabilities()
      local servers = require("config.lsp_servers")

      for server, config in pairs(servers) do
        config.capabilities = vim.tbl_deep_extend(
          "force",
          {},
          capabilities,
          config.capabilities or {}
        )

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

      vim.api.nvim_create_user_command("LspRestart", function(opts)
        local name = opts.args ~= "" and opts.args or nil
        local active_clients =
          vim.lsp.get_clients(name and { name = name } or {})

        if #active_clients == 0 then
          local msg = name and ("No active LSP client named " .. name)
            or "No active LSP clients"
          vim.notify(msg, vim.log.levels.WARN)
          return
        end

        for _, client in ipairs(active_clients) do
          local bufs = vim.tbl_keys(client.attached_buffers or {})
          local client_name = client.name
          client.stop()
          vim.defer_fn(function()
            for _, buf in ipairs(bufs) do
              if vim.api.nvim_buf_is_valid(buf) then
                vim.lsp.start(client.config, { bufs = { buf } })
              end
            end
            vim.notify(
              "Restarted LSP client: " .. client_name,
              vim.log.levels.INFO
            )
          end, 200)
        end
      end, {
        nargs = "?",
        complete = function()
          local clients = vim.lsp.get_clients()
          local names = {}
          for _, c in ipairs(clients) do
            table.insert(names, c.name)
          end
          return names
        end,
      })

      vim.api.nvim_create_user_command("LspStop", function(opts)
        local name = opts.args ~= "" and opts.args or nil
        local active_clients =
          vim.lsp.get_clients(name and { name = name } or {})

        if #active_clients == 0 then
          local msg = name and ("No active LSP client named " .. name)
            or "No active LSP clients"
          vim.notify(msg, vim.log.levels.WARN)
          return
        end

        for _, client in ipairs(active_clients) do
          client.stop()
          vim.notify("Stopped LSP client: " .. client.name, vim.log.levels.INFO)
        end
      end, {
        nargs = "?",
        complete = function()
          local clients = vim.lsp.get_clients()
          local names = {}
          for _, c in ipairs(clients) do
            table.insert(names, c.name)
          end
          return names
        end,
      })

      vim.api.nvim_create_user_command("LspStart", function(opts)
        local name = opts.args ~= "" and opts.args or nil
        if not name then
          vim.notify(
            "Please specify an LSP client name to start",
            vim.log.levels.ERROR
          )
          return
        end

        local config = servers[name]
        if not config then
          vim.notify(
            "LSP client not configured: " .. name,
            vim.log.levels.ERROR
          )
          return
        end

        local final_config =
          vim.tbl_deep_extend("force", { name = name }, config)
        vim.lsp.start(final_config)
        vim.notify("Started LSP client: " .. name, vim.log.levels.INFO)
      end, {
        nargs = "?",
        complete = function()
          local names = {}
          for name, _ in pairs(servers) do
            table.insert(names, name)
          end
          return names
        end,
      })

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
            vim.notify_once(
              "Big file detected: LSP features disabled for this buffer",
              vim.log.levels.WARN
            )
            return
          end

          pcall(vim.keymap.del, "n", "gra", { buffer = ev.buf })
          pcall(vim.keymap.del, "n", "gri", { buffer = ev.buf })
          pcall(vim.keymap.del, "n", "grn", { buffer = ev.buf })
          pcall(vim.keymap.del, "n", "grr", { buffer = ev.buf })
          pcall(vim.keymap.del, "n", "grt", { buffer = ev.buf })
          pcall(vim.keymap.del, "n", "grx", { buffer = ev.buf })

          for _, map in ipairs(require("config.keymaps.lsp_attach")) do
            vim.keymap.set(map[1], map[2], map[3], {
              buffer = ev.buf,
              silent = true,
              desc = map[4],
            })
          end
        end,
      })
    end,
  },
}
