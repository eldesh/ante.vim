local dir = vim.fn.expand('%:p:h')
local uv = vim.uv or vim.loop

local function project_root(start)
    local path = start
    while true do
        -- vim.fs.find may expand environment variables in the returned path.
        local manifest = uv.fs_stat(path .. '/ante.toml')
        if manifest and manifest.type == 'file' then
            return path
        end
        local parent = vim.fs.dirname(path)
        if not parent or parent == path then
            return start
        end
        path = parent
    end
end

vim.lsp.start({ name = 'ante-ls', cmd = {'ante-ls'}, root_dir = project_root(dir), })
