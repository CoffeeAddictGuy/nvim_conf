vim.pack.add({

  { src = "https://github.com/nvim-lua/plenary.nvim" },
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },

  { src = "https://github.com/nvim-treesitter/nvim-treesitter",  build = ":TSUpdate" },

  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/williamboman/mason.nvim" },
  { src = "https://github.com/williamboman/mason-lspconfig.nvim" },
  { src = "https://github.com/hrsh7th/nvim-cmp" },
  { src = "https://github.com/hrsh7th/cmp-nvim-lsp" },

  { src = "https://github.com/L3MON4D3/LuaSnip" },
  { src = "https://github.com/saadparwaiz1/cmp_luasnip" },

  { src = "https://github.com/windwp/nvim-autopairs" },

  { src = "https://github.com/folke/zen-mode.nvim" },

  { src = "https://github.com/nvim-telescope/telescope.nvim",    dependencies = { "nvim-lua/plenary.nvim" } },

  { src = "https://github.com/goolord/alpha-nvim" },

  { src = "https://github.com/romgrk/barbar.nvim" },

  { src = "https://github.com/OXY2DEV/markview.nvim" }
})

--Treesitter
require("nvim-treesitter.configs").setup({
  ensure_installed = { "c", "cpp", "python", "rust", "lua", "bash", "markdown" },
  highlight = { enable = true },
  indent = { enable = true },
})

--Autopairs
require("nvim-autopairs").setup({
  check_ts = true,
  fast_wrap = {},
})

--Mason and LSP
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "clangd", "pyright", "rust_analyzer", "lua_ls", "bashls" },
})

local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<C-e>'] = cmp.mapping.abort(),
    ['<CR>'] = cmp.mapping.confirm({ select = true }),
    ['<Tab>'] = cmp.mapping.select_next_item(),
    ['<S-Tab>'] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
  }, {
    { name = 'buffer' },
  })
})


local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config.clangd = {
  cmd = { "clangd", "--background-index", "--clang-tidy" },
  capabilities = capabilities,
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_dir = vim.fs.dirname(vim.fs.find({
    "compile_commands.json", ".git"
  }, { upward = true })[1]),
  on_attach = on_attach,
}

vim.lsp.config.pyright = {
  cmd = { "pyright-langserver", "--stdio" },
  capabilities = capabilities,
  filetypes = { "python" },
  on_attach = on_attach,
}

vim.lsp.config.lua_ls = {
  cmd = { "lua-language-server" },
  capabilities = capabilities,
  filetypes = { "lua" },
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
    },
  },
  on_attach = on_attach,
}

vim.lsp.config.bashls = {
  cmd = { "bash-language-server", "start" },
  capabilities = capabilities,
  filetypes = { "sh", "bash" },
  on_attach = on_attach,
}

vim.lsp.config.rust_analyzer = {
  cmd = { "rust-analyzer" },
  capabilities = capabilities,
  filetypes = { "rust" },
  on_attach = on_attach,
}

vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    local config = vim.lsp.config[event.match]
    if config then
      vim.lsp.start(config, { bufnr = event.buf })
    end
  end,
})

vim.diagnostic.config({
  underline = true,         -- подчёркивать ошибочные места
  virtual_text = false,     -- не спамить inline-текстом
  signs = true,             -- иконки слева (E, W и т.д.)
  update_in_insert = false, -- не обновлять во время набора
})

-- Автоматически показывать ошибку, если она есть на строке
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    local diagnostics = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
    if #diagnostics == 0 then
      return
    end

    -- Проверяем приоритет: ошибка -> предупреждение -> всё остальное
    local show = false
    for _, d in ipairs(diagnostics) do
      if d.severity == vim.diagnostic.severity.ERROR then
        show = true
        break
      elseif d.severity == vim.diagnostic.severity.WARN then
        show = true
      end
    end

    if show then
      vim.diagnostic.open_float(nil, {
        focusable = false,
        close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
        scope = "line",
        border = "rounded",
        prefix = "",
      })
    end
  end,
})

-- Настройка completion
vim.cmd [[set completeopt+=menuone,noselect,popup]]
--Telescope
require("telescope").setup {
  defaults = {
    file_ignore_patterns = { "node_modules", ".git/" },
  }
}


