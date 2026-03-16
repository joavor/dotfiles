return { -- Highlight, edit, and navigate code
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  main = "nvim-treesitter.configs",
  opts = {
    ensure_installed = {
      "lua",
      "luadoc",
      "vim",
      "vimdoc",

      "bash",
      "diff",

      "html",
      "css",
      "markdown",
      "markdown_inline",

      "typescript",

      "c_sharp",
      "razor",
    },
    auto_install = true,
    highlight = {
      enable = true,
    },
    indent = {
      enable = true,
      disable = {
        "ruby",
        "yaml",
        "norg",
      },
    },
  },
}
