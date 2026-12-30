shell:
    mov si, prompt
    call print_string
    call read_line
    mov si, input_buffer
    cmp byte [si], 0
    je shell
    call shell_execute_line
    jmp shell

shell_execute_line:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, input_buffer
    cmp byte [si], 0
    je .ret

    mov di, cmd_dir
    call strcmp
    jc .dir
    mov di, cmd_type
    call strcmp
    jc .type
    mov di, cmd_save
    call strcmp
    jc .save
    mov di, cmd_help
    call strcmp
    jc .help
    mov di, cmd_time
    call strcmp
    jc .time
    mov di, cmd_date
    call strcmp
    jc .date
    mov di, cmd_clear
    call strcmp
    jc .clear
    mov di, cmd_cls
    call strcmp
    jc .clear
    mov di, cmd_info
    call strcmp
    jc .info
    mov di, cmd_reboot
    call strcmp
    jc .reboot
    mov di, cmd_neofetch
    call strcmp
    jc .neofetch
    mov di, cmd_calc
    call strcmp
    jc .calc
    mov di, cmd_mem
    call strcmp
    jc .mem
    mov di, cmd_ver
    call strcmp
    jc .ver
    mov di, cmd_beep
    call strcmp
    jc .beep
    mov di, cmd_snake
    call strcmp
    jc .snake
    mov di, cmd_mines
    call strcmp
    jc .mines
    mov di, cmd_tetris
    call strcmp
    jc .tetris
    mov di, cmd_2048
    call strcmp
    jc .g2048
    mov di, cmd_edit
    call strcmp
    jc .edit
    mov di, cmd_gfx
    call strcmp
    jc .gfx
    mov di, cmd_visual16
    call strcmp
    jc .visual16

    mov si, input_buffer
    mov di, cmd_theme
    call starts_with
    jc .theme_cmd

    mov si, input_buffer
    mov di, cmd_del
    call starts_with
    jc .del

    mov si, input_buffer
    mov di, cmd_copy
    call starts_with
    jc .copy

    mov si, input_buffer
    mov di, cmd_ren
    call starts_with
    jc .ren

    mov si, input_buffer
    mov di, cmd_run
    call starts_with
    jc .run

    mov si, unknown_msg
    call print_string
    jmp .ret

.dir:
    call do_dir
    jmp .ret
.type:
    call do_type
    jmp .ret
.save:
    call do_save
    jmp .ret
.theme_cmd:
    call do_theme
    jmp .ret
.help:
    mov si, help_msg
    call print_string
    jmp .ret
.time:
    call do_time
    jmp .ret
.date:
    call do_date
    jmp .ret
.clear:
    call clear_screen
    jmp .ret
.info:
    call do_info
    jmp .ret
.reboot:
    mov si, reboot_msg
    call print_string
    int 0x19
.neofetch:
    call do_neofetch
    jmp .ret
.calc:
    call do_calc
    jmp .ret
.mem:
    call do_mem
    jmp .ret
.ver:
    call do_ver
    jmp .ret
.beep:
    call do_beep
    jmp .ret
.snake:
    call do_snake
    jmp .ret
.mines:
    call do_mines
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.tetris:
    call do_tetris
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.g2048:
    call do_2048
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.edit:
    call do_editor
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.gfx:
    call do_graphics
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.visual16:
    call do_visual16
    call clear_screen
    mov si, banner
    call print_string
    jmp .ret
.del:
    call do_del
    jmp .ret
.copy:
    call do_copy
    jmp .ret
.ren:
    call do_ren
    jmp .ret
.run:
    call do_run
    jmp .ret
.ret:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =============================================
; SCRIPT ENGINE
; =============================================

do_run:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov si, input_buffer
    add si, 3
.skip_sp:
    cmp byte [si], ' '
    je .next
    cmp byte [si], 0
    je .no_name
    jmp .have
.next:
    inc si
    jmp .skip_sp
.have:
    call fs_load_dir
    jc .disk_err
    mov di, fs_dir_buffer
    mov cx, 32
.search:
    cmp byte [di + 15], 1
    jne .next_entry
    push cx
    push di
    mov si, input_buffer
    add si, 3
.skip2:
    cmp byte [si], ' '
    jne .cmp
    inc si
    jmp .skip2
