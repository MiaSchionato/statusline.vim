# statusline.vim

A minimal, dependency-free Vim statusline ported from my Neovim (`pure/statusline.lua`) and Emacs (`pure-status.el`) setups, tuned for [ethereal.vim](https://github.com/MiaSchionato/ethereal.vim).

```text
[ N ]  vimrc [+]                                    vim  42:10
```

## Features

- Mode indicator block on the left (`N`, `I`, `V`, `R`, `C`, `T`) with per-mode colours (active window only).
- File name and `[+]` modified indicator.
- Macro recording indicator (`⏺ @q`) when recording.
- Nerd Font filetype icon (falls back to OS icon) + filetype + `line:col` on the right.
- Works cleanly across splits using `g:statusline_winid`.

## Requirements

- Vim 8+ or Neovim with `set termguicolors`.
- A Nerd Font for the filetype icons.

## Installation

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'MiaSchionato/statusline.vim'
```

### Vim native packages (Vim 8+)

```sh
git clone https://github.com/MiaSchionato/statusline.vim.git ~/.vim/pack/plugins/start/statusline.vim
```

That's it — it loads automatically, no extra config needed.
