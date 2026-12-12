local M = {}

-- Lazy 加载后会重放触发键，只有初始化成功才调用生成器。
local generate

M.keys = {
  {
    "<leader>cd",
    function()
      if generate then
        generate()
      end
    end,
    desc = "generate docstring",
  },
}

function M.config()
  local ok, neogen = pcall(require, "neogen")
  if not ok then
    generate = nil
    -- Lazy 的表达式映射受 textlock 限制，等按键处理结束再打开通知窗口。
    vim.schedule(function()
      vim.notify("没有找到 neogen", vim.log.levels.ERROR)
    end)
    return
  end

  neogen.setup({ snippet_engine = "nvim" })
  generate = neogen.generate
end

return M