.cmp:
    call fs_match_name
    pop di
    pop cx
    jc .found
.next_entry:
    add di, 16
    dec cx
    jnz .search
    mov si, run_not_found
    call print_string
    jmp .done

.found:
    mov ax, [di + 11]
    mov bx, script_buffer
    call read_sector_lba
    jc .disk_err
    inc ax
    add bx, 512
    call read_sector_lba
    jc .disk_err
    mov si, [di + 13]
    cmp si, 1023
    jbe .term
    mov si, 1023
.term:
    mov byte [script_buffer + si], 0

    mov byte [var_count], 0
    mov byte [if_depth], 0

    mov word [script_ptr], script_buffer

.line_loop:
    mov si, [script_ptr]
    mov al, [si]
    test al, al
    jz .script_end

    mov di, si
    xor cx, cx
.count_indent:
    mov al, [di]
    cmp al, ' '
    jne .indent_done
    inc di
    inc cx
    jmp .count_indent
.indent_done:
    mov [cur_indent], cx

    mov al, [di]
    cmp al, 0x0D
    je .next_line
    cmp al, 0x0A
    je .next_line
    cmp al, 0
    je .script_end
    cmp al, '#'
    je .next_line

    mov si, di
    mov di, line_buffer
.copy:
    mov al, [si]
    cmp al, 0x0D
    je .copy_done
    cmp al, 0x0A
    je .copy_done
    cmp al, 0
    je .copy_done
    stosb
    inc si
    jmp .copy
.copy_done:
    mov byte [di], 0

    mov si, line_buffer
    mov di, kw_if
    call starts_with
    jc .do_if

    mov si, line_buffer
    mov di, kw_else
    call starts_with
    jc .do_else

    call in_skip
    cmp al, 1
    je .next_line

    mov si, line_buffer
    mov di, kw_print
    call starts_with
    jc .do_print

    mov si, line_buffer
    mov di, kw_input
    call starts_with
    jc .do_input

    call do_assign
    jmp .next_line

.do_if:
    call ends_with_colon
    cmp al, 0
    je .next_line
    mov si, line_buffer
    add si, 3
    mov di, cond_buffer
.copy_cond:
    mov al, [si]
    test al, al
    jz .cond_done
    cmp al, ':'
    je .cond_done
    stosb
    inc si
    jmp .copy_cond
.cond_done:
    mov byte [di], 0

    call in_skip
    cmp al, 1
    je .push_skip_if

    call eval_cond
    mov ah, al
    mov al, [if_depth]
    cmp al, 8
    jae .next_line
    xor bh, bh
    mov bl, al
    mov [if_stack + bx], ah
    inc byte [if_depth]
    jmp .next_line

.push_skip_if:
    mov al, [if_depth]
    cmp al, 8
    jae .next_line
    xor bh, bh
    mov bl, al
    mov byte [if_stack + bx], 1
    inc byte [if_depth]
    jmp .next_line

.do_else:
    call ends_with_colon
    cmp byte [if_depth], 0
    je .next_line
    mov al, [if_depth]
    dec al
    xor bh, bh
    mov bl, al
    mov al, [if_stack + bx]
    xor al, 1
    mov [if_stack + bx], al
    jmp .next_line

.do_print:
    mov si, line_buffer
.find_open:
    mov al, [si]
    test al, al
    jz .next_line
    cmp al, '('
    je .print_args
    inc si
    jmp .find_open
.print_args:
    inc si
    call print_expr_list
    jmp .next_line

.do_input:
    mov si, line_buffer
.find_open2:
    mov al, [si]
    test al, al
    jz .next_line
    cmp al, '('
    je .input_args
    inc si
    jmp .find_open2
.input_args:
    inc si
.input_prompt:
    mov al, [si]
    cmp al, '"'
    jne .input_read
    inc si
.input_prompt_loop:
    mov al, [si]
    cmp al, '"'
    je .input_prompt_end
    test al, al
    jz .input_prompt_end
    call print_char_al
    inc si
    jmp .input_prompt_loop
.input_prompt_end:
    inc si
.input_read:
    call read_line
    mov si, var_input_name
    mov di, input_buffer
    call var_set
    jmp .next_line

.next_line:
    mov si, [script_ptr]
