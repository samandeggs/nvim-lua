-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- Suppress intelephense P1003 "unused" hints on SilverStripe magic static property
-- declarations ($db, $belongs_many_many, ...). The framework reads these via reflection
-- at runtime, so they are never read within the class and would always be flagged.
-- Only that exact case is dropped; unused parameter/local hints and every other
-- diagnostic (from any server) pass through untouched.
local visibility = { "private", "protected", "public" }

local function is_static_prop_declaration(line)
  for _, v in ipairs(visibility) do
    if line:match("^%s*" .. v .. "%s+static%s+%$") then return true end
  end
  return false
end

local function filter_items(items, uri)
  local bufnr = vim.uri_to_bufnr(uri)
  if bufnr < 0 then return items end
  local kept = {}
  for _, d in ipairs(items) do
    local drop = false
    if d.code == "P1003" and d.range then
      local line = vim.api.nvim_buf_get_lines(bufnr, d.range.start.line, d.range.start.line + 1, false)[1] or ""
      if is_static_prop_declaration(line) then drop = true end
    end
    if not drop then table.insert(kept, d) end
  end
  return kept
end

local default_on_publish = vim.lsp.diagnostic.on_publish_diagnostics
vim.lsp.diagnostic.on_publish_diagnostics = function(err, params, ctx)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  if client and client.name == "intelephense" and params.diagnostics then
    params.diagnostics = filter_items(params.diagnostics, params.uri)
  end
  return default_on_publish(err, params, ctx)
end

local default_on_diagnostic = vim.lsp.diagnostic.on_diagnostic
vim.lsp.diagnostic.on_diagnostic = function(err, result, ctx)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  if client and client.name == "intelephense" and result and result.kind == "full" then
    if result.items and ctx.params and ctx.params.textDocument then
      result.items = filter_items(result.items, ctx.params.textDocument.uri)
    end
    for uri, related in pairs(result.relatedDocuments or {}) do
      if related.kind == "full" and related.items then related.items = filter_items(related.items, uri) end
    end
  end
  return default_on_diagnostic(err, result, ctx)
end
