require("coderste.set")
require("coderste.remap")
require("coderste.lazy_init")

local augroup = vim.api.nvim_create_augroup
local Coderste = augroup('Coderste', {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})

vim.g.netrw_liststyle = 3    -- tree view
vim.g.netrw_browse_split = 4 -- open in previous window
vim.g.netrw_preview = 1     -- open a vertical split if netrw is the only window
vim.g.netrw_winsize = 25     -- 25% width

vim.g.netrw_list_hide = '\\.DS_Store$,\\.git/$'

local netrw_icons = vim.api.nvim_create_namespace("netrw-icons")
local netrw_icon_events = augroup("NetrwIcons", { clear = true })
local tree_indent = vim.regex([[^\%([|│] \)*]])

local function draw_netrw_icons(buf)
    if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].filetype ~= "netrw" then
        return
    end

    vim.api.nvim_buf_clear_namespace(buf, netrw_icons, 0, -1)
    local style = vim.b[buf].netrw_liststyle or vim.g.netrw_liststyle
    if style ~= 0 and style ~= 3 then
        return
    end

    local devicons = require("nvim-web-devicons")
    for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        local _, tree_width = tree_indent:match_str(line)
        local indent = style == 3 and tree_width or 0
        local name = line:sub(indent + 1)
        if name ~= "" and line:sub(1, 2) ~= '" ' then
            local icon, highlight
            if name:sub(-1) == "/" then
                icon, highlight = "", "Directory"
            else
                name = name:gsub("[*@]$", "")
                icon, highlight = devicons.get_icon(name, nil, { default = true })
            end
            vim.api.nvim_buf_set_extmark(buf, netrw_icons, row - 1, indent, {
                virt_text = {{ icon .. " ", highlight }},
                virt_text_pos = "inline",
            })
        end
    end
end

autocmd("FileType", {
    group = netrw_icon_events,
    pattern = "netrw",
    callback = function(event)
        -- Netrw can set the filetype before it finishes writing the listing.
        vim.schedule(function()
            draw_netrw_icons(event.buf)
        end)
    end,
})

autocmd({ "BufWinEnter", "TextChanged" }, {
    group = netrw_icon_events,
    callback = function(event)
        draw_netrw_icons(event.buf)
    end,
})

autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({
            higroup = 'IncSearch',
            timeout = 40
        })
    end
})

vim.filetype.add({
    filename = {
        ["compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["docker-compose.yml"] = "yaml.docker-compose",
    },
    pattern = {
        [".*/docker%-compose%.[^/]+%.ya?ml"] = "yaml.docker-compose",
        [".*/compose%.[^/]+%.ya?ml"] = "yaml.docker-compose",
    },
})

-- Refresh clean buffers after a terminal agent edits files on disk.
vim.opt.autoread = true
autocmd({ "FocusGained", "BufEnter" }, {
    group = Coderste,
    callback = vim.schedule_wrap(function()
        if vim.fn.getcmdwintype() == "" and vim.bo.buftype == "" then
            vim.cmd.checktime()
        end
    end),
})

autocmd('LspAttach', {
    group = Coderste,
    callback = function(e)
        local opts = {
            buffer = e.buf
        }
        vim.keymap.set("n", "gr", function()
            vim.lsp.buf.references()
        end, opts)
        vim.keymap.set("n", "gd", function()
            vim.lsp.buf.definition()
        end, opts)
        vim.keymap.set("n", "K", function()
            vim.lsp.buf.hover()
        end, opts)
        vim.keymap.set("n", "<leader>vws", function()
            vim.lsp.buf.workspace_symbol()
        end, opts)
        vim.keymap.set("n", "<leader>vd", function()
            vim.diagnostic.open_float()
        end, opts)
        vim.keymap.set("n", "<leader>ca", function()
            vim.lsp.buf.code_action()
        end, opts)
        vim.keymap.set("n", "<leader>vfr", function()
            vim.lsp.buf.references()
        end, opts)
        vim.keymap.set("n", "<leader>vrn", function()
            vim.lsp.buf.rename()
        end, opts)
        vim.keymap.set("i", "<C-h>", function()
            vim.lsp.buf.signature_help()
        end, opts)
        vim.keymap.set("n", "]d", function()
            vim.diagnostic.goto_next()
        end, opts)
        vim.keymap.set("n", "[d", function()
            vim.diagnostic.goto_prev()
        end, opts)
        vim.keymap.set('n', '<BS>', '<C-o>', {
            noremap = true,
            silent = true
        })
    end
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    callback = function()
        vim.api.nvim_buf_set_keymap(0, 'n', '<CR>', '<CR>:cclose<CR>', {
            noremap = true,
            silent = true
        })
    end
})

vim.api.nvim_create_user_command("CleanLogJson", function()
    -- Replace \n with actual newlines
    vim.cmd([[%s/\\n/\r/g]])
    -- Unescape quotes
    vim.cmd([[%s/\\"/"/g]])
    -- Fix missing colons between key/value pairs ("key" "value" → "key": "value")
    vim.cmd([[%s/" \+"/": "/g]])

    local jq_path = vim.fn.exepath("jq")
    if jq_path ~= "" then
        vim.cmd([[%!jq .]])
    else
        print("Note: jq not found, skipped pretty formatting.")
    end
end, {
    desc = "Clean and pretty-print escaped JSON log output"
})

vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25
