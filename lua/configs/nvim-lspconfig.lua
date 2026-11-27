local M = {}

function M.config()
  vim.diagnostic.config({
    virtual_lines = {
      current_line = true,
    },
    -- 在插入模式下是否显示诊断？不要
    update_in_insert = false,
  })

  local servers = { "lua_ls", "pyright", "gopls", "zls", "rust_analyzer", "jdtls" }
  for _, server in ipairs(servers) do
    local root_dir = vim.lsp.config[server].root_dir
    vim.lsp.config(server, {
      root_dir = function(bufnr, on_dir)
        -- 只为磁盘文件启动：虚拟缓冲区（diffview:// 等）没有 file URI，
        -- 未命名缓冲区在获得文件名前也无法建立文档标识。
        local name = vim.api.nvim_buf_get_name(bufnr)
        if name == "" or not vim.uri_from_bufnr(bufnr):match("^file:") then
          return
        end
        if type(root_dir) == "function" then
          root_dir(bufnr, on_dir)
        else
          -- 未指定根目录时仍由 Neovim 按 root_markers 查找。
          on_dir(root_dir)
        end
      end,
    })
  end
  vim.lsp.enable(servers)
end

return M
