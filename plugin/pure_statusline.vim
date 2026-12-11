" =============================================================================
"  pure-statusline.vim
" =============================================================================
"  Personal Vim statusline matching Mia's Neovim (pure/statusline.lua) and
"  Emacs (pure-status.el) bars:
"
"    [ N ]  filename [+]                              ⏺ @q  <icon> ft  12:4
"
"  Loads automatically from pack/*/start/*/plugin/.

if exists('g:loaded_pure_statusline')
  finish
endif
let g:loaded_pure_statusline = 1

set laststatus=2
set noshowmode

" -----------------------------------------------------------------------------
"  Highlight groups (re-applied on ColorScheme so themes never wipe them)
" -----------------------------------------------------------------------------
function! s:set_highlights() abort
  " Mode blocks (same palette as Neovim pure/statusline.lua & Emacs pure-status.el)
  hi PureSLNormal   guibg=#82aaff guifg=#092236 gui=bold cterm=bold
  hi PureSLInsert   guibg=#21c7a8 guifg=#092236 gui=bold cterm=bold
  hi PureSLVisual   guibg=#ae81ff guifg=#092236 gui=bold cterm=bold
  hi PureSLVLine    guibg=#ff5874 guifg=#092236 gui=bold cterm=bold
  hi PureSLReplace  guibg=#ff5874 guifg=#092236 gui=bold cterm=bold
  hi PureSLCommand  guibg=#ecc48d guifg=#092236 gui=bold cterm=bold
  hi PureSLTerminal guibg=#2a4e57 guifg=#092236 gui=bold cterm=bold

  " Modified flag & macro recording
  hi PureSLModified guifg=#F99957 guibg=#0c1229 gui=NONE
  hi PureSLMacro    guifg=#ED5B5A guibg=#0c1229 gui=bold cterm=bold

  " Filetype icon colours
  hi PureSLIconBlue   guifg=#82aaff guibg=#0c1229
  hi PureSLIconGrey   guifg=#6d7db6 guibg=#0c1229
  hi PureSLIconPurple guifg=#c89dc1 guibg=#0c1229
  hi PureSLIconOrange guifg=#F99957 guibg=#0c1229
  hi PureSLIconYellow guifg=#E9BB4F guibg=#0c1229
  hi PureSLIconGreen  guifg=#21c7a8 guibg=#0c1229
endfunction

call s:set_highlights()

" -----------------------------------------------------------------------------
"  Mode map
" -----------------------------------------------------------------------------
let s:modes = {
      \ 'n':      ['N',  'PureSLNormal'],
      \ 'no':     ['N',  'PureSLNormal'],
      \ 'nov':    ['N',  'PureSLNormal'],
      \ 'noV':    ['N',  'PureSLNormal'],
      \ 'niI':    ['N',  'PureSLNormal'],
      \ 'niR':    ['N',  'PureSLNormal'],
      \ 'niV':    ['N',  'PureSLNormal'],
      \ 'nt':     ['N',  'PureSLNormal'],
      \ 'i':      ['I',  'PureSLInsert'],
      \ 'ic':     ['I',  'PureSLInsert'],
      \ 'ix':     ['I',  'PureSLInsert'],
      \ 'v':      ['V',  'PureSLVisual'],
      \ 'V':      ['V',  'PureSLVLine'],
      \ "\<C-v>": ['V',  'PureSLVisual'],
      \ 's':      ['S',  'PureSLVisual'],
      \ 'S':      ['S',  'PureSLVLine'],
      \ 'R':      ['R',  'PureSLReplace'],
      \ 'Rc':     ['R',  'PureSLReplace'],
      \ 'Rv':     ['R',  'PureSLReplace'],
      \ 'c':      ['C',  'PureSLCommand'],
      \ 'cv':     ['C',  'PureSLCommand'],
      \ 'ce':     ['C',  'PureSLCommand'],
      \ 't':      ['T',  'PureSLTerminal'],
      \ }

" -----------------------------------------------------------------------------
"  Filetype icons (Nerd Font glyphs, same table as Neovim myghtfly.lua)
" -----------------------------------------------------------------------------
function! s:system_icon() abort
  if has('win32') || has('win64')
    return nr2char(0xF05B3)
  elseif has('mac') || has('macunix')
    return nr2char(0xF0035)
  endif
  return nr2char(0xF033D)
