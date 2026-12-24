local spec = {}

-- Matched case-sensitively against the buffer's absolute path AND basename (Lua patterns)
local SENSITIVE_PATTERNS = {
  "^%.env$",
  "^%.env%.",
  ".*%.env$",
  "%.pem$",
  "%.key$",
  "%.p12$",
  "%.pfx$",
  "%.jks$",
  "^id_%w",
  "credentials",
  "%.netrc$",
  "/etc/shadow",
  "/.ssh/",
  "/.aws/",
  "/secrets/",
  "/private/",
}

local function is_sensitive(fname)
  if fname == "" then return false end
  local abs = vim.fn.fnamemodify(fname, ":p")
  local base = vim.fn.fnamemodify(abs, ":t")
  for _, pat in ipairs(SENSITIVE_PATTERNS) do
    if abs:find(pat) or base:find(pat) then return true end
  end
  return false
end

-- Undo files live in the first existing 'undodir' entry, named after the resolved path with "/" -> "%" (no suffix); a "." entry uses ".name.un~" next to the file
local function undo_file_path(fname)
  if fname == "" then return nil end
  local abs = vim.fn.resolve(vim.fn.fnamemodify(fname, ":p"))
  local dir = (vim.o.undodir:match "^([^,]+)" or ""):gsub("/+$", "")
  if dir == "" then
    local state = vim.fn.stdpath "state"
    dir = state:match "/nvim$" and (state .. "/undo") or (state .. "/nvim/undo")
  end
  if dir == "." then return vim.fn.fnamemodify(abs, ":h") .. "/." .. vim.fn.fnamemodify(abs, ":t") .. ".un~" end
  return dir .. "/" .. abs:gsub("/", "%%")
end

--- Delete the on-disk undo file for a buffer. Returns true if something was removed.
local function sensitive_delete(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local path = undo_file_path(vim.api.nvim_buf_get_name(bufnr))
  if path and vim.uv.fs_stat(path) then return vim.fn.delete(path) == 0 end
  return false
end

-- No on-disk undo/swap for this buffer; in-memory :u keeps working, existing swap file is deleted immediately
local function disable_persistence(bufnr)
  vim.bo[bufnr].undofile = false
  vim.bo[bufnr].swapfile = false
  sensitive_delete(bufnr)
end

local function set_off(bufnr)
  disable_persistence(bufnr)
  vim.notify("[sensitive] persistence OFF for " .. vim.fn.expand "%:t", vim.log.levels.INFO)
end

local function set_on(bufnr)
  if vim.env.NVIM_NOPERSIST then
    vim.notify("[sensitive] NVIM_NOPERSIST is set - persistence stays OFF", vim.log.levels.WARN)
    return
  end
  -- The auto-rule wins: matching files stay protected
  if is_sensitive(vim.api.nvim_buf_get_name(bufnr)) then
    disable_persistence(bufnr)
    vim.notify("[sensitive] matches sensitive patterns - persistence stays OFF", vim.log.levels.WARN)
    return
  end
  vim.bo[bufnr].undofile = true
  vim.bo[bufnr].swapfile = true
  vim.notify("[sensitive] persistence ON for " .. vim.fn.expand "%:t", vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("SensitiveDelete", function()
  if sensitive_delete() then
    vim.notify("undo file deleted: " .. vim.fn.expand "%:p", vim.log.levels.INFO)
  else
    vim.notify("no on-disk undo file for this buffer", vim.log.levels.WARN)
  end
end, { nargs = 0 })

vim.api.nvim_create_user_command("SensitiveMode", function(args)
  local bufnr = vim.api.nvim_get_current_buf()
  local mode = args.args == "" and (vim.bo[bufnr].undofile and "off" or "on") or args.args
  if mode == "on" then
    set_on(bufnr)
  elseif mode == "off" then
    set_off(bufnr)
  else
    vim.notify("usage: SensitiveMode [on|off]", vim.log.levels.WARN)
  end
end, { nargs = "?", complete = function() return { "on", "off" } end })

-- Auto-rule on entry; FileWritePre also covers buffers renamed to a sensitive name after creation (:file .env)
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile", "FileWritePre" }, {
  pattern = "*",
  callback = function(args)
    if is_sensitive(vim.api.nvim_buf_get_name(args.buf)) then disable_persistence(args.buf) end
  end,
})

-- Exit backstop: undofile off prevents the exit-time undo write; delete removes any existing file
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= "" and is_sensitive(name) then
        vim.bo[buf].undofile = false
        sensitive_delete(buf)
      end
    end
  end,
})

-- Stale-swap heuristic: data file as new as (or newer than) the swap -> delete silently; otherwise nvim asks
vim.api.nvim_create_autocmd("SwapExists", {
  callback = function(args)
    local swap, file = vim.v.swapname, args.file
    if vim.fn.filereadable(file) and vim.fn.getftime(file) >= vim.fn.getftime(swap) then vim.v.swapchoice = "d" end
  end,
})

-- <0 never saves register contents (the leak vector); :0,/0 keep no command/search history on disk; r/ rules are case-insensitive path prefixes (no globs)
local function rule(p) return "r" .. vim.fn.expand(p) end
vim.opt.shada = table.concat({ "!,'50,<0,s10,:0,/0,h", rule "~/.ssh/", rule "~/.aws/" }, ",")

vim.keymap.set("n", "<leader>st", "<cmd>SensitiveMode<cr>", { desc = "Toggle sensitive mode (current buffer)" })
vim.keymap.set(
  "n",
  "<leader>sd",
  "<cmd>SensitiveDelete<cr>",
  { desc = "Delete on-disk sensitive paths (current buffer)" }
)

return spec
