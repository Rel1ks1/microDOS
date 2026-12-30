[org 0x0000]
[bits 16]

start:
    cli
    cld
    mov [cs:boot_drive], dl
    mov ax, 0x1000
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0xFF00
    sti

    call clear_dir_buffer
    call set_theme_black
    call clear_screen
    call boot_menu

; =============================================
; BOOT MENU
; =============================================

boot_menu:
    push ax
    push bx
    push cx
    push dx
    push si

    mov byte [menu_selected], 0

.menu_loop:
    call clear_screen
    call menu_draw

    xor ax, ax
    int 0x16

    cmp al, 27
    je .go_visual
    cmp ah, 0x48
    je .up
    cmp ah, 0x50
    je .down
    cmp al, 0x0d
    je .select
    jmp .menu_loop

.up:
    cmp byte [menu_selected], 0
    je .menu_loop
    dec byte [menu_selected]
    jmp .menu_loop

.down:
    cmp byte [menu_selected], 1
    je .menu_loop
    inc byte [menu_selected]
    jmp .menu_loop

.select:
    cmp byte [menu_selected], 0
    je .go_visual
    call clear_screen
    mov si, banner
    call print_string
    call run_autoexec
    call shell
    jmp .menu_loop

.go_visual:
    call do_visual16
    jmp .menu_loop

.exit:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

menu_draw:
    push si
    call clear_screen

    mov si, menu_top
    call print_string
    mov si, menu_title
    call print_string
    mov si, menu_sep
    call print_string

    cmp byte [menu_selected], 0
    jne .item1_normal
    mov si, menu_item1_sel
    call print_string
    jmp .item2
.item1_normal:
    mov si, menu_item1
    call print_string

.item2:
    cmp byte [menu_selected], 1
    jne .item2_normal
    mov si, menu_item2_sel
    call print_string
    jmp .done
.item2_normal:
    mov si, menu_item2
    call print_string

.done:
    mov si, menu_bot
    call print_string
    mov si, menu_hint
    call print_string
    pop si
    ret

; =============================================
; CLEAR DIR BUFFER
; =============================================
clear_dir_buffer:
    push ax
    push cx
    push di
    mov di, fs_dir_buffer
    mov cx, 512
    xor al, al
    rep stosb
    pop di
    pop cx
    pop ax
    ret

; =============================================
; THEME
; =============================================

theme_color db 0x0F
theme_bg    db 0x00

set_theme_white:
    mov byte [theme_color], 0x70
    mov byte [theme_bg], 0x07
    ret

set_theme_black:
    mov byte [theme_color], 0x0F
    mov byte [theme_bg], 0x00
    ret

; =============================================
; CORE I/O
; =============================================

print_char_al:
    push ax
    push bx
    push cx
    push dx
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_string:
    push ax
    push bx
    push cx
    push dx
    push si
.loop:
    lodsb
    or al, al
    jz .done
    cmp al, 0x0d
    je .cr
    cmp al, 0x0a
    je .lf
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    jmp .loop
.cr:
    mov ah, 0x03
    mov bh, 0
    int 0x10
    mov dl, 0
    mov ah, 0x02
    int 0x10
    jmp .loop
.lf:
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dh
    cmp dh, 25
    jb .set_cursor
    push ax
    push bx
    push cx
    push dx
    mov ax, 0x0601
    mov bh, [theme_color]
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov dh, 24
    pop dx
    pop cx
    pop bx
    pop ax
.set_cursor:
    mov ah, 0x02
    mov bh, 0
    int 0x10
    jmp .loop
.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_attr:
    push ax
    push bx
    push cx
    push dx
    push si
.loop:
    lodsb
    or al, al
    jz .done
    cmp al, 0x0d
    je .cr
    cmp al, 0x0a
    je .lf
    mov ah, 0x09
    mov bh, 0
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    jmp .loop
.cr:
    mov ah, 0x03
    mov bh, 0
    int 0x10
    mov dl, 0
    mov ah, 0x02
    int 0x10
    jmp .loop
.lf:
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dh
    cmp dh, 25
    jb .set_cursor
    push ax
    push bx
    push cx
    push dx
    mov ax, 0x0601
    mov bh, 0x07
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov dh, 24
    pop dx
    pop cx
    pop bx
    pop ax
.set_cursor:
    mov ah, 0x02
    mov bh, 0
    int 0x10
    jmp .loop
