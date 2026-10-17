-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Return to last edit position when opening files
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Return to last edit position when opening files',
  group = vim.api.nvim_create_augroup('last_edit_position', { clear = true }),
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- -- Set spell checking for text files
-- vim.api.nvim_create_autocmd('FileType', {
--   desc = 'Settings for text file types',
--   group = vim.api.nvim_create_augroup('text_file_settings', { clear = true }),
--   pattern = { 'markdown', 'text', 'tex', 'gitcommit' },
--   callback = function()
--     vim.opt_local.spell = true
--   end,
-- })

-- trailing whitespace remove in whole file
vim.keymap.set('n', '<Leader>wns', function()
  vim.cmd [[%s/\s\+$//e]]
end, { desc = 'Trim trailing whitespace' })

vim.cmd [[autocmd BufRead,BufNewFile *.sd7 set filetype=seed7]]

local autosave_enabled = false
local function autosave()
  if autosave_enabled and vim.bo.modified and vim.bo.buftype == "" then
    vim.cmd("silent! write")
  end
end

local group = vim.api.nvim_create_augroup("AutoSaveGroup", { clear = true })
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
  group = group,
  pattern = "*",
  nested = true,
  callback = autosave,
})
local function toggle_autosave()
  autosave_enabled = not autosave_enabled
  print("Auto-save " .. (autosave_enabled and "ENABLED" or "DISABLED"))
end

vim.api.nvim_create_user_command("AutoSave", toggle_autosave, {})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'bedrock',
  callback = function()
    vim.treesitter.start()
  end,
})

-- git blame
local function git_blame(opts)
  local bufnr = vim.api.nvim_get_current_buf()
  local filename = vim.api.nvim_buf_get_name(bufnr)

  if filename == "" then
    print("Buffer has no file name")
    return
  end

  local start_line = opts.line1
  local end_line = opts.line2

  local cmd = string.format("git blame -L %d,%d %s", start_line, end_line, vim.fn.shellescape(filename))
  local blame_output = vim.fn.systemlist(cmd)

  if vim.v.shell_error ~= 0 then
    print("Not a git repository or file not tracked by git")
    return
  end

  for _, line in ipairs(blame_output) do
    print(line)
  end
end

vim.api.nvim_create_user_command("GitBlame", git_blame, { range = true })
