-- Run from the repository root: nvim --headless -u NONE -l tests/project-root.lua
local tmp = vim.fn.tempname()
local function write(path)
    vim.fn.mkdir(vim.fs.dirname(path), 'p')
    vim.fn.writefile({}, path)
end

local function test()
    local cwd = tmp .. '/unrelated'
    vim.fn.mkdir(cwd, 'p')
    vim.opt.runtimepath:prepend(vim.fn.getcwd())
    vim.cmd('filetype plugin on')
    vim.cmd('runtime plugin/filetype.lua')
    vim.cmd.cd(cwd)

    local config
    vim.lsp.start = function(opts)
        config = opts
    end

    local function check(file, expected_root)
        config = nil
        write(file)
        vim.cmd.edit(vim.fn.fnameescape(file))
        assert(vim.bo.filetype == 'ante', file)
        assert(config, 'ante-ls not started for ' .. file)
        assert(config.cmd[1] == 'ante-ls')
        assert(config.name == 'ante-ls')
        assert(config.root_dir == expected_root,
            ('expected %s, got %s'):format(expected_root, config.root_dir))
    end

    local outer = tmp .. '/outer'
    local inner = outer .. '/nested'
    local other = tmp .. '/other project'
    local loose = tmp .. '/loose'
    write(outer .. '/ante.toml')
    write(inner .. '/ante.toml')
    write(other .. '/ante.toml')

    check(outer .. '/src/main.an', outer)
    check(inner .. '/src/deep/file.an', inner)
    check(other .. '/src/main.an', other)
    check(loose .. '/standalone.an', loose)

    local non_marker = outer .. '/directory-marker'
    vim.fn.mkdir(non_marker .. '/ante.toml', 'p')
    check(non_marker .. '/src/main.an', outer)

    vim.env.ANTE_ROOT_CASE = 'expanded'
    local literal = tmp .. '/project-$ANTE_ROOT_CASE'
    write(literal .. '/ante.toml')
    check(literal .. '/src/main.an', literal)
end

local original_cwd = vim.fn.getcwd()
local ok, err = pcall(test)
vim.cmd.cd(original_cwd)
vim.fn.delete(tmp, 'rf')
if not ok then
    error(err)
end
print('Project root tests passed')
