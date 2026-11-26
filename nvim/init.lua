vim.opt.number = true
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)


-- plugins
require("lazy").setup({

  -- LSP CONFIG
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Basic LSP keymaps (optional, but recommended)
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local bufnr = args.buf
          local opts = { buffer = bufnr }
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
        end,
      })

      -- Enable Python language server (pyright)
      -- You also have C/C++ and Lua configured in treesitter, and can similarly add clangd, lua_ls, etc.
      vim.lsp.config('pyright', {})
      vim.lsp.enable('pyright')
    end,
  },



  {
  "williamboman/mason.nvim",
  config = function()
    require("mason").setup()
  end,
  },
  {
  "williamboman/mason-lspconfig.nvim",
  dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
  config = function()
    require("mason-lspconfig").setup({
      ensure_installed = { "pyright" },
    })
  end,
  },


  -- LSP SIGNATURE HINT
  {
  "ray-x/lsp_signature.nvim",
  event = "InsertEnter",
  opts = {
    bind = true, -- Must be true, otherwise border configuration won't take effect
    handler_opts = {
      border = "rounded",
    },
    hint_enable = false, -- Some terminals may crash, disable it for stability
    hi_parameter = "Search", -- Highlight color for current parameter
  },
  config = function(_, opts)
    require("lsp_signature").setup(opts)
  end,
  },




  {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp", -- LSP completion source
    "hrsh7th/cmp-buffer",   -- Buffer word completion source
    "hrsh7th/cmp-path",     -- Path completion source
  },
  config = function()
    local cmp = require("cmp")
    cmp.setup({
      window = {
      -- Popup menu uses rounded border
      completion = cmp.config.window.bordered({ 
	border = "rounded",
	winhighlight = "Normal:CmpNormal"
      }),
      -- Documentation window also uses rounded border
      documentation = cmp.config.window.bordered({ border = "rounded" }),
    },
    sources = {
      { name = "nvim_lsp" },
      { name = "buffer" },
      { name = "path" },
      },
    mapping = cmp.mapping.preset.insert({
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<CR>"] = cmp.mapping.confirm({ select = true }),
      }),
    })
  end,
  },



  -- FILE TREE
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        view = { width = 35 },
        -- Optional: Add these for better experience
        git = { enable = true },
        diagnostics = { enable = true },
      })
      vim.keymap.set("n", "<C-n>", ":NvimTreeToggle<CR>")
      vim.keymap.set("n", "<A-e>", ":NvimTreeToggle<CR>", { silent = true })
    end,
  },

  -- INDENT GUIDES
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    config = function()
      require("ibl").setup({
        indent = { char = "│" },
        -- Optional: Show scope (current indent context)
        scope = { enabled = true },
      })
    end,
  },

  -- THEME (good as is)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
	require("catppuccin").setup({
	  flavour = "mocha",
	  transparent_background = true,
	  integrations = {
		  lualine = true,
	  },
	})
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- LUALINE (good as is)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = { theme = "catppuccin" }
      })
    end,
  },

  -- BUFFERLINE (good as is)
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("bufferline").setup()
    end,
  },

  -- TELESCOPE (good as is - fixed version)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({})
      local builtin = require("telescope.builtin")

      vim.keymap.set("n", "<leader>ff", builtin.find_files)
      vim.keymap.set("n", "<leader>fg", builtin.live_grep)
      vim.keymap.set("n", "<leader>fb", builtin.buffers)
      vim.keymap.set("n", "<leader>fh", builtin.help_tags)
    end,
  },

  -- TREESITTER (good as is)
{
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  lazy = false,
  config = function()
    vim.treesitter.language.setup = {}
    require("nvim-treesitter").setup({
      ensure_installed = { "lua", "bash", "python", "c", "cpp", "json" },
      highlight = { enable = true },
      indent = { enable = true },
    })
  end,
},
  -- GITSIGNS (good as is)
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },

  -- AUTOPAIRS (good as is)
  {
    "windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup({
        check_ts = true,
      })
    end,
  },

  -- COMMENT.NVIM (good as is)
  {
    "numToStr/Comment.nvim",
    config = function()
      require("Comment").setup()
    end,
  },
})
-- in init.lua
vim.api.nvim_set_hl(0, "CmpNormal", { bg = "#181825" })
vim.g.python3_host_prog = '/usr/bin/python3'
vim.g.mapleader = ' '
vim.keymap.set('n', '<leader>r', ':w<CR>:terminal python %<CR>' , { desc = 'Save and run Python' })
-- :! python3 %<CR>'
