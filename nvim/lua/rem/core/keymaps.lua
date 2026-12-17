-----------------------------------------------------------
-- Define keymaps of Neovim and installed plugins.
-----------------------------------------------------------

local function map(mode, lhs, rhs, opts)
  local options = { noremap = true, silent = true }
  if opts then options = vim.tbl_extend("force", options, opts) end
  vim.api.nvim_set_keymap(mode, lhs, rhs, options)
end

-- Set <space> as the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable the spacebar key's default behavior in Normal and Visual modes
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-----------------------------------------------------------
-- Neovim shortcuts
-----------------------------------------------------------

-- Open init.lua
map("n", "<leader>v", ":vsplit ~/.config/nvim/init.lua<cr>")

-- Save file
map("n", "<leader>w", ":w<cr>")

-- Save file without auto-formatting
map("n", "<leader>nw", "<cmd>noautocmd w <CR>")

-- Quit without saving
map("n", "<leader><leader>q", ":qa!<cr>")

-- Close buffer, сохраняя лэйаут (окна/табы не закрываются)
vim.keymap.set(
  "n",
  "<leader>q",
  function() require("mini.bufremove").delete(0, false) end,
  { desc = "Close buffer, сохраняя лэйаут" }
)

-- Close all buffers except current (несохранённые пропускаются)
vim.keymap.set("n", "<leader>bo", function()
  local cur = vim.api.nvim_get_current_buf()
  local skipped = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= cur and vim.bo[buf].buflisted then
      if vim.bo[buf].modified then
        skipped = skipped + 1
      else
        require("mini.bufremove").delete(buf, false)
      end
    end
  end
  if skipped > 0 then
    vim.notify(("Пропущено несохранённых буферов: %d"):format(skipped), vim.log.levels.WARN)
  end
end, { desc = "Close other buffers" })

-- delete single character without copying into register
map("n", "x", '"_x')

-- Clear search highlighting with <leader> and k
map("n", "<leader>k", ":nohl<cr>")

-- Vertical scroll and center
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- Find and center
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Return to normal mode from insert mode
map("i", "fd", "<Esc>")
map("i", "jj", "<Esc>")

-- Press enter for newline without insert
map("n", "<cr>", "o<Esc>")

-- Add ';' at the end of line
map("n", "<leader>;", "mqg_a;<esc>`q")

-- Add ',' at the end of line
map("n", "<leader><leader>;", "mqg_a,<esc>`q")

-- Go to previous buffer
map("n", "H", ":bp<cr>")

-- Go to next buffer
map("n", "L", ":bn<cr>")

-- Windows size mappings
map("n", "<right>", "<C-w>>")
map("n", "<left>", "<C-w><")
map("n", "<up>", "<C-w>+")
map("n", "<down>", "<C-w>-")

-- Force j and k to work on the screen lines
map("n", "k", "gk")
map("n", "j", "gj")
map("v", "k", "gk")
map("v", "j", "gj")

-- Toggle line wrapping
-- mapMove cursor at the end of yanked selection
map("v", "y", "y`]")

-- Yank into system clipboard
vim.keymap.set({ "n", "v" }, "<C-y>", '"+y') -- yank motion

-- Paste from system
vim.keymap.set("n", "<C-p>", '"+p') -- paste after cursor
vim.keymap.set("n", "<C-P>", '"+P') -- paste before cursor

local function current_file_path()
  local path = vim.fn.expand("%")
  if not vim.startswith(path, "diffview://") then
    if vim.bo.buftype ~= "" or path == "" then return path end
    local root = vim.fs.root(0, ".git")
    return root and vim.fs.relpath(root, vim.api.nvim_buf_get_name(0)) or path
  end

  local view = require("diffview.lib").get_current_view()
  if not (view and view.cur_layout) then return end

  for _, win in ipairs(view.cur_layout.windows) do
    if win.id == vim.api.nvim_get_current_win() and win.file and win.file.absolute_path then
      return vim.fn.fnamemodify(win.file.absolute_path, ":.")
    end
  end
end

-- Copy current file path with line number
vim.keymap.set("n", "<leader>cp", function()
  local path = current_file_path()
  if not path then
    vim.notify("Diffview: не удалось определить путь к файлу", vim.log.levels.WARN)
    return
  end
  local line = vim.fn.line(".")
  local result = path .. ":" .. line
  vim.fn.setreg("+", result)
  print("Copied: ", result)
end, { desc = "Copy file path" })

-- Tmux navigator
if vim.fn.executable("tmux") == 1 then
  map("n", "<C-h>", ":TmuxNavigateLeft<cr>")
  map("n", "<C-j>", ":TmuxNavigateDown<cr>")
  map("n", "<C-k>", ":TmuxNavigateUp<cr>")
  map("n", "<C-l>", ":TmuxNavigateRight<cr>")
end

-----------------------------------------------------------
-- lsp
-----------------------------------------------------------
local keymap = vim.keymap
local opts = { noremap = true, silent = true }

keymap.set({ "n", "v" }, "<leader>cx", vim.lsp.buf.code_action, opts) -- see available code actions (telescope ui-select), in visual mode will apply to selection
keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts) -- smart rename
keymap.set("n", "ss", "<cmd>SupermavenToggle<CR>", opts)

-- :restart
vim.keymap.set("n", "<leader>R", function()
  local session = vim.fn.stdpath("state") .. "/restart_session.vim"
  vim.cmd("mksession! " .. vim.fn.fnameescape(session))
  vim.cmd("restart source " .. vim.fn.fnameescape(session))
end, { desc = "Restart Neovim" })

-- diagnostics

local opts = { noremap = true, silent = true }
vim.keymap.set("n", "<leader>dd", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, opts)
vim.keymap.set("n", "<leader>de", "<cmd>lua vim.diagnostic.enable()<cr>", opts)
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts) -- show diagnostics for line

vim.keymap.set(
  "n",
  "<leader>ca",
  "<cmd>%bd|e#|bd#<cr>",
  { desc = "Close all buffers except current" }
)
vim.keymap.set("n", "gdd", vim.lsp.buf.definition)

keymap.set(
  "n",
  "<leader>r",
  function() require("mini.files").open(vim.api.nvim_buf_get_name(0), false) end,
  { desc = "Reveal current file" }
)

keymap.set(
  "n",
  "<leader>rr",
  function() require("nvim-tree.api").tree.find_file({ open = true, focus = true }) end,
  { desc = "Reveal current file in nvim-tree" }
)
