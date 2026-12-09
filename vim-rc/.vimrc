" 1. Detect OS if not already set
if !exists("g:os")
    if has("win64") || has("win32") || has("win16")
        let g:os = "Windows"
    elseif executable('uname')
        let uname_output = system('uname')
        if uname_output =~? 'MINGW' || uname_output =~? 'CYGWIN' || uname_output =~? 'MSYS'
            let g:os = "Windows"
        elseif uname_output =~? 'Darwin'
            let g:os = "MacOS"
        else
            let g:os = substitute(system('uname'), '\n', '', '')
        endif
    endif
endif

" 2. Set paths and shell depending on OS
if g:os ==# 'Windows'
    " On Windows, the default user runtime directory is ~/vimfiles
    let g:vimdir = expand('~/vimfiles')
    if empty($CMDER_ROOT) && isdirectory("C:\cmder")
        let $CMDER_ROOT= "C:\cmder"
    endif

    if !empty($CMDER_ROOT)
        set shell=$CMDER_ROOT\\cmder_wrapper.cmd
        " set shell=$CMDER_ROOT\vendor\bin\vscode_init.cmd
        set shellcmdflag=/c  " Ensures :!commands work properly
        set shellxquote=     " Avoids wrapping commands in quotes
        set shellquote=      " Disables quote escaping
        set noshellslash
    else
        set shell = 'C:\Windows\System32\cmd.exe'
    endif
else
    " On Unix-like systems, it's typically ~/.vim
    let g:vimdir = expand('~/.vim')
    if g:os ==# 'MacOS'
        set shell=/bin/zsh
    else
        set shell=/bin/bash
    endif
endif
" Detect WSL (only meaningful if we're on Linux)
let g:is_wsl = 0
if g:os ==# 'Linux'
    if exists('$WSL_DISTRO_NAME') || filereadable('/proc/version') && readfile('/proc/version')[0] =~? 'microsoft'
        let g:is_wsl = 1
    endif
endif

""""""""""""""""""""""""
" Plugins (vim-plug) """
""""""""""""""""""""""""
call plug#begin(g:vimdir . '/plugged')
" Plugin list
" Plug 'sheerun/vim-polyglot'
Plug 'instant-markdown/vim-instant-markdown', {'for': 'markdown', 'do': 'yarn install'}
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-rhubarb'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-vinegar'
Plug 'tpope/vim-dispatch'
Plug 'tpope/vim-sleuth'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-tbone'
Plug 'tpope/vim-unimpaired'
Plug 'tpope/vim-rsi'
Plug 'junegunn/vim-peekaboo'
Plug 'junegunn/vim-easy-align'
Plug 'junegunn/goyo.vim'
Plug 'junegunn/fzf'
" Couldn't get it to work
" Plug 'yegappan/lsp'
Plug 'prabirshrestha/vim-lsp'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'mattn/vim-lsp-settings'
Plug 'airblade/vim-gitgutter'
Plug 'junegunn/fzf.vim'
" fzf-utils (:FdFiles, :Grep, :RgRaw) adds commands under its own names and
" redefines none of fzf.vim's, so its order doesn't matter.
Plug 'vimoured/fzf-utils'
Plug 'vimoured/project-detect'
Plug 'vimoured/dispatch-extras'
Plug 'vimoured/pytest.vim'
Plug 'vimoured/buffer-tools'
Plug 'vimoured/qf-tools'
Plug 'vimoured/text-tools'
Plug 'vimoured/glow-preview'
" reveal.js decks with Quarto: live preview in the background (:SlidesLog
" shows its output, in a vim-draft scratch), render, open
Plug 'vimoured/quarto-slides'
" Where plugins work and keep their files (saved comments, prompts, saved
" lists), per repository
Plug 'vimoured/vim-place'
" Drafts: a plugin's (:CommentDraft, :AiDraft, replies) or your own scratch
" (:Scratch); :DraftSave keeps one as a file, :Drafts lists them
Plug 'vimoured/vim-draft'
" The lists at the bottom (:PRs, :Threads, :Compares, :BranchCommits,
" :AiReviews), all with the same keys: dd removes, / filters, r
" refreshes, q closes
Plug 'vimoured/vim-lists'
" The format review comments are saved in (fugitive-extras' :CommentsSave, and
" the agent's #agent_comments)
Plug 'vimoured/vim-review'
" Review marks, TODO(review[:topic]) comments in the code: ]r / [r move
" between them, <leader>cm adds one, :ReviewMarks [topic] lists them
Plug 'vimoured/review-marks'
Plug 'vimoured/fugitive-extras'
Plug 'vimoured/gh-extras'
Plug 'vimoured/vim-prompts'
" requires dependency installation using npm install -g livedown
" Plug 'shime/vim-livedown'
" Plug 'drewtempelmeyer/palenight.vim'
Plug 'danilo-augusto/vim-afterglow'
call plug#end()

" Add netrw via packadd
if exists(':packadd')
  silent! packadd netrw
endif

" Leader keys. The local leader starts the keys of a kind of buffer (test
" files and pytest.vim's test lists, markdown), so it is the same in all
let mapleader = " "
let maplocalleader = "_"

" fzf's Vim plugin comes from Plug 'junegunn/fzf' above. README-VIM offers
" Homebrew's copy as an alternative, not an addition: added here it sits after
" plugged/fzf in rtp and stops at the g:loaded_fzf guard.
" if isdirectory('/opt/homebrew/opt/fzf')
"     set rtp+=/opt/homebrew/opt/fzf
" endif

" Vim sources the rest after this file, from the runtimepath:
"   plugin/options.vim, clipboard.vim   Vim and UI options
"   plugin/<name>.vim                   plugin settings
"   plugin/commands.vim                 commands
"   plugin/autocommands.vim             autocommands
"   after/plugin/keymaps.vim            keymaps, after every plugin
"   after/plugin/local.vim              ~/.vim.local and .vim.custom, last
