-- ┌─────────────────────────┐
-- │ Plugins outside of MINI │
-- └─────────────────────────┘
--
-- This file contains installation and configuration of plugins outside of MINI.
-- They significantly improve user experience in a way not yet possible with MINI.
-- These are mostly plugins that provide programming language specific behavior.
--
-- Use this file to install and configure other such plugins.

-- Make concise helpers for installing/adding plugins in two stages
local add = vim.pack.add
local now_if_args, later = Config.now_if_args, Config.later

-- Tree-sitter ================================================================

-- Tree-sitter is a tool for fast incremental parsing. It converts text into
-- a hierarchical structure (called tree) that can be used to implement advanced
-- and/or more precise actions: syntax highlighting, textobjects, indent, etc.
--
-- Tree-sitter support is built into Neovim (see `:h treesitter`). However, it
-- requires two extra pieces that don't come with Neovim directly:
-- - Language parsers: programs that convert text into trees. Some are built-in
--   (like for Lua), 'nvim-treesitter' provides many others.
--   NOTE: It requires third party software to build and install parsers.
--   See the link for more info in "Requirements" section of the MiniMax README.
-- - Query files: definitions of how to extract information from trees in
--   a useful manner (see `:h treesitter-query`). 'nvim-treesitter' also provides
--   these, while 'nvim-treesitter-textobjects' provides the ones for Neovim
--   textobjects (see `:h text-objects`, `:h MiniAi.gen_spec.treesitter()`).
--
-- Add these plugins now if file (and not 'mini.starter') is shown after startup.
--
-- Troubleshooting:
-- - Run `:checkhealth vim.treesitter nvim-treesitter` to see potential issues.
-- - In case of errors related to queries for Neovim bundled parsers (like `lua`,
--   `vimdoc`, `markdown`, etc.), manually install them via 'nvim-treesitter'
--   with `:TSInstall <language>`. Be sure to have necessary system dependencies
--   (see MiniMax README section for software requirements).
-- now_if_args(function()
--   -- Define hook to update tree-sitter parsers after plugin is updated
--   local ts_update = function()
--     vim.cmd("TSUpdate")
--   end
--   Config.on_packchanged("nvim-treesitter", { "update" }, ts_update, ":TSUpdate")
--
--   add({
--     "https://github.com/nvim-treesitter/nvim-treesitter",
--     "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
--   })
--   -- Define languages which will have parsers installed and auto enabled
--   -- After changing this, restart Neovim once to install necessary parsers. Wait
--   -- for the installation to finish before opening a file for added language(s).
--   local languages = {
--     -- These are already pre-installed with Neovim. Used as an example.
--     "lua",
--     "vimdoc",
--     "markdown",
--     -- Add here more languages with which you want to use tree-sitter
--     -- To see available languages:
--     -- - Execute `:=require('nvim-treesitter').get_available()`
--     -- - Visit 'SUPPORTED_LANGUAGES.md' file at
--     --   https://github.com/nvim-treesitter/nvim-treesitter/blob/main
--     "vim",
--     "query",
--     "json",
--     "yaml",
--     "printf",
--     "toml",
--     "markdown_inline",
--     "bash",
--     "go",
--     "gomod",
--     "gowork",
--     "gosum",
--     "python",
--     "regex",
--     "html",
--     "javascript",
--   }
--   local isnt_installed = function(lang)
--     return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0
--   end
--   local to_install = vim.tbl_filter(isnt_installed, languages)
--   if #to_install > 0 then
--     require("nvim-treesitter").install(to_install)
--   end
--
--   -- Enable tree-sitter after opening a file for a target language
--   local filetypes = {}
--   for _, lang in ipairs(languages) do
--     for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
--       table.insert(filetypes, ft)
--     end
--   end
--   local ts_start = function(ev)
--     vim.treesitter.start(ev.buf)
--   end
--   Config.new_autocmd("FileType", filetypes, ts_start, "Start tree-sitter")
-- end)
now_if_args(function()
  add({ "https://github.com/romus204/tree-sitter-manager.nvim" })
  -- Use the manager's bundled queries when old site query links are missing.
  local manager = vim.pack.get({ "tree-sitter-manager.nvim" }, { info = false })[1]
  vim.opt.runtimepath:append(manager.path .. "/runtime")
  require("tree-sitter-manager").setup({
    highlight = true, -- Includes Neovim 0.13's bundled diff parser
    -- Optional: custom paths
    -- parser_dir = vim.fn.stdpath("data") .. "/site/parser",
    -- query_dir = vim.fn.stdpath("data") .. "/site/queries",
  })
end)

