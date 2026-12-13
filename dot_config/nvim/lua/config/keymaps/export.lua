vim.api.nvim_create_user_command("ExportKeymaps", function()
  local ok_lazy, lazy = pcall(require, "lazy")
  if ok_lazy then
    pcall(lazy.load, { plugins = { "nvim-treesitter" } })
  end

  local modes = {
    { mode = "n", label = "Normal" },
    { mode = "x", label = "Visual" },
    { mode = "o", label = "Operator" },
    { mode = "i", label = "Insert" },
    { mode = "t", label = "Terminal" },
  }

  local mode_labels = {
    n = "Normal",
    x = "Visual",
    v = "Visual",
    o = "Operator",
    i = "Insert",
    t = "Terminal",
  }

  local desc_overrides = {
    ["vim.lsp.buf.code_action()"] = "LSP Code Action",
    ["vim.lsp.buf.implementation()"] = "LSP Go to Implementation",
    ["vim.lsp.buf.rename()"] = "LSP Rename Symbol",
    ["vim.lsp.buf.references()"] = "LSP Show References",
    ["vim.lsp.buf.type_definition()"] = "LSP Go to Type Definition",
    ["vim.lsp.buf.document_symbol()"] = "LSP Document Symbols",
    ["vim.lsp.codelens.run()"] = "LSP Run CodeLens",
  }

  local function sort_entries(entries)
    table.sort(entries, function(a, b)
      if a.lhs == b.lhs then
        return a.mode < b.mode
      end
      return a.lhs < b.lhs
    end)
    return entries
  end

  local function append_table(lines, entries)
    table.insert(lines, "| Keymap | Mode | Action / Description |")
    table.insert(lines, "| :--- | :--- | :--- |")
    for _, map in ipairs(sort_entries(entries)) do
      table.insert(lines, string.format("| **`%s`** | %s | %s |", map.lhs, map.mode, map.desc))
    end
  end

  local function collect_tuple_maps(list, target, seen, warn_dups)
    for _, map in ipairs(list) do
      local mode_list = type(map[1]) == "table" and map[1] or { map[1] }
      for _, m in ipairs(mode_list) do
        local key_id = m .. ":" .. map[2]
        if seen and seen[key_id] then
          if warn_dups then
            table.insert(warn_dups, string.format("Duplicate keymap %s (%s)", map[2], mode_labels[m] or m))
          end
        else
          if seen then
            seen[key_id] = true
          end
          table.insert(target, {
            lhs = map[2],
            mode = mode_labels[m] or m,
            desc = map[4],
          })
        end
      end
    end
  end

  local sorted_maps = {}
  local seen = {}
  local collisions = {}

  for _, m in ipairs(modes) do
    local keymaps = vim.api.nvim_get_keymap(m.mode)
    for _, map in ipairs(keymaps) do
      local desc = map.desc
      if desc and (desc:sub(1, 6) == ":help " or desc:sub(1, 1) == ":") then
        desc = nil
      end

      if desc and desc ~= "" then
        desc = desc_overrides[desc] or desc
        local lhs = map.lhs:gsub(" ", "<leader>")
        local key_id = m.mode .. ":" .. lhs
        if not seen[key_id] then
          seen[key_id] = true
          table.insert(sorted_maps, { lhs = lhs, mode = m.label, desc = desc })
        end
      end
    end
  end

  local ok_lsp, lsp_keymaps = pcall(require, "config.keymaps.lsp_attach")
  if ok_lsp then
    collect_tuple_maps(lsp_keymaps, sorted_maps, seen, collisions)
  end

  local leader_by_mode = {}
  for _, map in ipairs(sorted_maps) do
    if map.lhs:sub(1, 8) == "<leader>" and map.lhs ~= "<leader><leader>" then
      leader_by_mode[map.mode] = leader_by_mode[map.mode] or {}
      table.insert(leader_by_mode[map.mode], map.lhs)
    end
  end
  for mode_label, keys in pairs(leader_by_mode) do
    table.sort(keys)
    for i = 1, #keys do
      for j = i + 1, #keys do
        if keys[j]:sub(1, #keys[i]) == keys[i] and keys[j] ~= keys[i] then
          table.insert(
            collisions,
            string.format("Prefix collision in %s: %s vs %s", mode_label, keys[i], keys[j])
          )
        end
      end
    end
  end

  local lines = {
    "# 🚀 Automatically Generated Neovim Keymaps",
    "",
    "Generated on: " .. os.date("%Y-%m-%d %H:%M:%S"),
    "",
  }
  append_table(lines, sorted_maps)

  local ok_rust, rust_maps = pcall(require, "config.keymaps.rust_attach")
  if ok_rust then
    local rust_entries = {}
    collect_tuple_maps(rust_maps.rust or {}, rust_entries)
    collect_tuple_maps(rust_maps.crates or {}, rust_entries)
    if #rust_entries > 0 then
      table.insert(lines, "")
      table.insert(lines, "## 🦀 Rust & Cargo.toml (Buffer-local)")
      table.insert(lines, "")
      append_table(lines, rust_entries)
    end
  end

  local ok_oil, oil_cfg = pcall(require, "oil.config")
  if ok_oil and type(oil_cfg.keymaps) == "table" then
    local oil_entries = {}
    for lhs, spec in pairs(oil_cfg.keymaps) do
      if spec then
        local mode = type(spec) == "table" and (mode_labels[spec.mode] or spec.mode) or "Normal"
        local desc = type(spec) == "table" and (spec.desc or spec[1]) or tostring(spec)
        table.insert(oil_entries, {
          lhs = lhs,
          mode = mode or "Normal",
          desc = desc,
        })
      end
    end
    if #oil_entries > 0 then
      table.insert(lines, "")
      table.insert(lines, "## 📂 Oil.nvim (Buffer-local)")
      table.insert(lines, "")
      append_table(lines, oil_entries)
    end
  end

  table.insert(lines, "")
  table.insert(
    lines,
    "> Blink.cmp insert-mode keys (`<Tab>`, `<S-Tab>`, `<C-j>`, `<C-k>`, `<C-Space>`, `<C-e>`, `<CR>`, `<C-f>`, `<C-b>`, `<C-x>`) are internal to blink.cmp and do not appear in `nvim_get_keymap()`."
  )

  local file_path = vim.fn.stdpath("config") .. "/KEYMAPS_AUTOGEN.md"
  local f = io.open(file_path, "w")
  if f then
    f:write(table.concat(lines, "\n") .. "\n")
    f:close()
    vim.notify("Successfully exported clean keymaps to " .. file_path, vim.log.levels.INFO)
  else
    vim.notify("Failed to write keymaps file", vim.log.levels.ERROR)
  end

  if #collisions > 0 then
    vim.notify(
      "Keymap collisions detected:\n- " .. table.concat(collisions, "\n- "),
      vim.log.levels.WARN
    )
  end
end, { desc = "Export all active keymaps to Markdown" })