require("barbar").setup({
  animation = true,
  tabpages = true,
  clickable = true,
  focus_on_close = 'left',

  icons = {
    -- Configure the base icons on the bufferline.
    -- Valid options to display the buffer index and -number are `true`, 'superscript' and 'subscript'
    buffer_index = false,
    buffer_number = false,
    button = '',
    -- Enables / disables diagnostic symbols
    diagnostics = {
      [vim.diagnostic.severity.ERROR] = { enabled = true, icon = 'ﬀ' },
      [vim.diagnostic.severity.WARN] = { enabled = false },
      [vim.diagnostic.severity.INFO] = { enabled = false },
      [vim.diagnostic.severity.HINT] = { enabled = true },
    },
    gitsigns = {
      added = { enabled = true, icon = '+' },
      changed = { enabled = true, icon = '~' },
      deleted = { enabled = true, icon = '-' },
    },
    filetype = {
      -- Sets the icon's highlight group.
      -- If false, will use nvim-web-devicons colors
      custom_colors = false,

      -- Requires `nvim-web-devicons` if `true`
      enabled = true,
    },
    separator = { left = '▎', right = '' },

    -- If true, add an additional separator at the end of the buffer list
    separator_at_end = true,

    -- Configure the icons on the bufferline when modified or pinned.
    -- Supports all the base icon options.
    modified = { button = '●' },
    pinned = { button = '', filename = true },

    -- Use a preconfigured buffer appearance— can be 'default', 'powerline', or 'slanted'
    preset = 'default',

    -- Configure the icons on the bufferline based on the visibility of a buffer.
    -- Supports all the base icon options, plus `modified` and `pinned`.
    alternate = { filetype = { enabled = false } },
    current = { buffer_index = true },
    inactive = { button = '×' },
    visible = { modified = { buffer_number = false } },
  },

  insert_at_end = false,
  insert_at_start = false,

  -- Sets the maximum padding width with which to surround each tab
  maximum_padding = 1,

  -- Sets the minimum padding width with which to surround each tab
  minimum_padding = 1,

  -- Sets the maximum buffer name length.
  maximum_length = 30,

  -- Sets the minimum buffer name length.
  minimum_length = 0,

  -- If set, the letters for each buffer in buffer-pick mode will be
  -- assigned based on their name. Otherwise or in case all letters are
  -- already assigned, the behavior is to assign letters in order of
  -- usability (see order below)
  semantic_letters = true,

  -- Set the filetypes which barbar will offset itself for
  sidebar_filetypes = {
    -- Use the default values: {event = 'BufWinLeave', text = '', align = 'left'}
    NvimTree = true,
    -- Or, specify the text used for the offset:
    undotree = {
      text = 'undotree',
      align = 'center', -- *optionally* specify an alignment (either 'left', 'center', or 'right')
    },
    -- Or, specify the event which the sidebar executes when leaving:
    ['neo-tree'] = { event = 'BufWipeout' },
    -- Or, specify all three
    Outline = { event = 'BufWinLeave', text = 'symbols-outline', align = 'right' },
  },

  -- New buffer letters are assigned in this order. This order is
  -- optimal for the qwerty keyboard layout but might need adjustment
  -- for other layouts.
  letters = 'asdfjkl;ghnmxcvbziowerutyqpASDFJKLGHNMXCVBZIOWERUTYQP',

  -- Sets the name of unnamed buffers. By default format is "[Buffer X]"
  -- where X is the buffer number. But only a static string is accepted here.
  no_name_title = nil,

  -- sorting options
  sort = {
    -- tells barbar to ignore case differences while sorting buffers
    ignore_case = true,
  },

})


local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")
dashboard.section.header.val = {
  "      /\\    ❄️",
  "     /  \\   ❄️",
  "    / 🏠  \\",
  "   /        \\",
  "  /__________\\",
  "  |  _   _  |",
  "  | | | | | |",
  "  | |_| |_| |",
  "  |_________|",
  "     |    |",
  "  ❄️  |    |  ❄️",
}
dashboard.section.buttons.val = {
  dashboard.button("e", "  New file", ":ene <BAR> startinsert <CR>"),
  dashboard.button("f", "  Find file", ":Telescope find_files<CR>"),
  dashboard.button("r", "  Recent files", ":Telescope oldfiles<CR>"),
  dashboard.button("q", "  Quit", ":qa<CR>"),
}
dashboard.config.opts.noautocmd = true
alpha.setup(dashboard.config)
