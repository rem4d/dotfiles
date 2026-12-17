local statusline = require("mini.statusline")
local services_roots = {}

local function service_name(buf)
  if vim.bo[buf].buftype ~= "" then return end

  local path = vim.api.nvim_buf_get_name(buf)
  local root = vim.fs.root(buf, ".git")
  if not root then return end

  local relative = vim.fs.relpath(root, path)
  if not relative then return end
  local name = relative:match("^packages/([^/]+)/") or relative:match("^modules/([^/]+)/")
  if not name then return end

  if services_roots[root] == nil then
    local result = vim.system({ "git", "-C", root, "remote", "get-url", "origin" }, {
      text = true,
    }):wait()
    local url = vim.trim(result.stdout):gsub("%.git$", "")
    services_roots[root] = url == "git@gitlab.timeweb.net:cloud/services"
      or url == "https://gitlab.timeweb.net/cloud/services"
      or url == "ssh://git@gitlab.timeweb.net/cloud/services"
  end
  if services_roots[root] then return name end
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost" }, {
  callback = function(ev) vim.b[ev.buf].service_name = service_name(ev.buf) end,
})

local function highlight_service()
  vim.api.nvim_set_hl(0, "StatuslineService", { fg = "#ff9e64", bg = "NONE", ctermfg = 215 })
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = highlight_service })
highlight_service()

local section_mode = statusline.section_mode
statusline.section_mode = function(args)
  local mode, hl = section_mode(args)
  local name = vim.b.service_name
  if name then mode = mode .. " %#StatuslineService# [" .. name:gsub("%%", "%%%%") .. "]" end
  return mode, hl
end

statusline.setup()
