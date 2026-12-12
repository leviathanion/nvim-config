local settings = {
  o = {
    termguicolors = true,
    completeopt = "menu,menuone,noselect,noinsert",
    -- jkhl移动时光标周围保留8行
    scrolloff = 8,
    sidescrolloff = 8,
    -- 缩进四个空格等于一个Tab
    tabstop = 4,
    softtabstop = 4,
    shiftround = true,
    -- >> <<移动的长度
    shiftwidth = 4,
    -- 空格代替tab
    expandtab = true,
    -- 新行对齐当前行
    autoindent = true,
    smartindent = true,
    -- 搜索大小写不敏感，除非包含大写
    ignorecase = true,
    smartcase = true,
    -- 搜索时不高亮
    hlsearch = false,
    -- 边输入边搜索
    incsearch = true,
    -- 命令行高度为 0：cmdline 由 noice 浮动窗口接管，省出一行空间；
    -- 有消息时 nvim 会临时自动扩展（代价：未开实验性 ui2 前仍可能遇 Press ENTER）
    cmdheight = 0,
    -- 鼠标支持
    mouse = "a",
    -- 禁止创建备份文件
    backup = false,
    writebackup = false,
    swapfile = false,
    -- updatetime
    updatetime = 300,
    -- 快捷键序列等待时间
    timeout = true,
    timeoutlen = 300,
    -- split窗口从下边和右边出来
    splitright = true,
    splitbelow = true,
    -- 不显示可见字符
    list = false,
    -- 补全最多显示10行
    pumheight = 10,
    -- 永远显示tabline
    showtabline = 2,
    -- 使用增强状态栏插件后不再需要vim的模式提示
    showmode = false,
    -- 出现错误时发出声音和闪烁
    errorbells = true,
    visualbell = true,
  },

  wo = {
    -- 使用绝对行号
    number = true,
    relativenumber = false,
    -- 默认手动创建和管理折叠
    foldmethod = "manual",
    -- 高亮所在行
    cursorline = true,
    -- 显示左侧图标指示列
    signcolumn = "yes",
    -- 右侧参考线，超过表示代码太长了，考虑换行
    colorcolumn = "80",
  },

  bo = {},
  disable_builtin_plugins = {
    netrw = 1,
    netrwPlugin = 1,
    netrwSettings = 1,
    netrwFileHandlers = 1,
    nvim_net_plugin = 1,
    nvim_dir_plugin = 1,
    nvim_zip_plugin = 1,
    tarPlugin = 1,
    getscript = 1,
    getscriptPlugin = 1,
    vimball = 1,
    vimballPlugin = 1,
    ["2html_plugin"] = 1,
  },
  global_options = {
    useMirror = false,
    mirrorURL = "https://hub.fgit.gq/",
  },
}

local function load_options()
  for prefix, options in pairs(settings) do
    if prefix ~= "disable_builtin_plugins" and prefix ~= "global_options" then
      for key, value in pairs(options) do
        vim[prefix][key] = value
      end
    else
      if prefix ~= "global_options" then
        for plugin, value in pairs(options) do
          vim.g["loaded_" .. plugin] = value
        end
      end
    end
  end
end

load_options()

return settings
