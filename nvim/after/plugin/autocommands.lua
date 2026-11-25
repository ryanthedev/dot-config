-- Treat .jsonl files as JSON
vim.filetype.add({
  extension = {
    jsonl = "json",
  },
})

vim.api.nvim_create_autocmd("FileType",  {
      pattern = { "json" },
      callback = function()
        vim.api.nvim_set_option_value("formatprg", "jq", { scope = 'local' })
      end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client:supports_method('textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(true, {bufnr = args.buf})
    end

    -- Run/debug-test lenses (Roslyn); reference counts come from symbol-usage.nvim instead
    if client.name == 'roslyn' and client:supports_method('textDocument/codeLens') then
      vim.lsp.codelens.enable(true, {bufnr = args.buf})
    end
  end,
})
