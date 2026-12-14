vim.filetype.add({
  extension = {
    tcss = "css",
    txt = "markdown",
  },
})

-- default coloring -> MD
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("DefaultHighlighting", { clear = true }),
  callback = function(event)
    if (vim.bo.filetype == "" and vim.bo.buftype == "") then
      vim.bo.filetype = "markdown"
    end
  end,
})
