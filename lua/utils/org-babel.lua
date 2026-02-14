-- Org-mode code block execution plugin
local M = {}

-- Language to executor mapping
local lang_map = {
  javascript = "node",
  js = "node",
  typescript = "ts-node",
  ts = "ts-node",
  python = "python3",
  py = "python3",
  sh = "bash",
}

function M.execute_src_block()
  if vim.bo.filetype ~= "org" then 
    return 
  end
  
  local cursor_line = vim.fn.line(".")
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  
  -- Find the source block boundaries (case-insensitive)
  local start_line, end_line, lang
  for i = cursor_line, 1, -1 do
    local match = lines[i]:match("^%s*#%+[Bb][Ee][Gg][Ii][Nn]_[Ss][Rr][Cc]%s+(%S+)")
    if match then
      start_line = i
      lang = match
      break
    end
  end
  
  if not start_line then
    vim.notify("Not in a source block", vim.log.levels.WARN)
    return
  end
  
  for i = cursor_line, #lines do
    if lines[i]:match("^%s*#%+[Ee][Nn][Dd]_[Ss][Rr][Cc]") then
      end_line = i
      break
    end
  end
  
  if not end_line then
    vim.notify("Source block not properly closed", vim.log.levels.ERROR)
    return
  end
  
  -- Map language to executor
  local executor = lang_map[lang:lower()] or lang
  
  -- Extract code content (lines between BEGIN and END)
  local code_lines = {}
  for i = start_line + 1, end_line - 1 do
    table.insert(code_lines, lines[i])
  end
  
  -- Execute code through the executor using vim.fn.system
  local code = table.concat(code_lines, "\n")
  local result = vim.fn.system(executor, code)
  
  -- Insert result after #+END_SRC
  if result and result ~= "" then
    local result_lines = vim.split(result, "\n", { plain = true, trimempty = true })
    vim.api.nvim_buf_set_lines(0, end_line, end_line, false, result_lines)
    vim.notify("Code block executed with " .. executor, vim.log.levels.INFO)
  else
    vim.notify("No output from execution", vim.log.levels.INFO)
  end
end

return M
