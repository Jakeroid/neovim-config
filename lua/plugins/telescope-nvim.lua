return {
    {
        "nvim-telescope/telescope.nvim",
        -- No tag newer than v0.2.2; pinned to master HEAD for the
        -- preview fix (file names were run through the shell).
        commit = "1e1bab730218eaf97fce743be3f56e51075928ac",
        -- previous working versions
        -- tag = "v0.2.2",
        -- tag = "v0.2.1",
        dependencies = {
            "nvim-lua/plenary.nvim",  -- Required by Telescope
            {
                "nvim-telescope/telescope-fzf-native.nvim",  -- FZF support
                build = "make",  -- Compiles the native FZF sorter
            },
            {
                "nvim-telescope/telescope-live-grep-args.nvim" ,
                -- No tag newer than v1.1.0; pinned to master HEAD for the
                -- vim.tbl_flatten deprecation fix (nvim 0.12+).
                -- previous: version = "^1.0.0",
                commit = "53e9df55b3651dd7cf77e172f1e8c9a17407acca",
            },
            "debugloop/telescope-undo.nvim",
        },
        cmd = "Telescope",
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
            { "<leader>fg", ":lua require('telescope').extensions.live_grep_args.live_grep_args()<CR>", desc = "Live grep" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find buffers" },
            { "<leader>fr", "<cmd>Telescope resume<cr>", desc = "Resume last search" },
            { "<leader>fo", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
            { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
            { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Show keymaps" },
            { "<leader>fc", "<cmd>Telescope commands<cr>", desc = "Find commands" },
            { "<leader>fn", "<cmd>Telescope find_files cwd=~/.config/nvim<cr>", desc = "Find Neovim config files" },
            { "<leader>fu", "<cmd>Telescope undo<cr>", desc = "Undo Plugin" },
        },
        config = function()
            local telescope = require("telescope")
            local lga_actions = require("telescope-live-grep-args.actions")
            telescope.setup {
                defaults = {
                    file_ignore_patterns = { "node_modules", ".git/", "dist/", "venv/" },
                    layout_config = {
                        width = 0.95,
                        height = 0.95,
                    },
                    mappings = {
                        -- at this point I decided to disabled them in "i"
                        -- i = {
                        --     ["<C-j>"] = "move_selection_next",
                        --     ["<C-k>"] = "move_selection_previous",
                        --     ["<C-q>"] = "send_selected_to_qflist",
                        -- },
                    },
                },
                extensions = {
                    fzf = {
                        fuzzy = true,  -- Enable fuzzy search
                        override_generic_sorter = true,  -- Replace default sorter
                        override_file_sorter = true,  -- Faster file sorting
                        case_mode = "smart_case",  -- Ignore case unless uppercase used
                    },
                    undo = {
                    },
                    live_grep_args = {
                        auto_quoting = true, -- enable/disable auto-quoting
                        -- define mappings, e.g.
                        mappings = { -- extend mappings
                            i = {
                                ["<C-k>"] = lga_actions.quote_prompt(),
                                ["<C-i>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
                                -- freeze the current list and start a fuzzy search in the frozen list
                                -- ["<C-y>"] = lga_actions.to_fuzzy_refine,
                            },
                        },
                        -- ... also accepts theme settings, for example:
                        -- theme = "dropdown", -- use dropdown theme
                        -- theme = { }, -- use own theme spec
                        -- layout_config = { mirror=true }, -- mirror preview pane
                    }
                },
            }
            telescope.load_extension("fzf")  
            telescope.load_extension("undo")
            telescope.load_extension("live_grep_args")
        end,
    }
}
