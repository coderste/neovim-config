return {
    "stevearc/conform.nvim",
    opts = {
        formatters_by_ft = {
            php = { "pint" },
            python = { "ruff_format" },
            terraform = { "terraform_fmt" },
            typescript = { "prettier" },
            typescriptreact = { "prettier" },
            javascript = { "prettier" },
            javascriptreact = { "prettier" },
        },
        format_on_save = function(bufnr)
            local filetype = vim.bo[bufnr].filetype
            local lsp_format = (filetype == "php" or filetype == "python") and "never" or "fallback"
            return { timeout_ms = 2500, lsp_format = lsp_format }
        end,
        formatters = {
            pint = {
                cwd = function(_, ctx)
                    return vim.fs.root(ctx.filename, "composer.json")
                end,
                condition = function(_, ctx)
                    local root = vim.fs.root(ctx.filename, "composer.json")
                    return root and vim.fn.executable(vim.fs.joinpath(root, "vendor", "bin", "pint")) == 1
                end,
            },
            ruff_format = {
                condition = function(_, ctx)
                    return require("coderste.ruff").root(ctx.filename) ~= nil
                end,
            },
        },
    },
    keys = {
        {
            "<leader>fmt",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            desc = "Format file",
        },
    },
}
