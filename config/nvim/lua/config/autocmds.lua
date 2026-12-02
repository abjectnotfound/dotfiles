-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Tell Rex how to reopen this Neovim when a session is written, so it can
-- resume it after a restart (OSC 7577). Rex only trusts session files under
-- ~/.local/state/nvim/sessions (see config/rex/init.lua).
-- https://www.superlogical.com/rex/docs/customize/resume-rules#example-neovim-sessions
local rex_token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil -- don't leak the token to child processes
if rex_token then
  vim.api.nvim_create_autocmd("SessionWritePost", {
    group = vim.api.nvim_create_augroup("rex_resume", { clear = true }),
    callback = function()
      local argv = { "nvim", "-S", vim.v.this_session }
      for i, arg in ipairs(argv) do
        argv[i] = vim.base64.encode(arg)
      end
      -- This process is Neovim's server; the terminal runs its parent, the TUI.
      local body = ("pid=%d:time=%d:argv=%s"):format(vim.uv.os_getppid(), os.time(), table.concat(argv, ","))
      local mac = vim.fn.sha256(body .. ":" .. rex_token)
      io.stderr:write("\27]7577;", body, ":mac=", mac, "\27\\")
    end,
  })
end
