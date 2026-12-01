local function python_interpreter(root)
    if root then
        for _, env_dir in ipairs({ ".venv", "venv" }) do
            local interpreter = vim.fs.joinpath(root, env_dir, "bin", "python")
            if vim.fn.executable(interpreter) == 1 then
                return interpreter
            end
        end
    end
end

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "mason-org/mason.nvim", "mason-org/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-buffer", "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline", "hrsh7th/nvim-cmp", "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip", "j-hui/fidget.nvim",
    },

    config = function()
        local cmp = require("cmp")
        require("fidget").setup({})
        require("mason").setup()
        vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

        local has_secrets, secrets = pcall(require, "coderste.secrets")
        vim.lsp.config("intelephense", {
            root_markers = { "composer.json", ".git" },
            init_options = { licenceKey = has_secrets and secrets.intelephense_license_key or nil },
        })

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    diagnostics = { globals = { "bit", "vim", "it", "describe", "before_each", "after_each" } },
                },
            },
        })

        vim.lsp.config("pyright", {
            root_markers = {
                { "pyrightconfig.json", "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", "uv.lock" },
                ".git",
            },
            before_init = function(_, config)
                local interpreter = python_interpreter(config.root_dir)
                if interpreter then
                    config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
                        python = { pythonPath = interpreter },
                    })
                end
            end,
        })

        local ruff_root = require("coderste.ruff").root
        vim.lsp.config("ruff", {
            root_dir = function(bufnr, on_dir)
                local root = ruff_root(bufnr)
                if root then
                    on_dir(root)
                end
            end,
        })
        if vim.fn.executable("ruff") == 1 then
            vim.lsp.enable("ruff")
        end

        local data = vim.fn.stdpath("data")
        local vue_tools = vim.fs.joinpath(data, "vue-language-tools", "node_modules")
        local vue_command = vim.fs.joinpath(vue_tools, ".bin", "vue-language-server")
        if vim.fn.executable(vue_command) == 1 then
            vim.lsp.config("ts_ls", {
                filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
                init_options = {
                    plugins = {
                        {
                            name = "@vue/typescript-plugin",
                            location = vim.fs.joinpath(vue_tools, "@vue", "language-server"),
                            languages = { "vue" },
                        },
                    },
                },
            })
            vim.lsp.config("vue_ls", { cmd = { vue_command, "--stdio" } })
            vim.lsp.enable("vue_ls")
        end

        local laravel_command = vim.fn.exepath("laravel-lsp")
        if laravel_command == "" then
            laravel_command = vim.fs.joinpath(data, "laravel-lsp", "vendor", "bin", "laravel-lsp")
        end
        if vim.fn.executable(laravel_command) == 1 then
            vim.lsp.config("laravel_lsp", {
                cmd = function(dispatchers, config)
                    return vim.lsp.rpc.start({ laravel_command }, dispatchers, { cwd = config.root_dir })
                end,
                filetypes = { "php", "blade" },
                workspace_required = true,
                root_markers = { "artisan" },
                init_options = { pestGenerateDocBlocks = false },
            })
            vim.lsp.enable("laravel_lsp")
        end

        local servers = {
            "intelephense", "pyright", "ts_ls", "eslint", "tailwindcss", "yamlls", "docker_language_server",
            "gopls", "rust_analyzer", "terraformls", "lua_ls", "marksman",
        }
        require("mason-lspconfig").setup({
            ensure_installed = servers,
            automatic_enable = servers,
        })

        local cmp_select = {
            behavior = cmp.SelectBehavior.Select
        }

        cmp.setup({
            snippet = {
                expand = function(args)
                    vim.snippet.expand(args.body)
                end
            },
            mapping = cmp.mapping.preset.insert({
                ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
                ["<C-Space>"] = cmp.mapping.complete(),
                ['<C-e>'] = cmp.mapping.abort(),
                ['<CR>'] = cmp.mapping.confirm({
                    select = true
                }),
                ['<Tab>'] = cmp.mapping(function(fallback)
                    if cmp.visible() then
                        cmp.select_next_item()
                    else
                        fallback()
                    end
                end, { 'i', 's' }),
                ['<S-Tab>'] = cmp.mapping(function(fallback)
                    if cmp.visible() then
                        cmp.select_prev_item()
                    else
                        fallback()
                    end
                end, { 'i', 's' })
            }),
            sources = cmp.config.sources({ {
                name = 'nvim_lsp'
            } })
        })

        vim.diagnostic.config({
            -- update_in_insert = true,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = ""
            }
        })
    end
}
