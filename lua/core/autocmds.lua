vim.api.nvim_create_autocmd("PackChanged", {
  callback = function()
    require("nvim-treesitter.install").update({ with_sync = true })
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.c", "*.cpp", "*.rs", "*.py", "*.lua", "*.sh" },
  callback = function(ev)
    local bufnr = ev.buf
    local ft = vim.bo[bufnr].filetype
    -- Проверка, есть ли сервер, который может выделить формат
    local clients = vim.lsp.get_active_clients({ bufnr = bufnr })
    for _, client in ipairs(clients) do
      if client.server_capabilities.documentFormattingProvider then
        vim.lsp.buf.format({ bufnr = bufnr })
        return
      end
    end
  end,
})