.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

clear_screen:
    push ax
    push bx
    push cx
    push dx
    mov ax, 0x0600
    mov bh, [theme_color]
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov ah, 0x02
    xor bh, bh
    xor dx, dx
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    ret

newline:
    push si
    mov si, crlf
    call print_string
    pop si
    ret

read_line:
    push ax
    push bx
    push dx
    push di
    push cx
    xor cx, cx
    mov di, input_buffer
.loop:
    xor ax, ax
    int 0x16
    cmp al, 0x0d
    je .enter
    cmp al, 0x08
    je .backspace
    cmp ah, 0x48
    je .history_up
    cmp ah, 0x50
    je .history_down
    cmp al, 0
    je .loop
    cmp cl, 63
    jae .loop
    stosb
    inc cx
    push ax
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    push cx
    mov cx, 1
    int 0x10
    pop cx
    pop ax
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    jmp .loop
.history_up:
    ; clear current line on screen
.hu_clear:
    cmp cx, 0
    je .hu_copy
    dec cx
    dec di
    mov ah, 0x03
    mov bh, 0
    int 0x10
    dec dl
    mov ah, 0x02
    int 0x10
    mov ax, 0x0920
    mov bh, 0
    mov bl, [theme_color]
    push cx
    mov cx, 1
    int 0x10
    pop cx
    jmp .hu_clear
.hu_copy:
    mov di, input_buffer
    mov si, hist_buf
    xor cx, cx
.hu_loop:
    lodsb
    cmp al, 0
    je .loop
    cmp cl, 63
    jae .loop
    stosb
    inc cx
    push ax
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    push cx
    mov cx, 1
    int 0x10
    pop cx
    pop ax
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    jmp .hu_loop
.history_down:
.hd_clear:
    cmp cx, 0
    je .loop
    dec cx
    dec di
    mov ah, 0x03
    mov bh, 0
    int 0x10
    dec dl
    mov ah, 0x02
    int 0x10
    mov ax, 0x0920
    mov bh, 0
    mov bl, [theme_color]
    push cx
    mov cx, 1
    int 0x10
    pop cx
    jmp .hd_clear
.backspace:
    cmp cx, 0
    je .loop
    dec cx
    dec di
    mov byte [di], 0
    mov ah, 0x03
    mov bh, 0
    int 0x10
    dec dl
    mov ah, 0x02
    int 0x10
    mov ax, 0x0920
    mov bh, 0
    mov bl, [theme_color]
    push cx
    mov cx, 1
    int 0x10
    pop cx
    jmp .loop
.enter:
    xor al, al
    stosb
    ; save to history if not empty
    cmp byte [input_buffer], 0
    je .no_hist
    push si
    push di
    push cx
    mov si, input_buffer
    mov di, hist_buf
    mov cx, 64
.hc:
    lodsb
    stosb
    cmp al, 0
    je .hc_done
    loop .hc
.hc_done:
    pop cx
    pop di
    pop si
.no_hist:
    call newline
    pop cx
    pop di
    pop dx
    pop bx
    pop ax
    ret

strcmp:
    push si
    push di
    push ax
.loop:
    mov al, [si]
    mov ah, [di]
    cmp al, ah
    jne .no
    test al, al
    jz .match
    inc si
    inc di
    jmp .loop
.match:
    stc
    jmp .done
.no:
    clc
.done:
    pop ax
    pop di
    pop si
    ret

starts_with:
    push si
    push di
    push ax
.loop:
    mov al, [di]
    test al, al
    jz .match
    mov al, [si]
    cmp al, [di]
    jne .no
    inc si
    inc di
    jmp .loop
.match:
    stc
    jmp .done
.no:
    clc
.done:
    pop ax
    pop di
    pop si
    ret

print_hex:
    push ax
    push cx
    mov cl, 4
    shr al, cl
    call print_nibble
    pop cx
    pop ax
    push ax
    and al, 0x0f
    call print_nibble
    pop ax
    ret

print_nibble:
    push ax
    push bx
    push cx
    push dx
    add al, '0'
    cmp al, '9'
    jle .digit
    add al, 7