.skip_eol:
    mov al, [si]
    test al, al
    jz .script_end
    cmp al, 0x0A
    je .advance
    inc si
    jmp .skip_eol
.advance:
    inc si
    mov [script_ptr], si
    jmp .line_loop

.script_end:
    mov si, run_done
    call print_string
    jmp .done

.no_name:
    mov si, run_usage
    call print_string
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

in_skip:
    push bx
    cmp byte [if_depth], 0
    je .no
    mov bl, [if_depth]
    dec bl
    xor bh, bh
    cmp byte [if_stack + bx], 0
    jne .yes
.no:
    xor al, al
    pop bx
    ret
.yes:
    mov al, 1
    pop bx
    ret

ends_with_colon:
    push si
    push cx
    mov si, line_buffer
    xor cx, cx
.len:
    mov al, [si]
    test al, al
    jz .check
    inc si
    inc cx
    jmp .len
.check:
    test cx, cx
    jz .no
    dec si
    mov al, [si]
    cmp al, ':'
    jne .no
    mov al, 1
    pop cx
    pop si
    ret
.no:
    xor al, al
    pop cx
    pop si
    ret

eval_cond:
    push bx
    push cx
    push dx
    push si
    push di

    mov si, cond_buffer
.skip_l:
    cmp byte [si], ' '
    jne .l_start
    inc si
    jmp .skip_l
.l_start:
    call parse_number
    mov bx, ax

.find_op:
    mov al, [si]
    test al, al
    jz .err
    cmp al, '<'
    je .op_lt
    cmp al, '>'
    je .op_gt
    cmp al, '='
    je .op_eq
    cmp al, '!'
    je .op_ne
    inc si
    jmp .find_op

.op_eq:
    inc si
    cmp byte [si], '='
    jne .err
    inc si
    jmp .cmp_eq
.op_ne:
    inc si
    cmp byte [si], '='
    jne .err
    inc si
    jmp .cmp_ne
.op_lt:
    inc si
    cmp byte [si], '='
    je .cmp_le
    jmp .cmp_lt
.op_gt:
    inc si
    cmp byte [si], '='
    je .cmp_ge
    jmp .cmp_gt

.cmp_eq:
    call parse_number
    cmp bx, ax
    jne .false
    jmp .true
.cmp_ne:
    call parse_number
    cmp bx, ax
    je .false
    jmp .true
.cmp_lt:
    call parse_number
    cmp bx, ax
    jae .false
    jmp .true
.cmp_gt:
    call parse_number
    cmp bx, ax
    jbe .false
    jmp .true
.cmp_le:
    call parse_number
    cmp bx, ax
    ja .false
    jmp .true
.cmp_ge:
    call parse_number
    cmp bx, ax
    jb .false
    jmp .true
.true:
    mov al, 1
    jmp .done
.false:
    xor al, al
    jmp .done
.err:
    xor al, al
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

print_expr_list:
    push ax
    push si
    push di
.loop:
    mov al, [si]
    test al, al
    jz .done
    cmp al, ')'
    je .done
    cmp al, ' '
    je .skip
    cmp al, ','
    je .skip
    cmp al, '"'
    je .str
    call print_var_or_num
    jmp .loop
.str:
    inc si
.str_loop:
    mov al, [si]
    cmp al, '"'
    je .str_end
    test al, al
    jz .done
    call print_char_al
    inc si
    jmp .str_loop
.str_end:
    inc si
    jmp .loop
.skip:
    inc si
    jmp .loop
.done:
    call newline
    pop di
    pop si
    pop ax
    ret

; =============================================
; print_var_or_num - ИСПРАВЛЕНО (без push si / pop si)
; =============================================
print_var_or_num:
    push ax
    push bx
    push cx
    push di

    mov di, arg1_buffer
    xor cx, cx
.copy:
    mov al, [si]
    test al, al
    jz .done_copy
    cmp al, ','
    je .done_copy
    cmp al, ')'
    je .done_copy
    cmp al, ' '
    je .done_copy
    stosb
    inc si
    inc cx
    cmp cx, 15
    jb .copy
.done_copy:
    mov byte [di], 0
    mov [print_tmp_si], si

    mov al, [arg1_buffer]
    cmp al, '0'
    jb .lookup
    cmp al, '9'
    ja .lookup
    mov si, arg1_buffer
    call parse_number
    call print_number_ax
    jmp .restore

