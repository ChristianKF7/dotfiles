-- leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- LSP
  { "neovim/nvim-lspconfig" },

  -- Autocomplete
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },

  -- Telescope (fuzzy finder)
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      -- enable treesitter highlighting for all filetypes that have a parser
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },

  -- Debugging (like VSCode)
  { "mfussenegger/nvim-dap" },
  { "mfussenegger/nvim-dap-python" },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
  },

  -- File tree
  { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons" } },

  -- Colorscheme
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin-mocha")
    end,
  },

  -- Status line
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup()
    end,
  },

  -- Top buffer tabs
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("bufferline").setup()
    end,
  },

  -- Git signs in gutter
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },

  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({})
    end,
  },
})

local builtin = require("telescope.builtin")

vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
vim.keymap.set("n", "<leader>fg", builtin.live_grep, {})
vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
vim.keymap.set("n", "<leader><leader>", builtin.oldfiles, { desc = "Recent files" })


-- Rust: lint with clippy on save
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
    },
  },
})

vim.lsp.enable({ "ts_ls", "pyright", "clangd", "rust_analyzer" })

-- Rust: rustfmt on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.rs",
  callback = function(args)
    vim.lsp.buf.format({ bufnr = args.buf, name = "rust_analyzer", timeout_ms = 2000 })
  end,
})

-- C/C++: clang-format on save, only in projects with a .clang-format file
-- (so files elsewhere aren't reformatted to clangd's default style)
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.c", "*.h", "*.cc", "*.hh", "*.cpp", "*.hpp" },
  callback = function(args)
    if vim.fs.root(args.buf, ".clang-format") then
      vim.lsp.buf.format({ bufnr = args.buf, name = "clangd", timeout_ms = 2000 })
    end
  end,
})

-- LSP keymaps (VSCode-style navigation), set only in buffers with an active LSP client
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", builtin.lsp_definitions, opts)         -- F12
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gi", builtin.lsp_implementations, opts)
    vim.keymap.set("n", "gr", builtin.lsp_references, opts)          -- Shift+F12
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)                -- hover docs
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)      -- F2
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts) -- Ctrl+.
    vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, opts)
    vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, opts)
    vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, opts)
    vim.keymap.set("n", "<leader>ld", vim.diagnostic.open_float, opts)
  end,
})

local cmp = require("cmp")

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
  }, {
    { name = "buffer" },
  }),
})

require("nvim-tree").setup()

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"

-- nicer indentation defaults
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- C/C++: 2-space indent (matches CS144's Mozilla clang-format style)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
  end,
})

-- VS Code-ish explorer toggle
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>")

-- buffer navigation
vim.keymap.set("n", "<leader>bd", ":bdelete<CR>")
vim.keymap.set("n", "]b", ":bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "[b", ":bprev<CR>", { desc = "Previous buffer" })

-- Debugging (VSCode-style Run & Debug)
local dap = require("dap")
local dapui = require("dapui")

require("dap-python").setup(vim.fn.expand("~/.local/share/nvim-debugpy/bin/python"))

-- Rust: debug with the lldb-dap that ships with Xcode Command Line Tools
dap.adapters.lldb = {
  type = "executable",
  command = vim.fn.exepath("lldb-dap") ~= "" and vim.fn.exepath("lldb-dap")
    or "/Library/Developer/CommandLineTools/usr/bin/lldb-dap",
  name = "lldb",
}

-- build the project, then return the path of the binary to debug
local function cargo_build_binary()
  local out = vim.system(
    { "cargo", "build", "--message-format=json-render-diagnostics" },
    { text = true, cwd = vim.fs.root(0, "Cargo.toml") }
  ):wait()
  if out.code ~= 0 then
    vim.notify(out.stderr, vim.log.levels.ERROR)
    return dap.ABORT
  end
  local bins = {}
  for line in out.stdout:gmatch("[^\n]+") do
    local ok, msg = pcall(vim.json.decode, line)
    if ok and msg.reason == "compiler-artifact" and type(msg.executable) == "string" then
      table.insert(bins, msg.executable)
    end
  end
  if #bins == 0 then
    vim.notify("cargo build produced no binary to debug", vim.log.levels.WARN)
    return dap.ABORT
  end
  if #bins == 1 then
    return bins[1]
  end
  return require("dap.ui").pick_one(bins, "Binary: ", function(b)
    return vim.fs.basename(b)
  end) or dap.ABORT
end

dap.configurations.rust = {
  {
    name = "Build and debug",
    type = "lldb",
    request = "launch",
    program = cargo_build_binary,
    cwd = function()
      return vim.fs.root(0, "Cargo.toml")
    end,
    -- show String, Vec, etc. as values instead of raw structs
    initCommands = function()
      local sysroot = vim.trim(vim.fn.system({ "rustc", "--print", "sysroot" }))
      return { 'command script import "' .. sysroot .. '/lib/rustlib/etc/lldb_lookup.py"' }
    end,
  },
}

dapui.setup()

-- auto open/close the debug UI (variables, scopes, breakpoints, REPL, call stack)
dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Continue" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Debug: Continue" })
vim.keymap.set("n", "<leader>dt", dap.terminate, { desc = "Debug: Terminate" })
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Debug: Toggle UI" })
