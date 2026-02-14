-- Snacks picker integration for yanky
local M = {}

local function regtype_to_text(regtype)
  if regtype == "v" then
    return "charwise"
  elseif regtype == "V" then
    return "linewise"
  else
    return "blockwise"
  end
end

function M.yank_history(opts)
  opts = opts or {}
  
  local is_visual = vim.fn.mode() == "v" or vim.fn.mode() == "V"
  if is_visual then
    vim.cmd([[execute "normal! \<esc>"]])
  end

  local yanky_history = require("yanky.history")
  local history_items = yanky_history.all()
  
  if #history_items == 0 then
    vim.notify("No yank history available", vim.log.levels.INFO)
    return
  end

  local pick_items = {}
  for i, item in ipairs(history_items) do
    local text = item.regcontents
    if type(text) == "table" then
      text = table.concat(text, "\n")
    end
    
    local display_text = text:gsub("\n", "\\n")
    
    -- Create a temporary file for preview with proper extension
    local ext = ""
    if item.filetype and item.filetype ~= "" then
      ext = "." .. item.filetype
    end
    local tmpfile = vim.fn.tempname() .. ext
    local f = io.open(tmpfile, "w")
    if f then
      f:write(text)
      f:close()
    end
    
    table.insert(pick_items, {
      idx = i,
      text = display_text,
      file = tmpfile,
      yanky_item = item,
      regtype = regtype_to_text(item.regtype),
    })
  end

  require("snacks").picker.pick({
    prompt = "> ",
    title = "Yank History",
    items = pick_items,
    format = function(item, opts)
      return {
        { string.format("%2d", item.idx), "Number" },
        { "  ", "Normal" },
        { item.text:sub(1, 100), "Normal" },
      }
    end,
    confirm = function(selected)
      if selected and selected.yanky_item then
        local item = selected.yanky_item
        vim.fn.setreg('"', item.regcontents, item.regtype)
        
        -- Clean up temp file
        if selected.file then
          vim.fn.delete(selected.file)
        end
        
        vim.schedule(function()
          if is_visual then
            vim.cmd('normal! gv"' .. '"' .. 'p')
          else
            vim.cmd('normal! "' .. '"' .. 'p')
          end
        end)
      end
    end,
  })
end

return M
