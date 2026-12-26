set noswapfile
set autoindent
set cindent
set shiftwidth=4
set relativenumber
set number
set numberwidth=5
"Things that make python programing easier
syntax on
filetype indent plugin on
set modeline
set background=dark
set ruler	

"ABBREVIATIONS
iabbrev shp #!/usr/bin/env python3
iabbrev shb #!/bin/bash
iabbrev shr #!/usr/bin/env R
iabbrev ini #!/usr/bin/env python3<cr><cr>__appname__ = '[App_name_here]'<cr>__author__ = 'Pablo Lechon (plechon@ucm.es)'<cr>__version__ = '0.0.1'<cr><cr>## IMPORTS ##<cr><cr>import sys<cr><cr>## CONSTANTS ##<cr><cr><cr>## FUNCTIONS ##<cr><cr>def main(argv):<cr>'''Main function'''<cr><cr>return 0<cr><cr>## CODE ##<cr><cr>if (__name__ == '__main__'):<cr>status = main(sys.argv)<cr>sys.exit(status)<cr> 
iabbrev sqares squares
iabbrev sqare square
iabbrev inic #include <stdio.h><cr>#include <stdlib.h><cr><cr>int main (void)<cr>{<cr><cr>return 0;<cr>}
iabbrev null NULL

autocmd FileType python :iabbrev <buffer> iff if :<left>
autocmd FileType r :iabbrev <buffer> iff if(){}<left><left><left>
"Leaders
let mapleader = ","
let localleader = "\\"

"MAPPINGS"
"Map the esc key to no operation to change habits
:inoremap <esc> <nop>
:inoremap kj <esc>
"Movement
"End and begining of current line
nnoremap <leader>L $a
nnoremap <leader>H 0i

"To move the current line up and down
noremap <leader>_ ddp
noremap <leader>- ddkkp

"Capitalize current word in normal and insert mode
nnoremap <leader><c-u> viwU
inoremap <leader><c-u> <esc>viwUea

"Inmediately entering and sourcing into vimrcfile
nnoremap <leader>ev :vsplit $MYVIMRC<cr>G
nnoremap <leader>sv :source $MYVIMRC<cr>

