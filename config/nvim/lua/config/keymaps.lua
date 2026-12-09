-- stylua: ignore start
local map = function(mode, key, fn, opts)
  opts = vim.tbl_extend("force", { silent = true }, opts or {})
  vim.keymap.set(mode, key, fn, opts)
end

map({ "i", "c" }, "<M-BS>", "<C-W>", { desc = "Backward delete word" })

map("n", "<esc>", "<cmd>nohls<cr>")

map("n", "<C-j>", "<C-w>j", { desc = "select window down <C-w>j" })
map("n", "<C-k>", "<C-w>k", { desc = "select window up <C-w>k" })
map("n", "<C-h>", "<C-w>h", { desc = "select window left <C-w>h" })
map("n", "<C-l>", "<C-w>l", { desc = "select window right <C-w>l" })

map("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "select window down (terminal)" })
map("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "select window up (terminal)" })
map("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "select window left (terminal)" })
map("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "select window right (terminal)" })

map("n", "<cr>", "za", { desc = "Toggle open/close fold under cursor", buffer = true })

map("n", "t", "<cmd>bnext<cr>", { desc = ":bnext" })
map("n", "T", "<cmd>bprevious<cr>", { desc = ":bprevious" })

map("n", "gp", "'`[' . strpart(getregtype(), 0, 1) . '`]'", { expr = true })

map("n", "<C-w>N", "<cmd>botright new<cr>", { desc = "open new split horizontally BOTTOM" })
map("n", "<C-w><C-N>", "<cmd>botright new<cr>", { desc = "open new split horizontally BOTTOM" })

map("n", "<C-w>v", "<cmd>vnew<cr>", { desc = "open new split vertically" })
map("n", "<C-w><C-v>", "<cmd>vnew<cr>", { desc = "open new split vertically" })

map("n", "<C-w>V", "<cmd>topleft vnew<cr>", { desc = "open new split vertically LEFT" })
map("n", "<C-w><C-V>", "<cmd>topleft vnew<cr>", { desc = "open new split vertically LEFT" })

map("n", "<leader>P", '"_Dp', { desc = "Paste to end of line" })

map("n", "/", "ms/", { desc = "Mark pre-search location when searching" })

-- restore <C-i> jump forward (overridden by <tab> grapple mapping)
map("n", "<C-i>", "<C-i>", { noremap = true, desc = "Jump forward" })

map("n", "z1", function() vim.opt.foldlevel = 1 end, { desc = "Set foldlevel=1" })
map("n", "z2", function() vim.opt.foldlevel = 2 end, { desc = "Set foldlevel=2" })
map("n", "z3", function() vim.opt.foldlevel = 3 end, { desc = "Set foldlevel=3" })
map("n", "z4", function() vim.opt.foldlevel = 4 end, { desc = "Set foldlevel=4" })
map("n", "z5", function() vim.opt.foldlevel = 5 end, { desc = "Set foldlevel=5" })
map("n", "z6", function() vim.opt.foldlevel = 6 end, { desc = "Set foldlevel=6" })
map("n", "z7", function() vim.opt.foldlevel = 7 end, { desc = "Set foldlevel=7" })
map("n", "z8", function() vim.opt.foldlevel = 8 end, { desc = "Set foldlevel=8" })
map("n", "z9", function() vim.opt.foldlevel = 9 end, { desc = "Set foldlevel=9" })

map("n", "<f5>", function()
  require("config.sessions").save()
  vim.cmd("restart +:qall!")
end, { desc = "Save session and restart nvim" })

map("n", "<d-q>", function()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd.cclose()
  else
    vim.cmd("botright copen")
  end
end, { desc = "Toggle quickfix list" })

map("n", "<leader>m", function()
  -- makeprg/errorformat are buffer-local, so from the qf window :make would run the
  -- global default, find no errors, and close the list
  if vim.bo.buftype == "quickfix" then
    vim.cmd.wincmd("p")
  end
  vim.cmd("silent make!")
  local first_error
  for i, e in ipairs(vim.fn.getqflist()) do
    if e.valid == 1 then
      first_error = i
      break
    end
  end
  if first_error then
    local win = vim.api.nvim_get_current_win()
    vim.cmd("botright copen")
    vim.api.nvim_set_current_win(win)
    -- without this, ]q after a fresh :make! skips the first error
    vim.cmd.cc({ count = first_error })
  else
    vim.cmd.cclose()
    vim.notify("make: ok")
  end
end, { desc = ":make, show quickfix on errors, close it on success" })

map("x", ">", ">gv")
map("x", "<", "<gv")
map("x", "/", "<esc>/\\%V", { desc = "Search in visual selection" })

-- copy filename to system clipboard
map("n", "<leader>xy", ":let @+ = expand('%:p')<cr>", { desc = "Copy filename to clipboard" })

vim.cmd.cabbrev("<expr>", "E", "(getcmdtype() == ':') ? 'e' : 'E'")
vim.cmd.cabbrev("<expr>", "W", "(getcmdtype() == ':') ? 'w' : 'W'")
vim.cmd.cabbrev("<expr>", "Q", "(getcmdtype() == ':') ? 'q' : 'Q'")
vim.cmd.cabbrev("<expr>", "Qa", "(getcmdtype() == ':') ? 'qa' : 'Qa'")
vim.cmd.cabbrev("vrc", ":e $MYVIMRC")

-- close buffer; also close window if it's a special buffer or unnamed
vim.api.nvim_create_user_command("C", function()
  local is_special = vim.bo.buftype ~= ""
  local is_new = vim.api.nvim_buf_get_name(0) == ""

  if is_special or is_new then
    local ok = pcall(vim.cmd.close)
    if not ok then
    end
  else
    require("mini.bufremove").delete()
  end
  vim.fn.histdel("cmd", "^C$")
end, { desc = "Close buffer (mini.bufremove)" })

vim.cmd.cnoreabbrev("c", "C")

vim.api.nvim_create_user_command("CopyCodepoint", function()
  local char = vim.fn.strcharpart(vim.fn.getline('.'), vim.fn.charcol('.')-1, 1)
  local codepoint = string.format("U+%04X", vim.fn.char2nr(char))
  vim.fn.setreg('*', codepoint)
  vim.notify(codepoint)
end, { desc = "Copy codepoint under cursor" })