.lookup:
    mov si, arg1_buffer
    call var_get
    test ax, ax
    jz .restore
    mov si, ax
    call print_string

.restore:
    mov si, [print_tmp_si]
    pop di
    pop cx
    pop bx
    pop ax
    ret

do_assign:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov si, line_buffer
    mov di, arg1_buffer
    xor cx, cx
.name:
    mov al, [si]
    test al, al
    jz .done
    cmp al, '='
    je .eq
    cmp al, ' '
    je .skip_sp
    stosb
    inc si
    inc cx
    cmp cx, 15
    jb .name
    jmp .done
.skip_sp:
    inc si
    jmp .name

.eq:
    inc si
.skip_sp2:
    cmp byte [si], ' '
    jne .val
    inc si
    jmp .skip_sp2
.val:
    cmp byte [si], '"'
    je .string_val

    mov di, arg2_buffer
    xor cx, cx
.val_copy:
    mov al, [si]
    test al, al
    jz .val_done
    stosb
    inc si
    inc cx
    cmp cx, 31
    jb .val_copy
.val_done:
    mov byte [di], 0

    mov al, [arg2_buffer]
    cmp al, '0'
    jb .try_var
    cmp al, '9'
    ja .try_var
    jmp .store
.try_var:
    mov si, arg2_buffer
    call var_get
    test ax, ax
    jz .store
    mov si, ax
    mov di, arg2_buffer
    call copy_string
.store:
    mov si, arg1_buffer
    mov di, arg2_buffer
    call var_set
    jmp .done

.string_val:
    inc si
    mov di, arg2_buffer
    xor cx, cx
.str_copy:
    mov al, [si]
    cmp al, '"'
    je .str_end
    test al, al
    jz .str_end
    stosb
    inc si
    inc cx
    cmp cx, 31
    jb .str_copy
.str_end:
    mov byte [di], 0
    jmp .store

.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =============================================
; VARIABLES
; =============================================

var_set:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov [tmp_si], si
    mov [tmp_di], di

    mov cx, 16
    mov bx, var_names
.loop:
    push cx
    push bx
    mov si, [tmp_si]
    mov di, bx
    call strcmp
    pop bx
    pop cx
    jc .update
    add bx, 16
    loop .loop

    mov al, [var_count]
    cmp al, 16
    jae .done
    mov bl, al
    shl bl, 4
    xor bh, bh
    mov di, var_names
    add di, bx
    mov si, [tmp_si]
.copy_name:
    lodsb
    stosb
    test al, al
    jnz .copy_name

    mov al, [var_count]
    shl al, 4
    xor ah, ah
    mov di, var_values
    add di, ax
    mov si, [tmp_di]
.copy_val:
    lodsb
    stosb
    test al, al
    jnz .copy_val

    inc byte [var_count]
    jmp .done

.update:
    mov ax, bx
    sub ax, var_names
    mov di, var_values
    add di, ax
    mov si, [tmp_di]
.copy_upd:
    lodsb
    stosb
    test al, al
    jnz .copy_upd

.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

var_get:
    push bx
    push cx
    push si
    push di
    mov cx, 16
    mov bx, var_names
.loop:
    push cx
    push si
    push di
    mov di, bx
    call strcmp
    pop di
    pop si
    pop cx
    jc .found
    add bx, 16
    loop .loop
    xor ax, ax
    jmp .done
.found:
    mov ax, bx
    sub ax, var_names
    add ax, var_values
.done:
    pop di
    pop si
    pop cx
    pop bx
    ret

parse_number:
    push bx
    push cx
    xor cx, cx
.skip_spaces:
    mov al, [si]
    cmp al, ' '
    jne .loop
    inc si
    jmp .skip_spaces
.loop:
    lodsb
    cmp al, '0'
    jb .done
    cmp al, '9'
    ja .done
    sub al, '0'
    xor ah, ah
    mov bx, ax
    mov ax, cx
    mov cx, 10
    mul cx
    add ax, bx
    mov cx, ax
    jmp .loop
.done:
    dec si
    mov ax, cx
    pop cx
    pop bx
    ret

