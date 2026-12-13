-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

local function tern_remote_clipboard()
  if vim.fn.has "mac" ~= 1 then return nil end
  local pbcopy = vim.fn.exepath "pbcopy"
  if not pbcopy:find "Tern/remote%-bin" then return nil end

  local cache
  local function copy(lines, regtype)
    cache = { lines, regtype }
    vim.system({ pbcopy }, { stdin = table.concat(lines, "\n") })
  end
  local function paste()
    if cache then return cache end
    return { vim.fn.getreg("0", 1, true), vim.fn.getregtype "0" }
  end

  return {
    name = "tern-remote-pbcopy",
    copy = { ["+"] = copy, ["*"] = copy },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 256, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = { virtual_text = true, virtual_lines = false }, -- diagnostic settings on startup
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- passed to `vim.filetype.add`
    filetypes = {
      -- see `:h vim.filetype.add` for usage
      extension = {
        foo = "fooscript",
        wxml = "html",
        wxss = "css",
        wxs = "js",
      },
      filename = {
        [".foorc"] = "fooscript",
      },
      pattern = {
        [".*/etc/foo/.*"] = "fooscript",
      },
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
        wrap = true, -- sets vim.opt.wrap
        showbreak = " ↳  ",
        laststatus = 3,
        winborder = "bold",
        guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175",
      },
      g = { -- vim.g.<key>
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
        editorconfig = true,
        python3_host_prog = "~/.pyglobal/.venv/bin/python3",
        clipboard = tern_remote_clipboard(),
      },
    },
    -- Mappings can be configured through AstroCore as well.
    -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
    mappings = {
      x = {
        ["gr"] = false,
        ["gra"] = false,
      },
      -- first key is the mode
      n = {
        -- second key is the lefthand side of the map

        -- navigate buffer tabs
        ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["gr"] = false,
        ["gra"] = false,
        ["grn"] = false,
        ["grr"] = false,
        ["gri"] = false,

        -- mappings seen under group name "Buffer"
        ["<Leader>bn"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["<Leader>bd"] = {
          function()
            require("astroui.status.heirline").buffer_picker(
              function(bufnr) require("astrocore.buffer").close(bufnr) end
            )
          end,
          desc = "Close buffer from tabline",
        },
        ["<Leader>e"] = false,
        ["<Leader>k"] = { ":Neotree toggle<cr>", silent = true, desc = "Toggle Explorer" },
        ["<Leader>lS"] = false,
        ["<Leader>mi"] = { ":MoltenInit<cr>", silent = true, desc = "Initialize the plugin" },
        ["<Leader>mr"] = { ":MoltenEvaluateOperator<cr>", silent = true, desc = "Run operator selection" },
        ["<Leader>md"] = { ":MoltenDelete<cr>", silent = true, desc = "Delete evaluate cell" },
        ["<Leader>ml"] = { ":MoltenEvaluateLine<cr>", silent = true, desc = "Evaluate line" },
        ["<Leader>mo"] = { ":noautocmd MoltenEnterOutput<cr>", silent = true, desc = "Show or enter output" },
        ["<Leader>mc"] = { ":MoltenReevaluateCell<cr>", silent = true, desc = "Re-evaluate cell" },
        ["<Leader>gg"] = { function() require("snacks").lazygit() end, silent = true, desc = "Lazygit" },
      },
      v = {
        ["<Leader>mr"] = { ":<C-u>MoltenEvaluateVisual<cr>gv", silent = true, desc = "Run visual selection" },
      },
      i = {
        ["<A-f>"] = { function() require("neocodeium").accept() end },
        ["<A-w>"] = { function() require("neocodeium").accept_word() end },
        ["<A-a>"] = { function() require("neocodeium").accept_line() end },
        ["<A-e>"] = { function() require("neocodeium").cycle_or_complete() end },
        ["<A-r>"] = { function() require("neocodeium").cycle_or_complete(-1) end },
        ["<A-c>"] = { function() require("neocodeium").clear() end },
      },
    },
  },
}
