return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "TSInstallDefaults", "TSUpdate" },
  build = ":TSUpdate",
  dependencies = {
    "nvim-treesitter/nvim-treesitter-textobjects",
    "windwp/nvim-ts-autotag",
  },
  config = function()
    require("nvim-treesitter").setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    vim.api.nvim_create_user_command("TSInstallDefaults", function()
      require("nvim-treesitter.install").prefer_git = true
      require("nvim-treesitter").install({
        "json", "python", "javascript", "typescript", "tsx", "yaml",
        "html", "css", "markdown", "markdown_inline", "bash", "lua",
        "vim", "vimdoc", "c", "dockerfile", "gitignore",
        "sql", "graphql", "xml",
        "go", "gomod", "gowork", "gotmpl",
        "rust", "ron", "toml",
      })
    end, { desc = "Install all default Treesitter parsers" })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = {
        "json", "python", "javascript", "javascriptreact", "typescript",
        "typescriptreact", "yaml", "html", "css", "markdown", "bash",
        "sh", "lua", "vim", "sql", "graphql", "c", "dockerfile",
        "gitignore", "go", "gomod", "gowork", "gotmpl",
        "rust", "ron", "toml",
      },
      callback = function(args)
        local bufnr = args.buf
        if require("config.bigfile").is_big_file(bufnr) then
          vim.bo[bufnr].indentexpr = ""
          vim.bo[bufnr].autoindent = false
          return
        end

        pcall(vim.treesitter.start, bufnr)
        vim.bo[bufnr].indentexpr = require("nvim-treesitter").indentexpr
      end,
    })

    require("nvim-ts-autotag").setup({})

    require("nvim-treesitter-textobjects").setup({
      select = {
        enable = true,
        lookahead = true,
      },
    })

    local select_maps = {
      { "af", "@function.outer", "Select outer function" },
      { "if", "@function.inner", "Select inner function" },
      { "ac", "@class.outer", "Select outer class" },
      { "ic", "@class.inner", "Select inner class" },
      { "aa", "@parameter.outer", "Select outer parameter" },
      { "ia", "@parameter.inner", "Select inner parameter" },
      { "ai", "@conditional.outer", "Select outer conditional" },
      { "ii", "@conditional.inner", "Select inner conditional" },
    }
    for _, map in ipairs(select_maps) do
      vim.keymap.set({ "x", "o" }, map[1], function()
        require("nvim-treesitter-textobjects.select").select_textobject(map[2], "textobjects")
      end, { desc = map[3] })
    end

    local move_maps = {
      { "]f", "goto_next_start", "@function.outer", "Next Function Start" },
      { "[f", "goto_previous_start", "@function.outer", "Previous Function Start" },
      { "]F", "goto_next_end", "@function.outer", "Next Function End" },
      { "[F", "goto_previous_end", "@function.outer", "Previous Function End" },
      { "]c", "goto_next_start", "@class.outer", "Next Class Start" },
      { "[c", "goto_previous_start", "@class.outer", "Previous Class Start" },
    }
    for _, map in ipairs(move_maps) do
      vim.keymap.set({ "n", "x", "o" }, map[1], function()
        require("nvim-treesitter-textobjects.move")[map[2]](map[3], "textobjects")
      end, { desc = map[4] })
    end
  end,
}
