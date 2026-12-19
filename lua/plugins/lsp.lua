return {
    {
        "neovim/nvim-lspconfig",
        tag = "v2.13.0",
        -- previously working versions
        -- tag = "v2.5.0",
        -- commit = "69d2876c0d40e8714b3a56a02eb16fab3409e960",
        dependencies = { "hrsh7th/cmp-nvim-lsp" },
        config = function()
            -- nvim-lspconfig only provides the base server configs (lsp/*.lua);
            -- servers are configured with the built-in vim.lsp.config / vim.lsp.enable API.

            -- Check if cmp-nvim-lsp is available to get capabilities
            local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
            local capabilities = cmp_lsp_ok and cmp_nvim_lsp.default_capabilities() or {}

            -- Go to another diagnostic and show its details in float
            local function jump_diagnostic(count)
                vim.diagnostic.jump({
                    count = count,
                    on_jump = function(_, bufnr)
                        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
                    end,
                })
            end

            -- Define a common on_attach function to avoid repetition
            local function common_on_attach(client, bufnr)
                -- Standard LSP keymaps (add more as needed)
                local opts = { noremap=true, silent=true, buffer=bufnr }
                vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
                vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
                vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
                vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
                vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts) -- Use Ctrl-k for signature help
                vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, opts)
                vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, opts)
                vim.keymap.set('n', '<leader>wl', function()
                    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
                end, opts)
                vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
                vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
                vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
                -- vim.keymap.set('n', '<leader>f', function() vim.lsp.buf.format { async = true } end, opts) -- Formatting handled differently below or by none-ls

                -- Diagnostic keymaps
                vim.keymap.set('n', '[d', function() jump_diagnostic(-1) end, opts) -- Go to previous diagnostic
                vim.keymap.set('n', ']d', function() jump_diagnostic(1) end, opts) -- Go to next diagnostic
                vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts) -- Show diagnostic details in float
                vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts) -- Add diagnostics to location list
            end

            -- Servers configured in this file (other clients, e.g. null-ls, are left alone)
            local managed_servers = { phpactor = true, pyright = true }

            -- Use LspAttach instead of a per-server on_attach, so nvim-lspconfig's
            -- default on_attach (e.g. :LspPyrightOrganizeImports) is kept.
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
                callback = function(args)
                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    if not client or not managed_servers[client.name] then
                        return
                    end

                    common_on_attach(client, args.buf)

                    -- Python: formatting is handled by none-ls (black/isort), not pyright
                    if client.name == "pyright" then
                        client.server_capabilities.documentFormattingProvider = false
                    end
                end,
            })

            -- --- PHP LSP Setup ---
            -- Check if the 'phpactor' executable exists before setting up the server
            if vim.fn.executable("phpactor") == 1 then
                vim.lsp.config("phpactor", {
                    cmd = { "phpactor", "language-server" },
                    filetypes = { "php" },
                    root_markers = { "composer.json", ".git" },
                    capabilities = capabilities,
                })
                vim.lsp.enable("phpactor")
            else
                -- Notify user if phpactor is missing
                vim.notify("LSP: 'phpactor' executable not found. PHP LSP support disabled.", vim.log.levels.WARN)
            end

            -- --- Python LSP Setup ---
            -- Check if the 'pyright-langserver' executable exists and is not disabled
            local disabled_py = vim.g.disabled_tools or {}
            if vim.fn.executable("pyright-langserver") == 1 and not vim.tbl_contains(disabled_py, "pyright") then
                vim.lsp.config("pyright", {
                    filetypes = { "python" },
                    root_markers = { ".git", "pyproject.toml", "setup.py" },
                    capabilities = capabilities,
                    settings = {
                        python = {
                            analysis = {
                                autoSearchPaths = true,
                                diagnosticMode = "workspace",
                                useLibraryCodeForTypes = true,
                            }
                        }
                    }
                })
                vim.lsp.enable("pyright")
            elseif not vim.tbl_contains(disabled_py, "pyright") then
                -- Notify user if pyright-langserver is missing
                vim.notify("LSP: 'pyright-langserver' executable not found. Python LSP support disabled.", vim.log.levels.WARN)
            end

        end,
    },
}
