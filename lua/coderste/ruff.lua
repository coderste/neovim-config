local M = {}

function M.root(source)
    local root = vim.fs.root(source, { "ruff.toml", ".ruff.toml", "pyproject.toml" })
    if not root then
        return
    end
    if vim.uv.fs_stat(vim.fs.joinpath(root, "ruff.toml")) or vim.uv.fs_stat(vim.fs.joinpath(root, ".ruff.toml")) then
        return root
    end
    local pyproject = vim.fs.joinpath(root, "pyproject.toml")
    if vim.fn.filereadable(pyproject) == 1 then
        for _, line in ipairs(vim.fn.readfile(pyproject)) do
            if line:match("^%s*%[tool%.ruff[%].]") then
                return root
            end
        end
    end
end

return M
