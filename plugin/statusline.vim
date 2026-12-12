" =============================================================================
"  statusline.vim
" =============================================================================
"  Minimal, dependency-free Vim statusline with a persistent floating/normal
"  toggle:
"    - 'floating': 1-line full-width popup on the very last line (&lines),
"                  automatically hidden when pressing :, /, or ?
"    - 'normal':   classic statusline (laststatus=2)
"
"  Toggle anytime with :StatuslineToggle (or call StatuslineToggle()).
"  Loads automatically from pack/*/start/*/plugin/.

if exists('g:loaded_statusline')
  finish
endif
let g:loaded_statusline = 1

let s:state_dir = isdirectory(expand('~/.config/vim')) ? expand('~/.config/vim') : expand('~/.vim')
let s:state_file = get(g:, 'statusline_state_file', s:state_dir . '/.statusline_mode')
let s:can_float = has('popupwin') && has('textprop')
let s:win = -1
let s:buf = -1
let s:hidden_for_cmd = 0
let s:restore_timer = -1

function! s:load_style() abort
  if !s:can_float
    return 'normal'
  endif
  if filereadable(s:state_file)
    let l:lines = readfile(s:state_file)
    if !empty(l:lines) && (l:lines[0] ==# 'floating' || l:lines[0] ==# 'normal')
      return l:lines[0]
    endif
  endif
  return get(g:, 'statusline_default_mode', 'floating')
endfunction

function! s:save_style(style) abort
  let l:dir = fnamemodify(s:state_file, ':h')
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif
  call writefile([a:style], s:state_file)
endfunction

let s:style = s:load_style()

" -----------------------------------------------------------------------------
"  Highlights & text property types
" -----------------------------------------------------------------------------
let s:hl_groups = [
      \ 'StatuslineNormal', 'StatuslineInsert', 'StatuslineVisual', 'StatuslineVLine',
      \ 'StatuslineReplace', 'StatuslineCommand', 'StatuslineTerminal',
      \ 'StatuslineModified', 'StatuslineMacro',
      \ 'StatuslineIconBlue', 'StatuslineIconGrey', 'StatuslineIconPurple',
      \ 'StatuslineIconOrange', 'StatuslineIconYellow', 'StatuslineIconGreen',
      \ ]

function! s:set_highlights() abort
  hi StatuslineNormal     guibg=#82aaff guifg=#092236 gui=bold cterm=bold
  hi StatuslineInsert     guibg=#21c7a8 guifg=#092236 gui=bold cterm=bold
  hi StatuslineVisual     guibg=#ae81ff guifg=#092236 gui=bold cterm=bold
  hi StatuslineVLine      guibg=#ff5874 guifg=#092236 gui=bold cterm=bold
  hi StatuslineReplace    guibg=#ff5874 guifg=#092236 gui=bold cterm=bold
  hi StatuslineCommand    guibg=#ecc48d guifg=#092236 gui=bold cterm=bold
  hi StatuslineTerminal   guibg=#2a4e57 guifg=#092236 gui=bold cterm=bold
  hi StatuslineModified   guifg=#F99957 guibg=#0c1229 gui=NONE
  hi StatuslineMacro      guifg=#ED5B5A guibg=#0c1229 gui=bold cterm=bold
  hi StatuslineIconBlue   guifg=#82aaff guibg=#0c1229
  hi StatuslineIconGrey   guifg=#6d7db6 guibg=#0c1229
  hi StatuslineIconPurple guifg=#c89dc1 guibg=#0c1229
  hi StatuslineIconOrange guifg=#F99957 guibg=#0c1229
  hi StatuslineIconYellow guifg=#E9BB4F guibg=#0c1229
  hi StatuslineIconGreen  guifg=#21c7a8 guibg=#0c1229
endfunction

function! s:ensure_props() abort
  if !s:can_float
    return
  endif
  for l:g in s:hl_groups
    if empty(prop_type_get(l:g))
      call prop_type_add(l:g, { 'highlight': l:g })
    endif
  endfor
endfunction

call s:set_highlights()
call s:ensure_props()

" -----------------------------------------------------------------------------
"  Modes & icons
" -----------------------------------------------------------------------------
let s:modes = {
      \ 'n':      ['N', 'StatuslineNormal'],
      \ 'no':     ['N', 'StatuslineNormal'],
      \ 'nov':    ['N', 'StatuslineNormal'],
      \ 'noV':    ['N', 'StatuslineNormal'],
      \ 'niI':    ['N', 'StatuslineNormal'],
      \ 'niR':    ['N', 'StatuslineNormal'],
      \ 'niV':    ['N', 'StatuslineNormal'],
      \ 'nt':     ['N', 'StatuslineNormal'],
      \ 'i':      ['I', 'StatuslineInsert'],
      \ 'ic':     ['I', 'StatuslineInsert'],
      \ 'ix':     ['I', 'StatuslineInsert'],
      \ 'v':      ['V', 'StatuslineVisual'],
      \ 'V':      ['V', 'StatuslineVLine'],
      \ "\<C-v>": ['V', 'StatuslineVisual'],
      \ 's':      ['S', 'StatuslineVisual'],
      \ 'S':      ['S', 'StatuslineVLine'],
      \ 'R':      ['R', 'StatuslineReplace'],
      \ 'Rc':     ['R', 'StatuslineReplace'],
      \ 'Rv':     ['R', 'StatuslineReplace'],
      \ 'c':      ['C', 'StatuslineCommand'],
      \ 'cv':     ['C', 'StatuslineCommand'],
      \ 'ce':     ['C', 'StatuslineCommand'],
      \ 't':      ['T', 'StatuslineTerminal'],
      \ }

function! s:system_icon() abort
  if has('win32') || has('win64')
    return nr2char(0xF05B3)
  elseif has('mac') || has('macunix')
    return nr2char(0xF0035)
  endif
  return nr2char(0xF033D)
endfunction

let s:icons = {
      \ 'vim':        [nr2char(0xE62B),  'StatuslineIconGreen'],
      \ 'lua':        [nr2char(0xF08B1), 'StatuslineIconBlue'],
      \ 'go':         [nr2char(0xF07D3), 'StatuslineIconBlue'],
      \ 'c':          [nr2char(0xF0671), 'StatuslineIconBlue'],
      \ 'cpp':        [nr2char(0xF0672), 'StatuslineIconBlue'],
      \ 'python':     [nr2char(0xF0320), 'StatuslineIconYellow'],
      \ 'perl':       [nr2char(0xE67E),  'StatuslineIconBlue'],
      \ 'rust':       [nr2char(0xF1617), 'StatuslineIconOrange'],
      \ 'zig':        [nr2char(0xE6A9),  'StatuslineIconOrange'],
      \ 'dockerfile': [nr2char(0xF0868), 'StatuslineIconBlue'],
      \ 'yaml':       [nr2char(0xE6A8),  'StatuslineIconPurple'],
      \ 'markdown':   [nr2char(0xF0354), 'StatuslineIconGrey'],
      \ 'org':        [nr2char(0xE633),  'StatuslineIconGreen'],
      \ 'sh':         [nr2char(0xE691),  'StatuslineIconGrey'],
      \ 'bash':       [nr2char(0xE691),  'StatuslineIconGrey'],
      \ 'zsh':        [nr2char(0xE691),  'StatuslineIconGrey'],
      \ 'fish':       [nr2char(0xE691),  'StatuslineIconGrey'],
      \ 'terminal':   [nr2char(0xE795),  'StatuslineIconGrey'],
      \ }
let s:default_icon = [s:system_icon(), 'StatuslineIconBlue']

" -----------------------------------------------------------------------------
"  Normal mode renderer (classic laststatus=2)
" -----------------------------------------------------------------------------
function! StatuslineRender() abort
  let l:winid = get(g:, 'statusline_winid', win_getid())
  let l:active = (l:winid == win_getid())
  let l:buf = winbufnr(l:winid)
  let l:base = l:active ? '%#StatusLine#' : '%#StatusLineNC#'

  if l:active
    let l:m = mode(1)
    let l:info = get(s:modes, l:m, get(s:modes, l:m[0], [toupper(l:m[0]), 'StatusLine']))
    let l:mode_seg = '%#' . l:info[1] . '# ' . l:info[0] . ' ' . l:base
  else
    let l:mode_seg = l:base . '   '
  endif

  let l:bt = getbufvar(l:buf, '&buftype')
  let l:ft = getbufvar(l:buf, '&filetype')
  let l:name = fnamemodify(bufname(l:buf), ':t')
  if empty(l:name)
    let l:name = '[No Name]'
  endif
  let l:mod = getbufvar(l:buf, '&modified') ? (l:active ? ' %#StatuslineModified#[+]' . l:base : ' [+]') : ''

  let l:macro = ''
  if l:active && !empty(reg_recording())
    let l:macro = '%#StatuslineMacro# ⏺ @' . reg_recording() . ' ' . l:base
  endif

  let l:icon_key = (l:bt ==# 'terminal') ? 'terminal' : l:ft
  let l:icon_data = get(s:icons, l:icon_key, s:default_icon)
  if l:active
    let l:ft_seg = '%#' . l:icon_data[1] . '#' . l:icon_data[0] . ' ' . l:base . (empty(l:ft) ? '' : l:ft . ' ')
  else
    let l:ft_seg = l:icon_data[0] . ' ' . (empty(l:ft) ? '' : l:ft . ' ')
  endif

  return l:mode_seg . ' ' . l:name . l:mod . '%=' . l:macro . l:ft_seg . '%l:%c '
endfunction

" -----------------------------------------------------------------------------
"  Floating mode renderer (1-line popup on &lines)
" -----------------------------------------------------------------------------
function! s:close_popup() abort
  if s:restore_timer != -1
    call timer_stop(s:restore_timer)
    let s:restore_timer = -1
  endif
  let s:hidden_for_cmd = 0
  if s:win != -1
    silent! call popup_close(s:win)
    let s:win = -1
    let s:buf = -1
  endif
endfunction

function! s:ensure_popup() abort
  if s:win != -1 && !empty(popup_getpos(s:win))
    return
  endif
  let s:win = popup_create('', {
        \ 'line': &lines,
        \ 'col': 1,
        \ 'minwidth': &columns,
        \ 'maxwidth': &columns,
        \ 'maxheight': 1,
        \ 'fixed': 1,
        \ 'wrap': 0,
        \ 'scrollbar': 0,
        \ 'padding': [0, 0, 0, 0],
        \ 'highlight': 'StatusLine',
        \ 'zindex': 100,
        \ })
  let s:buf = winbufnr(s:win)
endfunction

function! s:render_floating() abort
  if s:style !=# 'floating' || s:hidden_for_cmd || mode(1) =~# '^c'
    return
  endif
  call s:ensure_popup()
  if s:win == -1 || s:buf == -1
    return
  endif

  call popup_move(s:win, {
        \ 'line': &lines,
        \ 'col': 1,
        \ 'minwidth': &columns,
        \ 'maxwidth': &columns,
        \ })

  let l:m = mode(1)
  let l:info = get(s:modes, l:m, get(s:modes, l:m[0], [toupper(l:m[0]), 'StatuslineNormal']))
  let l:mode_txt = ' ' . l:info[0] . ' '

  let l:name = fnamemodify(bufname('%'), ':t')
  if empty(l:name)
    let l:name = '[No Name]'
  endif
  let l:mod_txt = &modified ? ' [+]' : ''

  let l:macro_txt = empty(reg_recording()) ? '' : ' ⏺ @' . reg_recording() . ' '
  let l:ft = &filetype
  let l:icon_key = (&buftype ==# 'terminal') ? 'terminal' : l:ft
  let l:icon_data = get(s:icons, l:icon_key, s:default_icon)
  let l:icon_txt = l:icon_data[0]
  let l:ft_txt = empty(l:ft) ? '' : ' ' . l:ft
  let l:pos_txt = ' ' . line('.') . ':' . col('.') . ' '

  let l:left = l:mode_txt . ' ' . l:name . l:mod_txt
  let l:right = l:macro_txt . l:icon_txt . l:ft_txt . l:pos_txt
  let l:gap = max([1, &columns - strdisplaywidth(l:left) - strdisplaywidth(l:right)])
  let l:line = l:left . repeat(' ', l:gap) . l:right

  call setbufline(s:buf, 1, l:line)
  call prop_clear(1, 1, { 'bufnr': s:buf })

  call prop_add(1, 1, { 'length': strlen(l:mode_txt), 'type': l:info[1], 'bufnr': s:buf })
  if !empty(l:mod_txt)
    let l:mod_col = strlen(l:mode_txt . ' ' . l:name) + 1
    call prop_add(1, l:mod_col, { 'length': strlen(l:mod_txt), 'type': 'StatuslineModified', 'bufnr': s:buf })
  endif
  let l:right_col = strlen(l:left) + l:gap + 1
  if !empty(l:macro_txt)
    call prop_add(1, l:right_col, { 'length': strlen(l:macro_txt), 'type': 'StatuslineMacro', 'bufnr': s:buf })
  endif
  let l:icon_col = l:right_col + strlen(l:macro_txt)
  call prop_add(1, l:icon_col, { 'length': strlen(l:icon_txt), 'type': l:icon_data[1], 'bufnr': s:buf })

  call popup_show(s:win)
endfunction

function! s:hide_for_cmd() abort
  if s:style !=# 'floating'
    return
  endif
  if s:restore_timer != -1
    call timer_stop(s:restore_timer)
    let s:restore_timer = -1
  endif
  let s:hidden_for_cmd = 1
  if s:win != -1
    call popup_hide(s:win)
    redraw
  endif
endfunction

function! s:restore_now(...) abort
  let s:restore_timer = -1
  if s:style !=# 'floating' || mode(1) =~# '^c'
    return
  endif
  let s:hidden_for_cmd = 0
  call s:render_floating()
  redraw
endfunction

function! s:on_cmdline_leave() abort
  if s:style !=# 'floating'
    return
  endif
  let l:type = expand('<afile>')
  if l:type ==# ':'
    let s:restore_timer = timer_start(1200, function('s:restore_now'))
  else
    let s:restore_timer = timer_start(0, function('s:restore_now'))
  endif
endfunction

function! s:on_activity() abort
  if s:style !=# 'floating' || mode(1) =~# '^c'
    return
  endif
  if s:hidden_for_cmd && s:restore_timer != -1
    call timer_stop(s:restore_timer)
    let s:restore_timer = -1
    let s:hidden_for_cmd = 0
  endif
  call s:render_floating()
endfunction

" -----------------------------------------------------------------------------
"  Apply & persistent toggle
" -----------------------------------------------------------------------------
function! s:apply_style() abort
  set noshowmode
  if s:style ==# 'floating' && s:can_float
    set laststatus=0
    set noruler
    set noshowcmd
    set statusline=
    let s:hidden_for_cmd = 0
    call s:render_floating()
  else
    call s:close_popup()
    set laststatus=2
    set statusline=%!StatuslineRender()
  endif
  " apply_style() also runs while the plugin loads, i.e. before Vim enters the
  " alternate screen; a redraw! there paints the main screen and leaves
  " residue in the terminal after exit. Only redraw once Vim has started.
  if v:vim_did_enter
    redraw!
  endif
endfunction

function! StatuslineToggle() abort
  if !s:can_float
    echohl WarningMsg | echom 'Floating statusline requires Vim 8.2+ (+popupwin +textprop)' | echohl None
    return
  endif
  let s:style = (s:style ==# 'floating') ? 'normal' : 'floating'
  call s:save_style(s:style)
  call s:apply_style()
  if s:style ==# 'normal'
    echom 'Statusline: normal'
  endif
endfunction

command! StatuslineToggle call StatuslineToggle()

augroup StatuslinePlugin
  autocmd!
  autocmd VimEnter,BufEnter,BufWinEnter,BufWritePost,VimResized * call s:render_floating()
  autocmd CursorMoved,CursorMovedI,TextChanged,TextChangedI * call s:on_activity()
  autocmd ModeChanged * call s:on_activity()
  autocmd ColorScheme * call s:set_highlights() | call s:render_floating()
  autocmd CmdlineEnter * call s:hide_for_cmd()
  autocmd CmdlineLeave * call s:on_cmdline_leave()
  if exists('##RecordingEnter')
    autocmd RecordingEnter,RecordingLeave * if s:style ==# 'floating' | call s:render_floating() | else | redrawstatus | endif
  endif
augroup END

call s:apply_style()
