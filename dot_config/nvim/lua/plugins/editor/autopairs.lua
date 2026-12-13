return {
  "windwp/nvim-autopairs",
  event = "InsertEnter",

  opts = {
    check_ts = true,
    enabled = function(bufnr)
      return not require("config.bigfile").is_big_file(bufnr)
    end,
    ts_config = {
      lua = { "string", "source" },
      javascript = { "template_string" },
      java = false,
    },
    disable_filetype = { "TelescopePrompt" },
    fast_wrap = {
      map = "<M-e>",
      chars = { "{", "[", "(", "\"", "'" },
      pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], "%s+", ""),
      offset = 0,
      end_key = "$",
      keys = "qwertyuiopzxcvbnmasdfghjkl",
      check_comma = true,
      highlight = "PmenuSel",
      highlight_grey = "LineNr",
    },
  },

}