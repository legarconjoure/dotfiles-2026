""""""""""""""""""""""""""""""""""""""""
" Enable fast editing/reloading of vimrc
""""""""""""""""""""""""""""""""""""""""
" mapleader
let mapleader = ","
" Fast reloading of the vimrc
map <silent> <leader>ss :source ~/.vimrc<cr>
" Fast editing of vimrc
map <silent> <leader>ee :e ~/.vimrc<cr>
" reload vimrc when it's edited
autocmd! bufwritepost .vimrc source ~/.vimrc

""""Vundle
set nocompatible              " be iMproved, required
filetype off                  " required

" let vim-plug manage Vundle, required
" Plugin 'VundleVim/Vundle.vim'

call plug#begin('~/.vim/plugged')

" plugins
Plug 'vim-scripts/taglist.vim'
"Plug 'ycm-core/YouCompleteMe', { 'do': 'python3 install.py --clangd-completer' }
Plug 'IN3D/vim-raml'
Plug 'vim-scripts/indentpython.vim'
"Plug 'SirVer/ultisnips'
Plug 'honza/vim-snippets'
Plug 'scrooloose/nerdtree'
Plug 'vim-ruby/vim-ruby'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-commentary'
Plug 'easymotion/vim-easymotion'
Plug 'ctrlpvim/ctrlp.vim'
Plug 'cocopon/iceberg.vim'
Plug 'tell-k/vim-autopep8'
Plug 'ludovicchabant/vim-gutentags'

autocmd FileType ruby,eruby let g:rubycomplete_buffer_loading = 1
autocmd FileType ruby,eruby let g:rubycomplete_classes_in_global = 1
autocmd FileType ruby,eruby let g:rubycomplete_rails = 1

call plug#end()

filetype plugin indent on    " required

" snipMate and YCM conflicts on tab key so disable tab for YCM.
" let g:ycm_key_list_select_completion = []

"""""""""""""""""""""""""""""""""""""""""
" vim basic config
"""""""""""""""""""""""""""""""""""""""""
color iceberg
set encoding=utf-8
set nocompatible " don't come in vi mode
set gfn=Monaco:h13
syntax on
set tabstop=4
set shiftwidth=4
set expandtab
filetype on
filetype plugin on
filetype indent on
map <leader>w :w!<cr>
"open help for the word under cursor
map <leader>h :help <c-r><c-w><cr> 
"grep word in current doc
map <leader>f :vimgrep <c-r><c-w> %<cr> :copen<cr>
"grep word in current dir
map <leader>F :vimgrep <c-r><c-w> *<cr> :copen<cr>
"cn&cp is very useful
map <leader>cn :cn<cr>
map <leader>cp :cp<cr>
nmap <Leader>r :NERDTreeFocus<cr>R<c-w><c-p>
set ruler "always show current pos
set number "line number on
set dir=~/.vim/.swp
"set smartindent
set nowrap

" search options
set ignorecase
set smartcase
set hls
set incsearch

set nolazyredraw
set magic
set showmatch
set wildmenu

set splitbelow
set splitright
set cursorline

"""""""""""""""""""""""""""""""""""""""""
" session management
"""""""""""""""""""""""""""""""""""""""""
set sessionoptions+=slash
set sessionoptions+=unix
set sessionoptions-=curdir
set sessionoptions+=sesdir

""""""""""""""""""""""""""""""""""""""""
" moving around
""""""""""""""""""""""""""""""""""""""""
" smart way to move btw. windows
map <C-j> <C-w>j
map <C-h> <C-w>h
map <C-k> <C-w>k
map <C-l> <C-w>l

" btw. tabs
nmap <C-Tab> :tabn<cr>
nmap <leader>n :tabn<cr>
nmap <leader>p :tabp<cr>
nmap <leader>tf :tabfirst<cr>
nmap <leader>tl :tablast<cr>

nmap <leader>q :q<cr>
nmap <C-A> ggVG

"""""""""""""""""""""""""""""""""""""""""
" highlight current line
"""""""""""""""""""""""""""""""""""""""""
"if v:version > 700
"	set cursorline
"	hi CursorLine guibg=#94b2ce
"endif

"""""""""""""""""""""""""""""""""""""""""
" my filetype
"""""""""""""""""""""""""""""""""""""""""
"so $VIMRUNTIME/myfiletype.vim

" HTML Tidy, http://tidy.sourceforge.net/
 " select xml text to format and hit ,x
vmap ,x :!tidy -q -i -xml<CR>

" For VimWiki
let wiki = {}
let wiki.nested_syntaxes = {'python': 'python',
                            \'c++': 'cpp',
                            \'java': 'java'}
let g:vimwiki_list = [wiki]

if has("autocmd")
  autocmd Filetype java setlocal omnifunc=javacomplete#Complete
  autocmd FileType js setlocal shiftwidth=2 tabstop=2 sts=2 expandtab autoindent
endif

autocmd! bufread *.jad set filetype=java

"""""""
"YCM
"""""""
let g:ycm_autoclose_preview_window_after_completion=1
map <leader>g  :YcmCompleter GoToDefinitionElseDeclaration<CR>

""""""
"ultisnips
""""""
let g:UltiSnipsExpandTrigger="<c-x>"
let g:UltiSnipsJumpForwardTrigger="<c-b>"
let g:UltiSnipsJumpBackwardTrigger="<c-z>"
let g:UltiSnipsSnippetDirectories=["UltiSnips", "my-snippets/UltiSnips"]

""""""
"nerd tree
"'"""
let g:NERDTreeWinSize = 20 

" TagList Plugin Configuration
let Tlist_GainFocus_On_ToggleOpen = 1
let Tlist_Close_On_Select = 1
let Tlist_Use_Right_Window = 1
let Tlist_File_Fold_Auto_Close = 1
map <F7> :TlistToggle<CR>

"""Swift
autocmd FileType swift imap <buffer> <C-k> <Plug>(autocomplete_swift_jump_to_placeholder)
autocmd BufNewFile,BufRead *.swift set filetype=swift


"set statusline=%<%f\ %h%m%r%{kite#statusline()}%=%-14.(%l,%c%V%)\ %P
"set laststatus=2

"""Pymode

" Show doc
let g:pymode_doc = 1
let g:pymode_doc_bind = 'K'

" Support vim motion
let g:pymode_motion = 1

" Lint
let g:pymode_lint = 1
let g:pymode_lint_on_write = 1
let g:pymode_lint_message = 1
let g:pymode_lint_checkers = ['pep8', 'pylint']

let g:pymode_options_max_line_length = 100
let g:pymode_lint_options_pep8 =
    \ {'max_line_length': g:pymode_options_max_line_length}


" Foxberry (light Nord)
if has('termguicolors')
  set termguicolors
  set background=light
  colorscheme foxberry
endif
