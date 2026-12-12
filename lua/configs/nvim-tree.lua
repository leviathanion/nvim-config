local M = {}

function M.config()
  local ok, nvim_tree = pcall(require, "nvim-tree")
  if not ok then
    vim.notify("没有找到 nvim-tree")
    return
  end

  nvim_tree.setup({
    -- 关闭 netrw 劫持后，仍需 disable_netrw 才会自动打开目录。
    disable_netrw = true,
    hijack_netrw = false,
    renderer = {
      group_empty = true,
    },
  })
end

return M