"Surround the cursor word with things
nnoremap <leader>" viw<esc>a"<esc>hbi"<esc>lel
nnoremap <leader>' viw<esc>a'<esc>hbi'<esc>lel
nnoremap <leader>( viw<esc>a)<esc>hbi(<esc>lel
nnoremap <leader>{ viw<esc>a}<esc>hbi{<esc>lel
nnoremap <leader>[ viw<esc>a]<esc>hbi[<esc>lel
"(,$ in normal mode wraps a whole math symbol such as \delta_c: see "Math symbols" below)

"Surround the visually selected word/region with things
vnoremap <leader>" <esc>a"<esc>`<i"<esc>`>
vnoremap <leader>) <esc>a)<esc>`<i(<esc>`>
vnoremap <leader>[ <esc>a]<esc>`<i[<esc>`>
vnoremap <leader>{ <esc>a}<esc>`<i{<esc>`>
vnoremap <leader>$ <esc>a$<esc>`<i$<esc>`>
vnoremap <leader>' <esc>a'<esc>`<i'<esc>`>

"comment current line for different filetypes
autocmd FileType tex,plaintex nnoremap <leader>c I%<esc>
autocmd FileType python,r,sh nnoremap <leader>c I#<esc>
"comment multiple lines
vnoremap <leader>c i#<esc>

"insert blank line below (,o) / above (,O), stay where you were and keep writing
nnoremap <leader>o mzo<esc>`za
nnoremap <leader>O mzO<esc>`za

"run .py, .r, .sh, .c, and .tex files
autocmd FileType r nnoremap <leader>r :w<cr>:!rscript '%'<cr>
autocmd FileType python nnoremap <leader>r :w<cr>:!python3 '%'<cr>
autocmd FileType sh nnoremap <leader>r :w<cr>:!bash '%'<cr>
"%:r prints the name of the file witout extension
autocmd FileType tex nnoremap <leader>r :w<cr>:w ! bash ~/Desktop/Imperial/CMEECourseWork/Week1/Code/CompileLaTex.sh '%:r'<cr>
"run a python program with arguments passed through the terminal
nnoremap <leader>a :w<cr>:!python3 '%' 

"change buffer quicker
nnoremap <leader>b :w<cr>:ls<cr>:b<space>
"change to previous buffer
nnoremap <leader>bb :w<cr>:ls<cr>:b<space>#<cr><cr>

"move between windows
nnoremap <leader>j <c-w>j
nnoremap <leader>k <c-w>k
nnoremap <leader>h <c-w>h
nnoremap <leader>l <c-w>l

"switch between normal mode and the terminal
tnoremap <esc> <c-w>n
nnoremap <leader>te <c-\>i 

"find and replace quickly
nnoremap <leader>fr :%s///gc<left><left><left><left>

"word count in latex
nnoremap <leader>wc :w !detex \| wc -w<cr>

"Insert name of current file
nnoremap <leader>cf "%p

"Insert date at the end of page with format
nnoremap <leader>d Go<CR>#### <C-R>=strftime("%b %d,%Y")<CR><Esc>o<CR>

"Git commands
nnoremap <leader>st :w ! git status<cr>
nnoremap <leader>am :! git add -A<cr> :! git commit -m ''<left>
nnoremap <leader>pu :w<cr>:! git push -u origin main<cr><cr>
nnoremap <leader>pd :w<cr>:! git add -A<cr>:! git commit -m '.'<cr>:! git push origin master<cr><cr>

"Save quickly (,w); in a LaTeX file also compile in the background with ~/vimrc/texbuild.sh
"and show its one-line result when done (:messages keeps it). A new ,w stops a running compile.
if !exists('s:texrun') | let s:texrun = 0 | let s:texjob = v:null | endif
function! s:TexDone(run, out)
    if a:run != s:texrun | return | endif
    let l:msg = empty(a:out) ? 'no output' : a:out[-1]
    redraw
    if l:msg !~# '^OK' | echohl ErrorMsg | endif
    echomsg 'LaTeX: ' . l:msg
    echohl None
endfunction
function! SaveAndCompile()
    write
    if &filetype !=# 'tex' && &filetype !=# 'plaintex' | return | endif
    if type(s:texjob) == v:t_job && job_status(s:texjob) ==# 'run'
        call job_stop(s:texjob)
    endif
    let s:texrun += 1
    let l:run = s:texrun
    let l:out = []
    let s:texjob = job_start(['bash', expand('~/vimrc/texbuild.sh'), expand('%:p')], {
        \ 'out_cb': {ch, line -> add(l:out, line)},
        \ 'close_cb': {ch -> s:TexDone(l:run, l:out)}})
    echo 'LaTeX: compiling...'
endfunction
nnoremap <silent> <leader>w :call SaveAndCompile()<cr>
inoremap <silent> <leader>w <esc>:call SaveAndCompile()<cr>

"Pick up files changed outside vim (Claude, auto-builds) when unmodified here;
",E forces a reload and throws away unsaved changes (same as :e!)
set autoread
augroup autoread_check
    au!
    autocmd FocusGained,BufEnter,CursorHold * silent! checktime
augroup END
nnoremap <leader>E :e!<cr>

"Prose (.tex, .md): j/k move by screen line through wrapped paragraphs;
"with a count (5j) they still move by real lines, matching relativenumber
"(also applied to files already open when the vimrc is re-sourced with ,sv)
function! s:ProseWrap()
    if index(['tex', 'plaintex', 'markdown'], &filetype) < 0 | return | endif
    nnoremap <buffer> <expr> j v:count ? 'j' : 'gj'
    nnoremap <buffer> <expr> k v:count ? 'k' : 'gk'
    xnoremap <buffer> <expr> j v:count ? 'j' : 'gj'
    xnoremap <buffer> <expr> k v:count ? 'k' : 'gk'
endfunction
augroup prose_wrap
    au!
    autocmd FileType,BufEnter * call s:ProseWrap()
augroup END
call s:ProseWrap()

"Math symbols: wrap one in $...$ with ,$
"  insert mode (.tex only): right after typing it, \delta_c,$ -> $\delta_c$ with the cursor after it
"  normal mode: on the symbol under the cursor
"A symbol runs back to the last space, ~ or $ (spaces inside {} don't count, an unclosed { like
"\caption{ stops it). Inside math ($...$, \[...\], equation, align...) nothing is wrapped:
"insert mode types ,$ as usual, normal mode does nothing.
function! s:InMath(lnum, col)
    return join(map(synstack(a:lnum, a:col), 'synIDattr(v:val, "name")')) =~# 'texMath'
endfunction
"0-based byte index where the symbol ending just before byte e of line s starts
function! s:SymStart(s, e)
    let l:depth = 0
    let l:i = a:e - 1
    while l:i >= 0
        let l:ch = a:s[l:i]
        if l:ch ==# '}'
            let l:depth += 1
        elseif l:ch ==# '{'
            if l:depth == 0 | break | endif
            let l:depth -= 1
        elseif l:depth == 0 && l:ch =~# '[ \t~$]'
            break
        endif
        let l:i -= 1
    endwhile
    let l:i += 1
    while l:i < a:e && index(['(', '[', '`', "'", '"'], a:s[l:i]) >= 0
        let l:i += 1
    endwhile
    return l:i
endfunction
"(runs as <Cmd>, i.e. after everything typed so far is in the line; an <expr> mapping can run
"before the last typed letter is inserted and wrap one character short)
function! s:WrapMathInsert()
    let l:s = getline('.')
    let l:e = col('.') - 1
    let l:b = s:SymStart(l:s, l:e)
    if l:b >= l:e || s:InMath(line('.'), l:b + 1)
        call setline('.', strpart(l:s, 0, l:e) . ',$' . strpart(l:s, l:e))
        call cursor(line('.'), l:e + 3)
        return
    endif
    call setline('.', strpart(l:s, 0, l:b) . '$' . strpart(l:s, l:b, l:e - l:b) . '$' . strpart(l:s, l:e))
    call cursor(line('.'), l:e + 3)
endfunction
function! s:WrapMathNormal()
    let l:s = getline('.')
    let l:c = col('.') - 1
    if l:s[l:c] =~# '[ \t~$]' | return | endif
    let l:depth = 0
    let l:e = l:c
    while l:e < len(l:s)
        let l:ch = l:s[l:e]
        if l:ch ==# '{'
            let l:depth += 1
        elseif l:ch ==# '}'
            if l:depth == 0 | break | endif
            let l:depth -= 1
        elseif l:depth == 0 && l:ch =~# '[ \t~$]'
            break
        endif
        let l:e += 1
    endwhile
    while l:e > l:c + 1 && index(['.', ',', ';', ':', '!', '?', ')', ']', "'", '"'], l:s[l:e - 1]) >= 0
        let l:e -= 1
    endwhile
    let l:b = s:SymStart(l:s, l:e)
    if l:b > l:c || l:b >= l:e
        return
    endif
    if s:InMath(line('.'), l:b + 1)
        echo 'already in math'
        return
    endif
    call setline('.', strpart(l:s, 0, l:b) . '$' . strpart(l:s, l:b, l:e - l:b) . '$' . strpart(l:s, l:e))
    call cursor(line('.'), l:e + 2)
endfunction
nnoremap <silent> <leader>$ :call <SID>WrapMathNormal()<cr>
function! s:TexMaps()
    if index(['tex', 'plaintex'], &filetype) < 0 | return | endif
    inoremap <buffer> <leader>$ <Cmd>call <SID>WrapMathInsert()<CR>
endfunction
augroup tex_maps
    au!
    autocmd FileType,BufEnter * call s:TexMaps()
augroup END
call s:TexMaps()


"Insert a trace quickly"
nnoremap <S-d> oimport ipdb; ipdb.set_trace(context = 20)<Esc>
"Bring bottom line next to current line"
nnoremap <leader>u j0whvk$d
"Draw a gray margin line"
augroup python
    au!
    autocmd FileType python set colorcolumn=80 
    highlight ColorColumn ctermbg=lightgrey guibg=lightgrey
augroup END

augroup c
    au!
    autocmd FileType c set colorcolumn=80 
    highlight ColorColumn ctermbg=lightgrey guibg=lightgrey
augroup END
