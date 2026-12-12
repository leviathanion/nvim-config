local M = {}
local api = vim.api
local telescope = require("configs.telescope")

-- 只发给当前 JDTLS。LSP 取消后仍可收到响应，关闭时先使回调失效。
local function search(client, buf, query, done)
  local timer, id
  local function close()
    if not timer then
      return
    end
    if not timer:is_closing() then
      timer:close()
    end
    timer = nil
    if id and client.requests[id] then
      client:cancel_request(id)
    end
  end

  local function finish(err, symbols)
    if timer then
      close()
      done(err, symbols)
    end
  end

  timer = vim.defer_fn(function()
    if not timer then
      return
    end
    if not client.attached_buffers[buf] then
      return finish({ message = "客户端已断开" })
    end
    local params = { query = query, sourceOnly = true }
    local sent
    sent, id = client:request("java/searchSymbols", params, finish, buf)
    if not sent then
      return finish({ message = "请求发送失败" })
    end
    if timer then
      timer = vim.defer_fn(function()
        finish({ message = "请求超时" })
      end, 10000)
    end
  end, vim.fn.strchars(query) == 1 and 110 or 16)
  return close
end

local function entry_maker(encoding, types_only)
  -- 只在预览、跳转或导出时按目标文件换算列号。
  local function column(entry)
    local loc = entry.value.location
    local pos = vim.pos.lsp(vim.uri.to_buf(loc.uri), loc.range.start, encoding)
    return pos.col + 1, true
  end
  local make = require("telescope.make_entry").gen_from_lsp_symbols({ entry_index = { col = column } })
  return function(symbol)
    local kind = vim.lsp.protocol.SymbolKind[symbol.kind] or "Unknown"
    local loc = symbol.location
    if not loc or not loc.range or not loc.range.start or type(loc.uri) ~= "string" then
      return
    end
    if types_only and not vim.list_contains(telescope.symbol_types, kind:lower()) then
      return
    end
    local container = vim.isnil(symbol.containerName) and "" or " in " .. symbol.containerName
    return make({
      filename = vim.uri.to_fname(loc.uri),
      lnum = loc.range.start.line + 1,
      text = ("[%s] %s%s"):format(kind, symbol.name, container),
      location = loc,
    })
  end
end

local function pick(client, buf, types_only)
  local ok, pickers = pcall(require, "telescope.pickers")
  if not ok then
    vim.notify("没有找到 telescope", vim.log.levels.ERROR)
    return
  end
  local actions = require("telescope.actions")
  local action_set = require("telescope.actions.set")
  local state = require("telescope.actions.state")
  local config = require("telescope.config").values
  local make_entry = entry_maker(client.offset_encoding, types_only)
  local prompt_buf, tick

  local function find(self, prompt, add, complete)
    self:close()
    local query = vim.trim(prompt)
    if query == "" then
      return complete()
    end

    local version = tick
    self.close = search(client, buf, query, function(err, symbols)
      if not api.nvim_buf_is_valid(prompt_buf) or version ~= api.nvim_buf_get_changedtick(prompt_buf) then
        return
      end
      if err then
        vim.notify("JDTLS 符号搜索失败：" .. err.message, vim.log.levels.WARN)
      end
      local index = 0
      for _, symbol in ipairs(symbols or {}) do
        local entry = make_entry(symbol)
        if entry then
          index = index + 1
          entry.index = index
          if add(entry) then
            return
          end
        end
      end
      complete()
    end)
  end

  pickers.new({}, {
    prompt_title = "LSP Dynamic Workspace Symbols",
    results_title = types_only and "Java 源码类型" or "Java 源码符号",
    finder = setmetatable({ close = function() end }, { __call = find }),
    previewer = config.qflist_previewer({}),
    sorter = config.generic_sorter({}),
    on_input_filter_cb = function()
      tick = api.nvim_buf_get_changedtick(prompt_buf)
    end,
    attach_mappings = function(prompt, map)
      prompt_buf = prompt
      local picker = state.get_current_picker(prompt)
      -- 输入已更新时，上一批结果可能还显示在窗口里。
      local function stale()
        local entry = picker:get_selection()
        return tick ~= api.nvim_buf_get_changedtick(prompt)
          or not entry or not picker.manager:find_entry(entry)
      end

      actions.to_fuzzy_refine:replace_if(stale, actions.nop)
      map("i", "<C-space>", actions.to_fuzzy_refine)
      action_set.select:replace(function(_, how)
        if stale() then
          return
        end
        local entry = picker:get_selection()
        action_set.edit(prompt, state.select_key_to_edit_key(how))
        -- 退出插入模式后再把 quickfix 的 1 基列转换为光标列。
        local win = api.nvim_get_current_win()
        vim.schedule(function()
          if not api.nvim_win_is_valid(win) then
            return
          end
          local target = api.nvim_win_get_buf(win)
          if api.nvim_buf_get_name(target) == entry.filename and entry.lnum <= api.nvim_buf_line_count(target) then
            api.nvim_win_set_cursor(win, { entry.lnum, entry.col - 1 })
          end
        end)
      end)
      return true
    end,
  }):find()
end

function M.attach(client, buf)
  local mappings = {}
  local function bind(lhs, callback, desc)
    vim.keymap.set("n", lhs, callback, { buf = buf, silent = true, desc = desc })
    mappings[callback] = true
  end

  bind("<leader>fm", function() pick(client, buf, false) end, "搜索 Java 源码符号")
  bind("<leader>fc", function() pick(client, buf, true) end, "搜索 Java 源码类型")
  bind("<leader>fM", function() telescope.workspace_symbols() end, "搜索工作区符号（含依赖类型）")
  bind("<leader>fC", function() telescope.workspace_symbols(true) end, "搜索工作区类型（含依赖）")

  api.nvim_create_autocmd("LspDetach", {
    buf = buf,
    callback = function(ev)
      if ev.data.client_id ~= client.id then
        return
      end
      for _, mapping in ipairs(api.nvim_buf_get_keymap(buf, "n")) do
        if mappings[mapping.callback] then
          vim.keymap.del("n", mapping.lhs, { buf = buf })
        end
      end
      return true
    end,
  })
end

return M