-- Language servers ===========================================================

-- Language Server Protocol (LSP) is a set of conventions that power creation of
-- language specific tools. It requires two parts:
-- - Server - program that performs language specific computations.
-- - Client - program that asks server for computations and shows results.
--
-- Here Neovim itself is a client (see `:h vim.lsp`). Language servers need to
-- be installed separately based on your OS, CLI tools, and preferences.
-- See note about 'mason.nvim' at the bottom of the file.
--
-- Neovim's team collects commonly used configurations for most language servers
-- inside 'neovim/nvim-lspconfig' plugin.
--
-- Add it now if file (and not 'mini.starter') is shown after startup.
now_if_args(function()
  add({ "https://github.com/neovim/nvim-lspconfig" })

  -- Use `:h vim.lsp.enable()` to automatically enable language server based on
  -- the rules provided by 'nvim-lspconfig'.
  -- Use `:h vim.lsp.config()` or 'after/lsp/' directory to configure servers.
  -- Uncomment and tweak the following `vim.lsp.enable()` call to enable servers.
  vim.lsp.enable({
    "lua_ls",
    "gopls",
    "emmet_language_server",
    "vtsls",
    "basedpyright",
    "tailwindcss",
  })
end)

-- Formatting =================================================================

-- Programs dedicated to text formatting (a.k.a. formatters) are very useful.
-- Neovim has built-in tools for text formatting (see `:h gq` and `:h 'formatprg'`).
-- They can be used to configure external programs, but it might become tedious.
--
-- The 'stevearc/conform.nvim' plugin is a good and maintained solution for easier
-- formatting setup.
later(function()
  add({ "https://github.com/stevearc/conform.nvim" })

  -- See also:
  -- - `:h Conform`
  -- - `:h conform-options`
  -- - `:h conform-formatters`
  require("conform").setup({
    default_format_opts = {
      -- Allow formatting from LSP server if no dedicated formatter is available
      lsp_format = "fallback",
    },
    formatters_by_ft = {
      css = { "biome" },
      go = { "goimports", "gofumpt" },
      html = { "superhtml" },
      javascript = { "biome" },
      json = { "biome" },
      lua = { "stylua" },
      markdown = { "prettier" },
      python = { "ruff_organize_imports", "ruff_fix", "ruff_format" },
      toml = { "taplo" },
      xml = { "xmllint" },
      yaml = { "yq" },
    },
    format_on_save = {
      -- These options will be passed to conform.format()
      timeout_ms = 300,
      lsp_format = "fallback",
    },
  })
end)

-- Snippets ===================================================================

-- Although 'mini.snippets' provides functionality to manage snippet files, it
-- deliberately doesn't come with those.
--
-- The 'rafamadriz/friendly-snippets' is currently the largest collection of
-- snippet files. They are organized in 'snippets/' directory (mostly) per language.
-- 'mini.snippets' is designed to work with it as seamlessly as possible.
-- See `:h MiniSnippets.gen_loader.from_lang()`.
later(function()
  add({ "https://github.com/rafamadriz/friendly-snippets" })
end)

-- Others ===================================================================

