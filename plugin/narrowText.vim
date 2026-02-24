if exists('g:loaded_hidetext') | finish | endif
let g:loaded_hidetext = 1

command! -range NarrowToSelection <line1>,<line2>call narrowText#Narrow()
command! Widen call narrowText#Widen()

nnoremap <silent> <Plug>(HideTextNarrow) :NarrowToSelection<CR>
vnoremap <silent> <Plug>(HideTextNarrow) :NarrowToSelection<CR>
nnoremap <silent> <Plug>(HideTextWiden)  :Widen<CR>

if !hasmapto('<Plug>(HideTextNarrow)')
    map <unique> <leader>- <Plug>(HideTextNarrow)
endif
if !hasmapto('<Plug>(HideTextWiden)')
    map <unique> <leader>+ <Plug>(HideTextWiden)
endif

augroup HideTextAuto
    autocmd!
    " autocmd BufWritePre * if get(b:, 'is_narrowed', 0) | call narrowText#Widen() | endif
    autocmd QuitPre     * if get(b:, 'is_narrowed', 0) | call narrowText#Widen() | endif
    autocmd BufReadPost * call narrowText#CheckForRecovery()
augroup END


" Define a 'HidetextWarning' highlight group (Bold Red)
highlight default HidetextWarning ctermfg=Red cterm=bold guifg=#ff0000 gui=bold

