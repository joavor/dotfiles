local servers = { "html", "cssls", "ansiblels", "eslint", "jsonls", "ts_ls", "roslyn" }
vim.lsp.enable(servers)

vim.lsp.config("roslyn", {})
-- local mason_root = require("mason.settings").current.install_root_dir

vim.diagnostic.config({
  underline = false,
  virtual_text = false,
  update_in_insert = false,
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
})