-- 'mbbill/undotree' visualizes the undo history and makes it easy to browse and switch
-- between different undo branches.
-- now_if_args(function()
--   add({ "https://github.com/mbbill/undotree" })
--
--   vim.g.undotree_ShortIndicators = 1
--   vim.g.undotree_DiffAutoOpen = 0
--   vim.g.undotree_SetFocusWhenToggle = 1
-- end)
later(function()
  vim.cmd("packadd nvim.undotree")
  vim.keymap.set("n", "<leader>u", function()
    require("undotree").open({ command = "leftabove 40vnew" })
  end)
end)

-- 'obsidian-nvim/obsidian.nvim' built for people who love the concept of Obsidian:
-- a simple, markdown-based notes app, but love Neovim too much to stand typing
-- characters into anything else.
now_if_args(function()
  add({ "https://github.com/obsidian-nvim/obsidian.nvim" })
  local function get_current_datetime_string()
    return os.date("%Y-%m-%d %H:%M:%S") -- Example: 2025-10-14 10:30:00
  end
  require("obsidian").setup({
    legacy_commands = false,
    frontmatter = {
      enabled = true,
      func = function(note)
        local now = get_current_datetime_string()
        local out = { id = note.id, aliases = note.aliases, tags = note.tags }
        -- Preserve existing metadata fields first
        if note.metadata ~= nil and not vim.tbl_isempty(note.metadata) then
          for k, v in pairs(note.metadata) do
            out[k] = v
          end
        end
        -- Set 'created' only if it doesn't exist
        if out.created == nil then
          out.created = now
        end
        -- Always update 'updated'
        out.updated = now
        return out
      end,
      sort = { "id", "aliases", "tags", "created", "updated" },
    },
    notes_subdir = "notes",
    new_notes_location = "notes_subdir",
    note_id_func = function(title)
      local suffix = ""
      if title ~= nil then
        suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
      else
        for _ = 1, 4 do
          suffix = suffix .. string.char(math.random(65, 90))
        end
      end
      return tostring(os.time()) .. "-" .. suffix
    end,
    wiki_link_func = require("obsidian.builtin").wiki_link_path_only,
    workspaces = {
      { name = "swahpy", path = "~/workspace/vaults/swahpy" },
      -- {
      --   name = "no-vault",
      --   path = function()
      --     -- alternatively use the CWD:
      --     -- return assert(vim.fn.getcwd())
      --     return assert(vim.fs.dirname(vim.api.nvim_buf_get_name(0)))
      --   end,
      --   overrides = {
      --     notes_subdir = vim.NIL, -- have to use 'vim.NIL' instead of 'nil'
      --     new_notes_location = "current_dir",
      --     templates = {
      --       folder = vim.NIL,
      --     },
      --     disable_frontmatter = true,
      --   },
      -- },
    },
    daily_notes = {
      folder = "dailies",
      date_format = "%Y-%m-%d",
      alias_format = "%B %-d, %Y",
      workdays_only = false,
    },
    ui = {
      enable = false,
    },
    templates = {
      folder = "templates",
      date_format = "%Y-%m-%d",
      time_format = "%H:%M",
      substitutions = {},
    },
    checkbox = {
      order = { " ", "x" },
    },
  })
end)