.digit:
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_number_ax:
    push ax
    push bx
    push cx
    push dx
    mov bx, 10
    xor cx, cx
    cmp ax, 0
    jne .convert
    mov al, '0'
    push ax
    push bx
    push cx
    push dx
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    jmp .done
.convert:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz .convert
.print:
    pop dx
    add dl, '0'
    mov al, dl
    push ax
    push bx
    push cx
    push dx
    mov ah, 0x09
    mov bh, 0
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    loop .print
.done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

copy_string:
    push ax
.loop:
    lodsb
    stosb
    test al, al
    jnz .loop
    pop ax
    ret

; =============================================
; FILE SYSTEM
; =============================================

lba_to_chs:
    push bx
    push bp
    xor dx, dx
    cmp byte [boot_drive], 0x80
    jae .hdd
    mov bx, 18
    mov bp, 2
    jmp .calc
.hdd:
    mov bx, 63
    mov bp, 16
.calc:
    div bx
    inc dl
    mov cl, dl
    xor dx, dx
    div bp
    mov dh, dl
    mov ch, al
    pop bp
    pop bx
    ret

read_sector_lba:
    push ax
    push bx
    push cx
    push dx
    call lba_to_chs
    mov ah, 0x02
    mov al, 1
    mov dl, [boot_drive]
    int 0x13
    pop dx
    pop cx
    pop bx
    pop ax
    ret

write_sector_lba:
    push ax
    push bx
    push cx
    push dx
    call lba_to_chs
    mov ah, 0x03
    mov al, 1
    mov dl, [boot_drive]
    int 0x13
    pop dx
    pop cx
    pop bx
    pop ax
    ret

fs_load_dir:
    push ax
    push bx
    push cx
    push di
    mov di, fs_dir_buffer
    mov cx, 512
    xor al, al
    rep stosb
    mov ax, 1
    mov bx, fs_dir_buffer
    call read_sector_lba
    pop di
    pop cx
    pop bx
    pop ax
    ret

fs_save_dir:
    mov ax, 1
    mov bx, fs_dir_buffer
    call write_sector_lba
    ret

fs_match_name:
    push cx
    push si
    push di
    mov cx, 11
.m_loop:
    mov al, [si]
    mov ah, [di]
    or al, al
    jnz .cmp_direct
    cmp ah, ' '
    je .adv_di
    cmp ah, 0
    je .adv_di
    jmp .no_match
.adv_di:
    inc di
    jmp .check_end
.cmp_direct:
    cmp al, ah
    jne .no_match
    inc si
    inc di
.check_end:
    loop .m_loop
    stc
    jmp .m_done
.no_match:
    clc
.m_done:
    pop di
    pop si
    pop cx
    ret

do_dir:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call fs_load_dir
    jc .err
    mov si, fs_dir_title
    call print_string
    mov di, fs_dir_buffer
    mov cx, 32
    xor dx, dx
.loop:
    cmp byte [di + 15], 1
    jne .skip
    inc dx
    push cx
    mov cx, 11
    mov si, di
.pname:
    lodsb
    or al, al
    jz .pspace
    call print_char_al
    jmp .pcont
.pspace:
    mov al, ' '
    call print_char_al
.pcont:
    loop .pname
    pop cx
    mov si, fs_col_sep
    call print_string
    mov ax, [di + 13]
    call print_number_ax
    mov si, fs_bytes_lbl
    call print_string
.skip:
    add di, 16
    dec cx
    jnz .loop
    test dx, dx
    jnz .done
    mov si, fs_empty_lbl
    call print_string
    jmp .done
.err:
    mov si, fs_err_read
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_type:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, fs_prompt_name
    call print_string
    call read_line
    cmp byte [input_buffer], 0
    je .done
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
.search:
    cmp byte [di + 15], 1
    jne .next_search
    push cx
    push di
    mov si, input_buffer
    call fs_match_name
    pop di
    pop cx
    jc .found
.next_search:
    add di, 16
    dec cx
    jnz .search
    mov si, fs_not_found
    call print_string
    jmp .done
.found:
    mov ax, [di + 11]
    mov bx, fs_file_buffer
    call read_sector_lba
    jc .disk_err
    inc ax
    add bx, 512
    call read_sector_lba
    mov si, [di + 13]
    cmp si, 1023
    jbe .term_ok
    mov si, 1023
.term_ok:
    mov byte [fs_file_buffer + si], 0
    mov si, fs_file_buffer
    call print_string
    call newline
    jmp .done
