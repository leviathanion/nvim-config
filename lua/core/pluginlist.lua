local function configure(name)
  return function()
    require("configs." .. name).config()
  end
end

local pluginlist = {
  {
    "navarasu/onedark.nvim",
  },
  {
    "neovim/nvim-lspconfig",
    -- vim.lsp.enable() installs global FileType handlers; register them before
    -- any buffer event instead of relying on Lazy's event replay.
    lazy = false,
    dependencies = {
      { "mason-org/mason.nvim" },
      -- 在 LSP 初始化前注册补全能力和 Java 扩展。
      { "saghen/blink.cmp" },
      {
        "mfussenegger/nvim-jdtls",
        url = "https://codeberg.org/mfussenegger/nvim-jdtls.git",
      },
    },
    config = configure("nvim-lspconfig"),
  },

  {
    "dstein64/vim-startuptime",
    cmd = "StartupTime",
  },

  -- git
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = configure("gitsigns"),
  },

  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewFileHistory",
    },
    dependencies = {
      { "nvim-tree/nvim-web-devicons" },
    },
    config = configure("diffview"),
  },

  {
    "goolord/alpha-nvim",
    config = configure("alpha"),
  },

  -- 非功能依赖而是顺序保证：mason.setup() 必须先于 vim.lsp.enable() 运行，
  -- 将 ~/.local/share/nvim/mason/bin 前置到 PATH，server 二进制才能按名字解析；
  -- 因此它随 nvim-lspconfig（lazy=false）常驻加载，无需也不能懒加载。
  {
    "mason-org/mason.nvim",
    config = configure("mason"),
  },

  -- 快捷键展示
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    dependencies = {
      { "nvim-mini/mini.icons", config = configure("mini-icons") },
      { "nvim-tree/nvim-web-devicons" },
    },
    config = configure("which-key"),
  },

  -- Explicit notifications; ordinary messages stay in Neovim's native UI.
  {
    "rcarriga/nvim-notify",
    event = "VeryLazy",
    dependencies = {
      { "nvim-tree/nvim-web-devicons" },
    },
    config = configure("nvim-notify"),
  },

  -- bufferline
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = {
      { "nvim-tree/nvim-web-devicons" },
    },
    config = configure("bufferline"),
  },

  -- status line
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = {
      { "nvim-tree/nvim-web-devicons" },
      { "lewis6991/gitsigns.nvim" },
    },
    config = configure("lualine"),
  },

  -- file tree
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeFocus" },
    config = configure("nvim-tree"),
  },

  -- tagbar
  {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle" },
    config = configure("aerial"),
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
  },

  -- toggleterm
  {
    "akinsho/toggleterm.nvim",
    event = "VeryLazy",
    config = configure("toggleterm"),
  },

  -- treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    branch = "main",
    config = configure("nvim-treesitter"),
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter-context",
        config = configure("nvim-treesitter-context"),
      },
    },
  },

  -- file telescope
  {
    "nvim-telescope/telescope.nvim",
    cmd = { "Telescope" },
    dependencies = {
      { "nvim-lua/plenary.nvim" },
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      { "nvim-telescope/telescope-live-grep-args.nvim" },
    },
    config = configure("telescope"),
  },

  -- vim-sandwich
  {
    "machakann/vim-sandwich",
    event = { "BufReadPost", "BufNewFile" },
  },

  -- indent info
  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = configure("indent-blankline"),
  },

  --completion
  {
    "saghen/blink.cmp",
    version = "1.*",
    config = configure("blink-cmp"),
  },

  -- autopairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = configure("nvim-autopairs"),
  },

  -- docstring
  {
    "danymat/neogen",
    keys = require("configs.neogen").keys,
    config = configure("neogen"),
    dependencies = {
      { "nvim-treesitter/nvim-treesitter" },
    },
  },

  --linter
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = configure("nvim-lint"),
  },

  --formater
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    config = configure("conform"),
  },

  {
    "brianhuster/live-preview.nvim",
    cmd = { "LivePreview" },
    config = configure("live-preview"),
  },
}
return pluginlist
