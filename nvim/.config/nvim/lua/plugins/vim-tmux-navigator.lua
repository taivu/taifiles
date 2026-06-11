-- Seamless tmux <-> nvim pane navigation with C-h/j/k/l.
-- Pairs with the christoomey/vim-tmux-navigator tmux plugin (taifiles
-- tmux package); the keys below override LazyVim's default window maps.
return {
  "christoomey/vim-tmux-navigator",
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
  },
  keys = {
    { "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Go to left tmux/vim pane" },
    { "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Go to lower tmux/vim pane" },
    { "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Go to upper tmux/vim pane" },
    { "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Go to right tmux/vim pane" },
    { "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Go to previous tmux/vim pane" },
  },
}