.disk_err:
    mov si, fs_err_read
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_save:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    cmp word [editor_len], 0
    jne .has_data
    mov si, fs_err_empty_buf
    call print_string
    jmp .done
.has_data:
    mov si, fs_prompt_save
    call print_string
    call read_line
    cmp byte [input_buffer], 0
    je .done
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
    mov bx, 0xFFFF
    xor dx, dx
.scan:
    cmp byte [di + 15], 1
    je .check_exist
    cmp bx, 0xFFFF
    jne .advance
    mov bx, dx
    jmp .advance
.check_exist:
    push cx
    push di
    mov si, input_buffer
    call fs_match_name
    pop di
    pop cx
    jc .overwrite
.advance:
    add di, 16
    inc dx
    dec cx
    jnz .scan
    cmp bx, 0xFFFF
    je .disk_full
    mov ax, bx
    shl ax, 4
    mov di, fs_dir_buffer
    add di, ax
    mov dx, bx
.overwrite:
    mov ax, dx
    shl ax, 1
    add ax, 2
    mov [di + 11], ax
    mov ax, [editor_len]
    mov [di + 13], ax
    mov byte [di + 15], 1
    push di
    mov si, input_buffer
    mov cx, 11
.copy_name:
    lodsb
    or al, al
    jz .pad_spaces
    stosb
    loop .copy_name
    jmp .copy_done
.pad_spaces:
    mov al, ' '
    rep stosb
.copy_done:
    pop di
    mov ax, [di + 11]
    mov bx, editor_buffer
    call write_sector_lba
    jc .disk_err
    inc ax
    add bx, 512
    call write_sector_lba
    jc .disk_err
    call fs_save_dir
    jc .disk_err
    mov si, fs_save_ok
    call print_string
    jmp .done
.disk_full:
    mov si, fs_err_full
    call print_string
    jmp .done
.disk_err:
    mov si, fs_err_write
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; =============================================
; FS: DEL / COPY / REN
; =============================================

fs_skip_spaces:
    ; SI points to string, advance past spaces
.ss:
    cmp byte [si], ' '
    jne .ss_done
    inc si
    jmp .ss
.ss_done:
    ret

fs_copy_arg:
    ; copy token from SI to DI until space or 0, NUL terminate DI
    ; returns SI at delimiter
    push cx
    mov cx, 12
.ca:
    mov al, [si]
    cmp al, 0
    je .ca_end
    cmp al, ' '
    je .ca_end
    mov [di], al
    inc si
    inc di
    loop .ca
    ; skip remaining chars of long token
.ca_skip:
    mov al, [si]
    cmp al, 0
    je .ca_end
    cmp al, ' '
    je .ca_end
    inc si
    jmp .ca_skip
.ca_end:
    mov byte [di], 0
    pop cx
    ret

do_del:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, input_buffer
    add si, 4
    call fs_skip_spaces
    cmp byte [si], 0
    jne .has
    mov si, fs_usage_del
    call print_string
    jmp .done
.has:
    ; copy name to fs_name_buf
    push si
    mov di, fs_name_buf
    pop si
    call fs_copy_arg
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
.find:
    cmp byte [di + 15], 1
    jne .next
    push cx
    push di
    mov si, fs_name_buf
    call fs_match_name
    pop di
    pop cx
    jc .found
.next:
    add di, 16
    loop .find
    mov si, fs_not_found
    call print_string
    jmp .done
.found:
    mov byte [di + 15], 0
    mov cx, 16
    xor al, al
.clr:
    mov [di], al
    inc di
    loop .clr
    call fs_save_dir
    jc .disk_err
    mov si, fs_del_ok
    call print_string
    jmp .done
.disk_err:
    mov si, fs_err_write
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_copy:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, input_buffer
    add si, 5
    call fs_skip_spaces
    cmp byte [si], 0
    jne .has1
    mov si, fs_usage_copy
    call print_string
    jmp .done
.has1:
    mov di, fs_name_buf
    call fs_copy_arg
    call fs_skip_spaces
    cmp byte [si], 0
    jne .has2
    mov si, fs_usage_copy
    call print_string
    jmp .done
.has2:
    mov di, fs_name2_buf
    call fs_copy_arg
    ; load src
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
.find_src:
    cmp byte [di + 15], 1
    jne .next_src
    push cx
    push di
    mov si, fs_name_buf
    call fs_match_name
    pop di
    pop cx
    jc .src_found
