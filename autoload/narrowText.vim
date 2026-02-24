
function! narrowText#CheckForRecovery()
    let l:hidden_file = expand('%:p:h') . '/.' . expand('%:p:t') . '.wide'
    
    if filereadable(l:hidden_file)
        echohl ErrorMsg
        echo "WARNING: Orphaned hidden file detected (possible crash)!"
        echohl None
        
        let l:choice = confirm("Restore content from .wide file?", "&Yes\n&No", 1)
        if l:choice == 1
            " Manually set state to allow Widen to run
            let b:is_narrowed = 1
            let b:top_line_count = 0 " Recovery assumes full restoration
            let b:bottom_line_count = 0
            call narrowText#Widen()
            echo "Recovery successful."
        endif
    endif
endfunction


function! narrowText#Narrow() range
    if get(b:, 'is_narrowed', 0)
        echohl WarningMsg | echo "Already narrowed! Widen first." | echohl None
        return
    endif

    " 1. Construct the hidden filename: /path/to/.filename.ext.wide
    let l:dir = expand('%:p:h')
    let l:tail = expand('%:p:t')
    let l:hidden_file = l:dir . '/.' . l:tail . '.wide'

    let l:total_lines = line('$')

    " 2. Store counts (Range defaults to current line if not in visual mode)
    let b:top_line_count = a:firstline - 1
    let b:bottom_line_count = l:total_lines - a:lastline

    " 3. Save and Narrow
    execute 'silent write! ' . fnameescape(l:hidden_file)

    if b:bottom_line_count > 0
        execute (a:lastline + 1) . ',$delete _'
    endif
    if b:top_line_count > 0
        execute '1,' . b:top_line_count . 'delete _'
    endif

    let b:is_narrowed = 1
    " Update this inside your narrowText#Narrow() function after setting b:is_narrowed = 1
setlocal statusline=%{narrowText#Status()}%f\ %m\ %r\ %=%l/%L\ %p%%
    setlocal modified
    echo "Narrowed " . (a:firstline == a:lastline ? "current line" : "selection") . "."
endfunction

function! narrowText#Widen()
    if !get(b:, 'is_narrowed', 0) | return | endif
    " 1. Save current cursor position in the NARROWED view
let l:save_cursor = getpos(".")
let l:save_window_view = winsaveview() " Captures scroll position, folds, etc.

    " Use the same naming logic to find the file
    let l:hidden_file = expand('%:p:h') . '/.' . expand('%:p:t') . '.wide'

    if !filereadable(l:hidden_file) | echoerr "Backup missing!" | return | endif

    let l:original_lines = readfile(l:hidden_file)
        " Recovery Fallback: If counts are missing, assume we want the whole hidden file


if !exists('b:top_line_count') || !exists('b:bottom_line_count')
        silent %delete _
        call setline(1, l:original_lines)
    else

    let l:new_content = getline(1, '$')
    let l:orig_total = len(l:original_lines)

    " 2. Reconstruct the parts
    let l:top_part = b:top_line_count > 0 ? l:original_lines[0 : b:top_line_count - 1] : []
    let l:bottom_start_idx = l:orig_total - b:bottom_line_count
    let l:bottom_part = b:bottom_line_count > 0 ? l:original_lines[l:bottom_start_idx : ] : []

    " 3. Replace buffer content
    silent %delete _
    call setline(1, l:top_part + l:new_content + l:bottom_part)
    endif

    " 4. Adjust the saved cursor position
    " We add b:top_line_count to the line number (index 1 in getpos list)

    let l:save_cursor[1] += b:top_line_count
    call setpos('.', l:save_cursor)

    " Adjust window top-line (topline is the first line visible in the window)
let l:save_window_view.lnum += b:top_line_count
    let l:save_window_view.topline += b:top_line_count
    call winrestview(l:save_window_view)

    call delete(l:hidden_file)
    let b:is_narrowed = 0
    silent update
    setlocal statusline=
    echo "Widened and restored."
endfunction

function! narrowText#Status()
" %#GroupName# starts the highlight, %* resets it
    return get(b:, 'is_narrowed', 0) ? '%#HidetextWarning#[NARROWED]%* ' : ''
endfunction

