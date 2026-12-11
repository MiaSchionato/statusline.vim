# statusline.vim

A minimal, dependency-free Vim statusline ported from my Neovim and Emacs setups, tuned for [ethereal.vim](https://github.com/MiaSchionato/ethereal.vim).

```text
[ N ]  vimrc [+]                                    vim  42:10
```

## Features

- **Two modes with a persistent toggle (`:StatuslineToggle`)**:
  - `floating` (default on Vim 8.2+): sits flush on the very last line (`&lines`) as a 1-line popup and automatically hides when you press `:`, `/` or `?` so the command-line takes its place.
  - `normal`: classic Vim statusline (`laststatus=2`), works cleanly across splits via `g:statusline_winid`.
- Mode indicator block on the left (`N`, `I`, `V`, `R`, `C`, `T`) with per-mode colours.
- File name and `[+]` modified indicator.
- Macro recording indicator (`⏺ @q`) when recording.
- Nerd Font filetype icon (falls back to OS icon) + filetype + `line:col` on the right.

## Requirements

- Vim 8.2+ (`+popupwin` `+textprop` for floating mode; falls back to `normal` on older builds) with `set termguicolors`.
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

## Usage & Options

Toggle between `floating` and `normal` (saved automatically across restarts):

```vim
:StatuslineToggle
" Or bind it to a key:
nnoremap <leader>ts :StatuslineToggle<CR>
```

Optional globals (set before the plugin loads):

```vim
let g:statusline_default_mode = 'floating' " or 'normal'
let g:statusline_state_file = expand('~/.config/vim/.statusline_mode')
```