.next_src:
    add di, 16
    loop .find_src
    mov si, fs_not_found
    call print_string
    jmp .done
.src_found:
    ; read src data
    mov ax, [di + 11]
    mov [fs_tmp_word], ax
    mov ax, [di + 13]
    mov [fs_tmp_len], ax
    mov ax, [fs_tmp_word]
    mov bx, fs_file_buffer
    call read_sector_lba
    jc .disk_err
    inc ax
    add bx, 512
    call read_sector_lba
    jc .disk_err
    ; find/create dst
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
    mov bx, 0xFFFF
    xor dx, dx
.scan_dst:
    cmp byte [di + 15], 1
    je .check_dst
    cmp bx, 0xFFFF
    jne .adv_dst
    mov bx, dx
    jmp .adv_dst
.check_dst:
    push cx
    push di
    mov si, fs_name2_buf
    call fs_match_name
    pop di
    pop cx
    jc .dst_overwrite
.adv_dst:
    add di, 16
    inc dx
    loop .scan_dst
    cmp bx, 0xFFFF
    je .disk_full
    mov ax, bx
    shl ax, 4
    mov di, fs_dir_buffer
    add di, ax
    mov dx, bx
.dst_overwrite:
    mov ax, dx
    shl ax, 1
    add ax, 2
    mov [di + 11], ax
    mov ax, [fs_tmp_len]
    mov [di + 13], ax
    mov byte [di + 15], 1
    push di
    mov si, fs_name2_buf
    mov cx, 11
.copy_name2:
    lodsb
    or al, al
    jz .pad2
    stosb
    loop .copy_name2
    jmp .name2_done
.pad2:
    mov al, ' '
    rep stosb
.name2_done:
    pop di
    mov ax, [di + 11]
    mov bx, fs_file_buffer
    call write_sector_lba
    jc .disk_err
    inc ax
    add bx, 512
    call write_sector_lba
    jc .disk_err
    call fs_save_dir
    jc .disk_err
    mov si, fs_copy_ok
    call print_string
    jmp .done
.disk_full:
    mov si, fs_err_full
    call print_string
    jmp .done
.disk_err:
    mov si, fs_err_write
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_ren:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, input_buffer
    add si, 4
    call fs_skip_spaces
    cmp byte [si], 0
    jne .has1
    mov si, fs_usage_ren
    call print_string
    jmp .done
.has1:
    mov di, fs_name_buf
    call fs_copy_arg
    call fs_skip_spaces
    cmp byte [si], 0
    jne .has2
    mov si, fs_usage_ren
    call print_string
    jmp .done
.has2:
    mov di, fs_name2_buf
    call fs_copy_arg
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
.find:
    cmp byte [di + 15], 1
    jne .next
    push cx
    push di
    mov si, fs_name_buf
    call fs_match_name
    pop di
    pop cx
    jc .found
.next:
    add di, 16
    loop .find
    mov si, fs_not_found
    call print_string
    jmp .done
.found:
    ; rename in place
    push di
    mov si, fs_name2_buf
    mov cx, 11
.rn:
    lodsb
    or al, al
    jz .rn_pad
    stosb
    loop .rn
    jmp .rn_done
.rn_pad:
    mov al, ' '
    rep stosb
.rn_done:
    pop di
    call fs_save_dir
    jc .disk_err
    mov si, fs_ren_ok
    call print_string
    jmp .done
.disk_err:
    mov si, fs_err_write
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
; =============================================
; EDITOR
; =============================================

do_editor:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call clear_screen
    mov ah, 0x02
    xor bh, bh
    xor dx, dx
    int 0x10
    mov bl, 0x70
    mov si, editor_bar
    call print_attr
    mov word [editor_len], 0
    mov ah, 0x02
    xor bh, bh
    mov dh, 2
    mov dl, 0
    int 0x10
    mov ah, 0x01
    mov cx, 0x0607
    int 0x10
.editor_loop:
    xor ax, ax
    int 0x16
    cmp al, 27
    je .editor_exit
    cmp al, 0x08
    je .editor_backspace
    cmp al, 0x0D
    je .editor_enter
    cmp al, 32
    jb .editor_loop
    cmp al, 126
    ja .editor_loop
    cmp word [editor_len], 1020
    jae .editor_loop
    mov di, editor_buffer
    add di, [editor_len]
    stosb
    inc word [editor_len]
    push ax
    mov ah, 0x09
    xor bh, bh
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    pop ax
    mov ah, 0x03
    xor bh, bh
    int 0x10
    inc dl
    cmp dl, 80
    jb .set_cur
    xor dl, dl
    inc dh
    cmp dh, 24
    jb .set_cur
    call editor_scroll
    mov dh, 23
