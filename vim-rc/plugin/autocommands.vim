" Understand jsconc
autocmd FileType json syntax match Comment +\/\/.\+$+

" Make sure all types of requirements.txt files get syntax highlighting.
autocmd BufNewFile,BufRead requirements*.txt set ft=python

" Make sure .aliases, .bash_aliases and similar files get syntax highlighting.
autocmd BufNewFile,BufRead .*aliases* set ft=sh

autocmd BufReadPost fugitive://* set bufhidden=delete

" A terminal's program gets the window's full width, but Terminal-Normal mode
" draws the number and sign columns too, which pushed the ends of its lines
" out of view. Leave both out, and wrap what a narrower window can't fit.
autocmd TerminalWinOpen * setlocal nonumber signcolumn=no wrap
