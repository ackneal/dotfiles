call plug#begin()
Plug 'morhetz/gruvbox'                   " color scheme https://github.com/morhetz/gruvbox
Plug 'jiangmiao/auto-pairs'              " auto close brackets/quotes https://github.com/jiangmiao/auto-pairs
Plug 'dense-analysis/ale'                " async lint and fix on save https://github.com/dense-analysis/ale
Plug 'airblade/vim-gitgutter'            " git diff in sign column https://github.com/airblade/vim-gitgutter
Plug 'vim-airline/vim-airline'           " status/tabline https://github.com/vim-airline/vim-airline
Plug 'vim-airline/vim-airline-themes'    " airline themes https://github.com/vim-airline/vim-airline-themes
Plug 'ludovicchabant/vim-gutentags'      " auto ctags (requires: brew install universal-ctags) https://github.com/ludovicchabant/vim-gutentags
Plug 'junegunn/fzf.vim'                  " fzf vim commands https://github.com/junegunn/fzf.vim
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }  " fzf binary https://github.com/junegunn/fzf
call plug#end()

" ── General ───────────────────────────────────────────────────────────────────
" Line numbers, auto-indent, show trailing spaces as ·, no swap files.
" C-h/C-l to navigate buffers, C-c to close current buffer.
set number
set autoindent
set list
set listchars=tab:\ \ ,trail:·
set cursorline
set expandtab
set history=100
set noswapfile

" buffer navigation: C-h prev, C-l next, C-c close
nnoremap <silent> <C-h> :bp <CR>
nnoremap <silent> <C-l> :bn <CR>
nnoremap <silent> <C-c> :bd <CR>

" ── Theme ─────────────────────────────────────────────────────────────────────
" gruvbox dark theme with 256 color support.
syntax on
set background=dark
set t_Co=256
colorscheme gruvbox

" ── Search ────────────────────────────────────────────────────────────────────
" Highlight matches, incremental search, case-insensitive unless pattern has uppercase.
set hlsearch
set incsearch
set ignorecase
set smartcase   " case-sensitive only when pattern contains uppercase

" ── Fold ──────────────────────────────────────────────────────────────────────
" Fold by indentation, default all open. Space to toggle fold under cursor.
set foldmethod=indent
set foldlevel=99
nnoremap <space> za

" ── Filetype indentation ──────────────────────────────────────────────────────
" Per-filetype indent rules: go uses tabs, py/php/json/js use 4 spaces, sh/yml/vue use 2 spaces.
au BufNewFile,BufRead *.go
        \ set noexpandtab

au BufNewFile,BufRead *.py
        \ set tabstop=4 |
        \ set softtabstop=4 |
        \ set shiftwidth=4 |
        \ set textwidth=79

au BufNewFile,BufRead *.php,*.json,*.js
        \ set tabstop=4 |
        \ set softtabstop=4 |
        \ set shiftwidth=4

au BufNewFile,BufRead *.sh,*.yml,*.vue
        \ set tabstop=2 |
        \ set softtabstop=2 |
        \ set shiftwidth=2

" ── Netrw ─────────────────────────────────────────────────────────────────────
" Built-in file explorer as a 25% sidebar tree. C-a to toggle open/close.
let g:netrw_banner=0
let g:netrw_liststyle=3       " tree view
let g:netrw_browse_split=4    " open file in previous window
let g:netrw_altv=1
let g:netrw_winsize=25
let g:netrw_list_hide='.*\.swp$,\(^\|\s\s\)\zs\.\S\+'

" C-a toggles netrw sidebar
nnoremap <silent> <C-a> :call NetrwToggle() <CR>
function! NetrwToggle()
        let i = bufnr("$")
        let wasOpen = 0
        while (i >= 1)
            if (getbufvar(i, "&filetype") == "netrw")
                silent exe "bwipeout " . i
                let wasOpen = 1
            endif
            let i-=1
        endwhile
    if !wasOpen
        silent Lexplore
    endif
endfunction

" ── Airline ───────────────────────────────────────────────────────────────────
" Powerline-style status bar with buffer tab list and buffer numbers shown.
set laststatus=2
set ttimeoutlen=50
let g:airline_powerline_fonts = 1
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#buffer_nr_show = 1
let g:airline_theme='papercolor'

" ── auto-pair ─────────────────────────────────────────────────────────────────
" Auto close brackets and quotes. FlyMode jumps over closing pairs on input.
let g:AutoPairsFlyMode = 1

" ── ALE ───────────────────────────────────────────────────────────────────────
" Async linting and auto-fix on save. Trims whitespace for all filetypes,
" goimports for Go, autopep8+isort for Python.
let g:ale_fixers = {
  \ '*': ['remove_trailing_lines', 'trim_whitespace'],
  \ 'go': ['goimports'],
  \ 'python': ['autopep8', 'isort']
\ }
let g:ale_fix_on_save = 1

" ── Gutentags ─────────────────────────────────────────────────────────────────
" Auto-generates and updates ctags in the background. Cache stored in ~/.cache/tags.
set statusline+=%{gutentags#statusline()}
let g:gutentags_cache_dir = expand('~/.cache/tags')

" ── fzf ───────────────────────────────────────────────────────────────────────
" Fuzzy file finder. C-f to open, ctrl-q to quickfix, ctrl-t/x/v to split.
" Colors follow current colorscheme. History saved to ~/.fzf-history.
nnoremap <silent> <C-f> :FZF <CR>

function! s:build_quickfix_list(lines)
  call setqflist(map(copy(a:lines), '{ "filename": v:val }'))
  copen
  cc
endfunction

let g:fzf_action = {
  \ 'ctrl-q': function('s:build_quickfix_list'),
  \ 'ctrl-t': 'tab split',
  \ 'ctrl-x': 'split',
  \ 'ctrl-v': 'vsplit'
\ }

let g:fzf_layout = { 'window': { 'width': 0.9, 'height': 0.6 } }

let g:fzf_colors =
\ { 'fg':      ['fg', 'Normal'],
  \ 'bg':      ['bg', 'Normal'],
  \ 'hl':      ['fg', 'Comment'],
  \ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
  \ 'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
  \ 'hl+':     ['fg', 'Statement'],
  \ 'info':    ['fg', 'PreProc'],
  \ 'border':  ['fg', 'Ignore'],
  \ 'prompt':  ['fg', 'Conditional'],
  \ 'pointer': ['fg', 'Exception'],
  \ 'marker':  ['fg', 'Keyword'],
  \ 'spinner': ['fg', 'Label'],
  \ 'header':  ['fg', 'Comment']
\ }

let g:fzf_history_dir = '~/.fzf-history'