.set_cur:
    mov ah, 0x02
    xor bh, bh
    int 0x10
    jmp .editor_loop
.editor_enter:
    cmp word [editor_len], 1018
    jae .editor_loop
    mov di, editor_buffer
    add di, [editor_len]
    mov al, 0x0D
    stosb
    mov al, 0x0A
    stosb
    add word [editor_len], 2
    mov ah, 0x03
    xor bh, bh
    int 0x10
    xor dl, dl
    inc dh
    cmp dh, 24
    jb .set_cur_enter
    call editor_scroll
    mov dh, 23
.set_cur_enter:
    mov ah, 0x02
    xor bh, bh
    int 0x10
    jmp .editor_loop
.editor_backspace:
    cmp word [editor_len], 0
    je .editor_loop
    mov di, editor_buffer
    add di, [editor_len]
    dec di
    cmp byte [di], 0x0A
    jne .normal_bs
    dec word [editor_len]
    dec di
    cmp byte [di], 0x0D
    jne .skip_cr
    dec word [editor_len]
.skip_cr:
    mov ah, 0x03
    xor bh, bh
    int 0x10
    cmp dh, 2
    jbe .editor_loop
    dec dh
    mov dl, 79
    mov ah, 0x02
    xor bh, bh
    int 0x10
    jmp .editor_loop
.normal_bs:
    dec word [editor_len]
    mov ah, 0x03
    xor bh, bh
    int 0x10
    cmp dl, 0
    je .wrap_bs
    dec dl
    mov ah, 0x02
    xor bh, bh
    int 0x10
    mov ax, 0x0920
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    jmp .editor_loop
.wrap_bs:
    cmp dh, 2
    jbe .editor_loop
    dec dh
    mov dl, 79
    mov ah, 0x02
    xor bh, bh
    int 0x10
    mov ax, 0x0920
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    jmp .editor_loop
.editor_exit:
    mov di, editor_buffer
    add di, [editor_len]
    mov byte [di], 0
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

editor_scroll:
    push ax
    push bx
    push cx
    push dx
    mov ax, 0x0601
    mov bh, [theme_color]
    mov ch, 2
    mov cl, 0
    mov dh, 24
    mov dl, 79
    int 0x10
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =============================================
; GRAPHICS
; =============================================

do_graphics:
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    push si
    mov ax, 0x0013
    int 0x10
    mov ax, 0xA000
    mov es, ax
    xor di, di
    mov cx, 32000
    mov ax, 0x0101
    rep stosw
    mov dx, 20
.bar_y:
    push dx
    mov ax, dx
    mov bx, 320
    mul bx
    mov di, ax
    pop dx
    xor cx, cx
.bar_x:
    mov al, cl
    mov [es:di], al
    inc di
    inc cx
    cmp cx, 320
    jb .bar_x
    inc dx
    cmp dx, 60
    jb .bar_y
    mov dx, 80
.box_y:
    push dx
    mov ax, dx
    mov bx, 320
    mul bx
    add ax, 110
    mov di, ax
    pop dx
    mov al, 10
    mov cx, 100
    rep stosb
    inc dx
    cmp dx, 150
    jb .box_y
    mov ah, 0x02
    xor bh, bh
    mov dh, 1
    mov dl, 9
    int 0x10
    mov bl, 14
    mov si, gfx_title
    call print_gfx_str
    mov ah, 0x02
    xor bh, bh
    mov dh, 14
    mov dl, 15
    int 0x10
    mov bl, 0
    mov si, gfx_box_text
    call print_gfx_str
    mov ah, 0x02
    xor bh, bh
    mov dh, 22
    mov dl, 7
    int 0x10
    mov bl, 15
    mov si, gfx_hint
    call print_gfx_str
    xor ax, ax
    int 0x16
    mov ax, 0x0003
    int 0x10
    call clear_screen
    pop si
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_gfx_str:
    push ax
.loop:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    int 0x10
    jmp .loop
.done:
    pop ax
    ret

; =============================================
; SHELL
; =============================================

