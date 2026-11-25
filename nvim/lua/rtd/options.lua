local opt = vim.opt -- for conciseness

-- line numbers
opt.relativenumber = true -- show relative line numbers
opt.number = true -- shows absolute line number on cursor line (when relative number is on)

-- tabs & indentation
opt.tabstop = 2 -- 2 spaces for tabs (prettier default)
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.expandtab = true -- expand tab to spaces
opt.autoindent = true -- copy indent from current line when starting new one

-- line wrapping
opt.wrap = false -- off by default; wrapping.nvim turns it on for prose filetypes (markdown, tex, ...)
opt.linebreak = true -- when wrap is on, break at word boundaries instead of mid-word
opt.breakindent = true -- wrapped lines keep the indent of their start (list items stay aligned)
opt.showbreak = "↪ " -- marker shown at the start of each wrapped continuation line

-- search settings
opt.ignorecase = true -- ignore case when searching
opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive
-- opt.hlsearch = false -- disable highlight searching

-- cursor line
opt.cursorline = false -- highlight the current cursor line


-- turn on termguicolors for nightfly colorscheme to work
-- (have to use iterm2 or any other true color terminal)
opt.termguicolors = true
opt.background = "dark" -- colorschemes that can be light or dark will be made dark
opt.signcolumn = "yes" -- show sign column so that text doesn't shift

-- backspace
opt.backspace = "indent,eol,start" -- allow backspace on indent, end of line or insert mode start position

-- clipboard
opt.clipboard:append("unnamedplus") -- use system clipboard as default register

-- split windows
opt.splitright = true -- split vertical window to the right
opt.splitbelow = true -- split horizontal window to the bottom

-- fold method
opt.foldcolumn = '0' -- '0' is not bad
opt.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
opt.foldlevelstart = 99
opt.foldenable = true

opt.iskeyword:append("-") -- consider string-string as whole word

-- cursor
-- opt.guicursor = 'a:hor30-iCursor-blinkwait300-blinkon200-blinkoff150'
-- set leader key to space
vim.g.mapleader = " "

-- GUI font configuration (for Neovide, VimR, etc.)
if vim.fn.has("gui_running") == 1 or vim.g.neovide then
  vim.o.guifont = "BerkeleyMono Nerd Font:h14"
end

vim.diagnostic.config({virtual_text=false})

-- Auto-refresh log files every 2 seconds
local log_timers = {}
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.log", "*.jsonl" },
  callback = function(ev)
    local bufnr = ev.buf
    vim.opt_local.autoread = true
    if log_timers[bufnr] then
      return
    end
    local uv = vim.uv or vim.loop
    local timer = uv.new_timer()
    if not timer then
      return
    end
    log_timers[bufnr] = timer
    timer:start(2000, 2000, vim.schedule_wrap(function()
      if vim.api.nvim_buf_is_valid(bufnr) then
        vim.cmd("checktime " .. bufnr)
      end
    end))
    vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
      buffer = bufnr,
      once = true,
      callback = function()
        local t = log_timers[bufnr]
        if t then
          t:stop()
          if not t:is_closing() then
            t:close()
          end
          log_timers[bufnr] = nil
        end
      end,
    })
  end,
})
