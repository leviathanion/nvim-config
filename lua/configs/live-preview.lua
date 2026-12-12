local M = {}

function M.config()
  local ok, config = pcall(require, "livepreview.config")
  if not ok then
    vim.notify("没有找到 live-preview.nvim", vim.log.levels.ERROR)
    return
  end

  config.set({
    picker = "telescope",
  })
end

return M
