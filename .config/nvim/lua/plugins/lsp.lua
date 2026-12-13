return {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
  },
  config = function()
    ---------------------------------------------------------------------------
    -- Completion
    ---------------------------------------------------------------------------
    local cmp = require("cmp")
    cmp.setup({
      snippet = {
        expand = function(args)
          vim.snippet.expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ["<C-Space>"] = cmp.mapping.complete(),
        ["<CR>"]      = cmp.mapping.confirm({ select = false }),
        ["<Tab>"]     = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          elseif vim.snippet.active({ direction = 1 }) then
            vim.snippet.jump(1)
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<S-Tab>"]   = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          elseif vim.snippet.active({ direction = -1 }) then
            vim.snippet.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
      }),
      sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "path" },
      }, {
        { name = "buffer" },
      }),
    })

    ---------------------------------------------------------------------------
    -- LSP defaults
    ---------------------------------------------------------------------------
    vim.lsp.config('*', {
      root_markers = { '.git' },
    })

    vim.diagnostic.config({
      virtual_text  = true,
      severity_sort = true,
      float         = {
        style  = 'minimal',
        border = 'rounded',
        source = 'if_many',
        header = '',
        prefix = '',
      },
      signs         = {
        text = {
          [vim.diagnostic.severity.ERROR] = '✘',
          [vim.diagnostic.severity.WARN]  = '▲',
          [vim.diagnostic.severity.HINT]  = '⚑',
          [vim.diagnostic.severity.INFO]  = '»',
        },
      },
    })

    -- Borders come from vim.o.winborder (options.lua); just cap the size here.
    local float_opts = { max_width = 80, max_height = 24 }

    local highlight_augroup = vim.api.nvim_create_augroup('my.lsp.highlight', { clear = true })
    local format_augroup    = vim.api.nvim_create_augroup('my.lsp.format', { clear = true })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('my.lsp', {}),
      callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
        local buf    = args.buf
        -- nowait: 0.12 ships global grr/grn/gra/... maps; without it `gr` waits timeoutlen
        local map    = function(mode, lhs, rhs)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, nowait = true })
        end

        map('n', 'K', function() vim.lsp.buf.hover(float_opts) end)
        map('n', 'gd', vim.lsp.buf.definition)
        map('n', 'gD', vim.lsp.buf.declaration)
        map('n', 'gi', vim.lsp.buf.implementation)
        map('n', 'go', vim.lsp.buf.type_definition)
        map('n', 'gr', vim.lsp.buf.references)
        map('n', 'gs', function() vim.lsp.buf.signature_help(float_opts) end)
        map('n', 'gl', vim.diagnostic.open_float)
        map('n', '<F2>', vim.lsp.buf.rename)
        map({ 'n', 'x' }, '<F3>', function() vim.lsp.buf.format({ async = true }) end)
        map('n', '<F4>', vim.lsp.buf.code_action)

        if client:supports_method('textDocument/documentHighlight') then
          -- clear first so re-attaching (:LspRestart, 2nd client) doesn't stack duplicates
          vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = buf })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })
        end

        local excluded_filetypes = { php = true, c = true, cpp = true }
        if not client:supports_method('textDocument/willSaveWaitUntil')
            and client:supports_method('textDocument/formatting')
            and not excluded_filetypes[vim.bo[buf].filetype]
        then
          vim.api.nvim_clear_autocmds({ group = format_augroup, buffer = buf })
          vim.api.nvim_create_autocmd('BufWritePre', {
            group = format_augroup,
            buffer = buf,
            callback = function()
              -- format with every attached formatter (not just the last one that attached)
              vim.lsp.buf.format({ bufnr = buf, timeout_ms = 1000 })
            end,
          })
        end
      end,
    })

    -- Drop this buffer's highlight/format autocmds when the client goes away
    vim.api.nvim_create_autocmd('LspDetach', {
      group = vim.api.nvim_create_augroup('my.lsp.detach', {}),
      callback = function(args)
        -- the detaching client is still listed here; only clean up when it's the last one
        if #vim.lsp.get_clients({ bufnr = args.buf }) > 1 then return end
        vim.lsp.buf.clear_references()
        vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = args.buf })
        vim.api.nvim_clear_autocmds({ group = format_augroup, buffer = args.buf })
      end,
    })

    ---------------------------------------------------------------------------
    -- Helpers
    ---------------------------------------------------------------------------
    -- NixOS has no /usr/include, so ask gcc where the system headers live and
    -- hand those paths to clangd as fallback flags (used when a project has no
    -- compile_commands.json).
    -- Computed lazily (first time clangd starts) and cached, so it doesn't
    -- shell out to gcc on every nvim startup.
    local gcc_flags_cache
    local function gcc_include_flags()
      if gcc_flags_cache then return gcc_flags_cache end
      local flags = {}
      if vim.fn.executable('gcc') == 1 then
        local out = vim.fn.systemlist({ 'sh', '-c', 'echo | gcc -E -Wp,-v -xc - 2>&1 >/dev/null' })
        local on = false
        for _, l in ipairs(out) do
          if l:match('^#include <%.%.%.>') then
            on = true
          elseif l:match('^End of search list') then
            on = false
          elseif on and not l:match('/lib/gcc/') then -- let clangd use its own builtin headers
            table.insert(flags, '-isystem')
            table.insert(flags, vim.trim(l))
          end
        end
      end
      -- X11 / freetype headers (installed system-wide in configuration.nix)
      vim.list_extend(flags, {
        '-I/run/current-system/sw/include',
        '-I/run/current-system/sw/include/freetype2',
      })
      gcc_flags_cache = flags
      return flags
    end

    ---------------------------------------------------------------------------
    -- Server configs
    ---------------------------------------------------------------------------
    local caps = require("cmp_nvim_lsp").default_capabilities()

    vim.lsp.config['luals'] = {
      cmd = { 'lua-language-server' },
      filetypes = { 'lua' },
      root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
      capabilities = caps,
      settings = {
        Lua = {
          runtime = { version = 'LuaJIT' },
          diagnostics = { globals = { 'vim' } },
          workspace = {
            checkThirdParty = false,
            -- just nvim's runtime; indexing every plugin made luals slow
            library = { vim.env.VIMRUNTIME },
          },
          telemetry = { enable = false },
        },
      },
    }

    vim.lsp.config['cssls'] = {
      cmd = { 'vscode-css-language-server', '--stdio' },
      filetypes = { 'css', 'scss', 'less' },
      root_markers = { 'package.json', '.git' },
      capabilities = caps,
      settings = {
        css = { validate = true },
        scss = { validate = true },
        less = { validate = true },
      },
    }

    vim.lsp.config['jsonls'] = {
      cmd = { 'vscode-json-language-server', '--stdio' },
      filetypes = { 'json', 'jsonc' },
      root_markers = { 'package.json', '.git', 'config.jsonc' },
      capabilities = caps,
    }

    vim.lsp.config['htmlls'] = {
      cmd = { 'vscode-html-language-server', '--stdio' },
      filetypes = { 'html' },
      root_markers = { 'package.json', '.git' },
      capabilities = caps,
      init_options = {
        provideFormatter = true,
      },
    }

    vim.lsp.config['phpls'] = {
      cmd = { 'intelephense', '--stdio' },
      filetypes = { 'php' },
      root_markers = { 'composer.json', '.git' },
      capabilities = caps,
      settings = {
        intelephense = {
          files = { maxSize = 5000000 }, -- default 5MB
        },
      },
    }

    vim.lsp.config['ts_ls'] = {
      cmd = { 'typescript-language-server', '--stdio' },
      filetypes = {
        'javascript', 'javascriptreact',
        'typescript', 'typescriptreact',
      },
      root_markers = { 'package.json', 'tsconfig.json', 'jsconfig.json', '.git' },
      capabilities = caps,
      settings = {
        completions = { completeFunctionCalls = true },
      },
    }

    vim.lsp.config['zls'] = {
      cmd = { 'zls' },
      filetypes = { 'zig', 'zir' },
      root_markers = { 'zls.json', 'build.zig', '.git' },
      capabilities = caps,
      settings = {
        zls = {
          enable_build_on_save = true,
          build_on_save_step = "install",
          warn_style = false,
          enable_snippets = true,
        },
      },
    }

    -- Nix: flake auto-eval is OFF, it makes nil evaluate all of nixpkgs and
    -- spam "evaluating file ..." into the terminal.
    vim.lsp.config['nil_ls'] = {
      cmd = { 'nil' },
      filetypes = { 'nix' },
      root_markers = { 'flake.nix', 'default.nix', '.git' },
      capabilities = caps,
      settings = {
        ['nil'] = {
          formatting = { command = { "alejandra" } },
          nix = {
            flake = {
              autoArchive = false,
              autoEvalInputs = false,
            },
          },
        },
      },
    }

    vim.lsp.config['rust_analyzer'] = {
      cmd = { 'rust-analyzer' },
      filetypes = { 'rust' },
      root_markers = { 'Cargo.toml', 'rust-project.json', '.git' },
      capabilities = caps,
      settings = {
        ['rust-analyzer'] = {
          cargo = { allFeatures = true },
          formatting = { command = { "rustfmt" } },
        },
      },
    }

    -- C / C++ via clangd
    vim.lsp.config['clangd'] = {
      cmd = {
        'clangd',
        '--background-index',
        '--query-driver=/nix/store/*-gcc-*/bin/gcc*,/nix/store/*-clang-*/bin/clang*,/run/current-system/sw/bin/cc*',
        -- '--clang-tidy',
        -- '--header-insertion=never',
        -- '--completion-style=detailed',
      },
      filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
      root_markers = { 'compile_commands.json', '.clangd', 'configure.ac', 'Makefile', '.git' },
      capabilities = caps,
      before_init = function(params)
        params.initializationOptions = params.initializationOptions or {}
        params.initializationOptions.fallbackFlags = gcc_include_flags()
      end,
    }

    vim.lsp.config['c3lsp'] = {
      cmd = { 'c3-lsp' },
      filetypes = { 'c3' },
      root_markers = { 'project.json', '.git' },
      capabilities = caps,
    }

    vim.lsp.config['serve_d'] = {
      cmd = { 'serve-d' },
      filetypes = { 'd' },
      root_markers = { 'dub.sdl', 'dub.json', '.git' },
      capabilities = caps,
    }

    vim.lsp.config['hls'] = {
      cmd = { 'haskell-language-server-wrapper', '--lsp' },
      filetypes = { 'haskell', 'lhaskell' },
      -- root_markers can't glob, so match *.cabal with a function
      root_dir = function(bufnr, on_dir)
        local names = { 'stack.yaml', 'cabal.project', 'package.yaml', 'hie.yaml' }
        on_dir(vim.fs.root(bufnr, function(name)
          return vim.list_contains(names, name) or name:match('%.cabal$') ~= nil
        end) or vim.fs.root(bufnr, '.git'))
      end,
      capabilities = caps,
      settings = {
        haskell = {
          formattingProvider = 'fourmolu',
          plugin = {
            semanticTokens = { globalOn = false },
          },
        },
      },
    }

    vim.lsp.config['gopls'] = {
      cmd = { 'gopls' },
      filetypes = { 'go', 'gomod', 'gowork' },
      root_markers = { 'go.mod', 'go.work', '.git' },
      capabilities = caps,
      settings = {
        gopls = {
          analyses = {
            unusedparams = false,
            ST1003 = false,
            ST1000 = false,
          },
          staticcheck = true,
        },
      },
    }

    vim.lsp.config['templ'] = {
      cmd = { 'templ', 'lsp' },
      filetypes = { 'templ' },
      root_markers = { 'go.mod', '.git' },
      capabilities = caps,
    }

    vim.filetype.add({
      extension = {
        h = 'c',
        c3 = 'c3',
        d = 'd',
        templ = 'templ',
      },
    })

    ---------------------------------------------------------------------------
    -- Enable servers
    ---------------------------------------------------------------------------
    vim.lsp.enable({
      'luals',
      'cssls',
      'jsonls',
      'htmlls',
      'phpls',
      'ts_ls',
      'zls',
      'nil_ls',
      'rust_analyzer',
      'clangd',
      'serve_d',
      'hls',
      'gopls',
      'templ',
      -- 'c3lsp', -- add back once c3-lsp is installed
    })
  end,
}
