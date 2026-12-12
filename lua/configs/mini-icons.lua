local M = {}

function M.config()
  local ok, icons = pcall(require, "mini.icons")
  if not ok then
    vim.notify("没有找到 mini.icons", vim.log.levels.ERROR)
    return
  end

  icons.setup()
end

return M