endfunction

let s:icons = {
      \ 'vim':        [nr2char(0xE62B),  'PureSLIconGreen'],
      \ 'lua':        [nr2char(0xF08B1), 'PureSLIconBlue'],
      \ 'go':         [nr2char(0xF07D3), 'PureSLIconBlue'],
      \ 'c':          [nr2char(0xF0671), 'PureSLIconBlue'],
      \ 'cpp':        [nr2char(0xF0672), 'PureSLIconBlue'],
      \ 'python':     [nr2char(0xF0320), 'PureSLIconYellow'],
      \ 'perl':       [nr2char(0xE67E),  'PureSLIconBlue'],
      \ 'rust':       [nr2char(0xF1617), 'PureSLIconOrange'],
      \ 'zig':        [nr2char(0xE6A9),  'PureSLIconOrange'],
      \ 'dockerfile': [nr2char(0xF0868), 'PureSLIconBlue'],
      \ 'yaml':       [nr2char(0xE6A8),  'PureSLIconPurple'],
      \ 'markdown':   [nr2char(0xF0354), 'PureSLIconGrey'],
      \ 'org':        [nr2char(0xE633),  'PureSLIconGreen'],
      \ 'sh':         [nr2char(0xE691),  'PureSLIconGrey'],
      \ 'bash':       [nr2char(0xE691),  'PureSLIconGrey'],
      \ 'zsh':        [nr2char(0xE691),  'PureSLIconGrey'],
      \ 'fish':       [nr2char(0xE691),  'PureSLIconGrey'],
      \ 'terminal':   [nr2char(0xE795),  'PureSLIconGrey'],
      \ }
let s:default_icon = [s:system_icon(), 'PureSLIconBlue']

" -----------------------------------------------------------------------------
"  Statusline renderer
" -----------------------------------------------------------------------------
function! PureStatusLine() abort
  let l:winid = get(g:, 'statusline_winid', win_getid())
  let l:active = (l:winid == win_getid())
  let l:buf = winbufnr(l:winid)
  let l:base = l:active ? '%#StatusLine#' : '%#StatusLineNC#'

  " Mode block (active window only)
  if l:active
    let l:m = mode(1)
    let l:info = get(s:modes, l:m, get(s:modes, l:m[0], [toupper(l:m[0]), 'StatusLine']))
    let l:mode_seg = '%#' . l:info[1] . '# ' . l:info[0] . ' ' . l:base
  else
    let l:mode_seg = l:base . '   '
  endif

  " Buffer name + modified indicator
  let l:bt = getbufvar(l:buf, '&buftype')
  let l:ft = getbufvar(l:buf, '&filetype')
  let l:name = fnamemodify(bufname(l:buf), ':t')
  if empty(l:name)
    let l:name = '[No Name]'
  endif
  let l:mod = getbufvar(l:buf, '&modified') ? (l:active ? ' %#PureSLModified#[+]' . l:base : ' [+]') : ''

  " Macro recording (active window only)
  let l:macro = ''
  if l:active && !empty(reg_recording())
    let l:macro = '%#PureSLMacro# ⏺ @' . reg_recording() . ' ' . l:base
  endif

  " Filetype icon + label
  let l:icon_key = (l:bt ==# 'terminal') ? 'terminal' : l:ft
  let l:icon_data = get(s:icons, l:icon_key, s:default_icon)
  if l:active
    let l:ft_seg = '%#' . l:icon_data[1] . '#' . l:icon_data[0] . ' ' . l:base . (empty(l:ft) ? '' : l:ft . ' ')
  else
    let l:ft_seg = l:icon_data[0] . ' ' . (empty(l:ft) ? '' : l:ft . ' ')
  endif

  return l:mode_seg
        \ . ' ' . l:name . l:mod
        \ . '%='
        \ . l:macro
        \ . l:ft_seg
        \ . '%l:%c '
endfunction

set statusline=%!PureStatusLine()

augroup PureStatusLine
  autocmd!
  autocmd ColorScheme * call s:set_highlights()
  if exists('##RecordingEnter')
    autocmd RecordingEnter,RecordingLeave * redrawstatus
  endif
augroup END
