let g:airline#extensions#tabline#formatter = 'unique_tail_improved'
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#left_sep = ' '
let g:airline#extensions#tabline#left_alt_sep = '|'
" let g:airline#extensions#branch#format = 2
let g:airline_powerline_fonts = 1
let g:airline_section_warning = ''
let g:airline_section_error = ''
let g:airline#extensions#hunks#enabled = 0
" let g:airline#extensions#fugitiveline#enabled = 0
" let g:airline_stl_path_style = 'short'
" let g:airline_section_c_only_filename = 1
" let g:airline_section_z = '%p%% %l/%L:%v'
let g:airline#extensions#default#layout = [
    \ [ 'a', 'b', 'c' ],
    \ [ 'x', 'z' ]
    \ ]
" GLUE while yoj's glue mode is on (after/plugin/keymaps.vim); terminal
" windows take their own section z, here airline's default with GLUE added
let g:airline_section_z_term = '%{get(g:, "glue_mode") ? "GLUE " : ""}'
      \ . '%#__accent_bold#%{g:airline_symbols.linenr}%2l%#__restore__#'
      \ . '%#__accent_bold#/%L%{g:airline_symbols.maxlinenr}%#__restore__#'
let g:airline_section_z = '%{get(g:, "glue_mode") ? "GLUE " : ""}%p%%%#__accent_bold#%{g:airline_symbols.linenr}%2l%#__restore__#%#__accent_bold#/%L%{g:airline_symbols.maxlinenr}%#__restore__#%#__accent_bold'