-- 'MeanderingProgrammer/render-markdown.nvim' improves viewing Markdown files in Neovim
now_if_args(function()
  add({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" })
  require("render-markdown").setup({
    -- Pre configured settings that will attempt to mimic various target user experiences.
    -- User provided settings will take precedence.
    -- | obsidian | mimic Obsidian UI                                          |
    -- | lazy     | will attempt to stay up to date with LazyVim configuration |
    -- | none     | does nothing                                               |
    preset = "obsidian",
    -- Filetypes this plugin will run on.
    file_types = { "markdown", "codecompanion" },
    completions = { lsp = { enabled = true } },
  })
end)

-- 'zbirenbaum/copilot.lua' is the pure lua replacement for github/copilot.vim.
-- later(function()
--   add({ "https://github.com/zbirenbaum/copilot.lua" })
--   require("copilot").setup({
--     suggestion = {
--       auto_trigger = true,
--       keymap = {
--         accept = "<M-i>",
--       },
--     },
--   })
-- end)

-- 'github/copilot.vim' is a Vim/Neovim plugin for GitHub Copilot.
-- later(function()
--   add("github/copilot.vim")
-- end)

-- '': Minuet offers code completion as-you-type from popular LLMs including OpenAI, Gemini, Claude, Ollama, Llama.cpp, Codestral, and more.
-- later(function()
--   add({
--     "https://github.com/nvim-lua/plenary.nvim",
--     "https://github.com/milanglacier/minuet-ai.nvim",
--   })
--   require("minuet").setup({
--     provider = "gemini",
--     virtualtext = {
--       auto_trigger_ft = { "*" },
--       keymap = {
--         -- accept whole completion
--         accept = "<A-a>",
--         -- accept one line
--         accept_line = "<A-i>",
--         -- accept n lines (prompts for number)
--         -- e.g. "A-z 2 CR" will accept 2 lines
--         accept_n_lines = "<A-n>",
--         -- Cycle to prev completion item, or manually invoke completion
--         prev = "<A-[>",
--         -- Cycle to next completion item, or manually invoke completion
--         next = "<A-]>",
--         dismiss = "<A-e>",
--       },
--     },
--   })
-- end)

-- later(function()
--   add({ "https://github.com/coder/claudecode.nvim" })
--   require("claudecode").setup({
--     terminal_cmd = "claude --settings ~/.claude/settings.aicore.json",
--   })
-- end)

-- lspeek.nvim: A small Neovim plugin to preview LSP definitions and type definitions in a read-only
-- floating window.
now_if_args(function()
  add({ "https://github.com/r4ppz/lspeek.nvim" })
  require("lspeek").setup({
    window = {
      width = 70,
      height = 15,
      border = "single", -- double | rounded | solid | shadow
      -- Window-local options applied to the preview window.
      -- Each key-value pair is set via vim.api.nvim_set_option_value.
      win_opts = {
        -- Examples:
        -- signcolumn = "yes",
        -- number = true,
        -- relativenumber = true,
      },
    },
    -- Limits the number of stacked preview windows.
    stack_limit = 5,
    -- LSP can return multiple definitions
    -- (e.g., overloaded functions or multiple clients).
    -- false = open vim.ui.select to pick one (pairs well with a picker plugin).
    -- true  = skip the picker and preview the first result.
    select_first = false,
    -- Keymaps available inside the preview window.
    keymaps = {
      close = "q",
      split = "s",
      vsplit = "v",
      enter = "<CR>",
      tab = "t",
      prev = "[",
      next = "]",
    },
  })
end)

-- Honorable mentions =========================================================

-- 'mason-org/mason.nvim' (a.k.a. "Mason") is a great tool (package manager) for
-- installing external language servers, formatters, and linters. It provides
-- a unified interface for installing, updating, and deleting such programs.
--
-- The caveat is that these programs will be set up to be mostly used inside Neovim.
-- If you need them to work elsewhere, consider using other package managers.
--
-- You can use it like so:
now_if_args(function()
  add({ "https://github.com/mason-org/mason.nvim" })
  require("mason").setup()
end)

-- Beautiful, usable, well maintained color schemes outside of 'mini.nvim' and
-- have full support of its highlight groups. Use if you don't like 'minischeme'
-- enabled in 'plugin/30_mini.lua' or other suggested 'mini.hues' based ones.
Config.now(function()
  -- Install only those that you need
  add({
    -- "https://github.com/sainnhe/everforest",
    -- "https://github.com/Shatur/neovim-ayu",
    -- "https://github.com/ellisonleao/gruvbox.nvim",
    "https://github.com/oskarnurm/koda.nvim",
  })

  -- To override 'minischeme', uncomment only one color scheme.
  -- vim.cmd("color koda-moss")
end)
