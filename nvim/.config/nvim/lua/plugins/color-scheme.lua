return {
  -- add gruvbox theme
  { "ellisonleao/gruvbox.nvim" },

  -- add kanagawa theme
  {
    "rebelot/kanagawa.nvim",
    opts = {
      background = {
        -- dark = "dragon",
      },
    },
  },

  -- Configure LazyVim to use a theme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },
}
