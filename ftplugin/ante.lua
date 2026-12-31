local dir = vim.fn.expand('%:p:h')
local manifest = vim.fs.find('ante.toml', { path = dir, upward = true, type = 'file' })[1]
local root_dir = manifest and vim.fs.dirname(manifest) or dir

vim.lsp.start({ name = 'ante-ls', cmd = {'ante-ls'}, root_dir = root_dir, })
