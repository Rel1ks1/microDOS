; =============================================
; COMMANDS
; =============================================

do_time:
    push ax
    push cx
    push dx
    push si
    mov ah, 0x02
    int 0x1a
    mov si, time_msg
    call print_string
    mov al, ch
    call print_hex
    mov si, colon
    call print_string
    mov al, cl
    call print_hex
    mov si, colon
    call print_string
    mov al, dh
    call print_hex
    call newline
    pop si
    pop dx
    pop cx
    pop ax
    ret

do_time_real:
    push ax
    push cx
    push dx
    push si
    mov ah, 0x02
    int 0x1a
    mov al, ch
    call print_hex
    mov si, colon
    call print_string
    mov al, cl
    call print_hex
    mov si, colon
    call print_string
    mov al, dh
    call print_hex
    pop si
    pop dx
    pop cx
    pop ax
    ret

do_info:
    push si
    mov si, info_msg
    call print_string
    pop si
    ret

do_neofetch:
    push si
    push ax
    push bx
    mov bl, [theme_color]
    cmp bl, 0x0F
    je .dark
    mov bl, 0x7A
    mov si, neo_logo
    call print_attr
    mov bl, 0x7B
    mov si, neo_os
    call print_attr
    mov bl, 0x7D
    mov si, neo_kernel
    call print_attr
    mov bl, 0x79
    mov si, neo_arch
    call print_attr
    mov bl, 0x7B
    mov si, neo_time_label
    call print_attr
    call do_time
    mov bl, 0x7D
    mov si, neo_mem_label
    call print_attr
    int 0x12
    call print_number_ax
    mov si, neo_mem_unit
    call print_string
    mov bl, 0x7A
    mov si, neo_bios_label
    call print_attr
    mov si, neo_bios_ok
    call print_string
    jmp .done
.dark:
    mov bl, 0x0B
    mov si, neo_logo
    call print_attr
    mov bl, 0x0E
    mov si, neo_os
    call print_attr
    mov bl, 0x0C
    mov si, neo_kernel
    call print_attr
    mov bl, 0x0A
    mov si, neo_arch
    call print_attr
    mov bl, 0x09
    mov si, neo_time_label
    call print_attr
    call do_time
    mov bl, 0x0D
    mov si, neo_mem_label
    call print_attr
    int 0x12
    call print_number_ax
    mov si, neo_mem_unit
    call print_string
    mov bl, 0x07
    mov si, neo_bios_label
    call print_attr
    mov si, neo_bios_ok
    call print_string
.done:
    call newline
    call newline
    pop bx
    pop ax
    pop si
    ret

do_calc:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, calc_prompt
    call print_string
    call read_line
    mov si, input_buffer
    call parse_number
    push ax
.skip_op:
    lodsb
    cmp al, '+'
    je .add
    cmp al, '-'
    je .sub
    cmp al, '*'
    je .mul
    cmp al, '/'
    je .div
    cmp al, 0
    je .error
    jmp .skip_op
.add:
    call parse_number
    pop bx
    add ax, bx
    jmp .print_result
.sub:
    call parse_number
    pop bx
    sub bx, ax
    mov ax, bx
    jmp .print_result
.mul:
    call parse_number
    pop bx
    mul bx
    jmp .print_result
.div:
    call parse_number
    pop bx
    cmp ax, 0
    je .div_zero
    xchg ax, bx
    xor dx, dx
    div bx
    jmp .print_result
.div_zero:
    pop ax
    mov si, calc_divzero
    call print_string
    jmp .done
.print_result:
    mov si, calc_result
    call print_string
    call print_number_ax
    call newline
    jmp .done
.error:
    pop ax
    mov si, calc_error
    call print_string
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_theme:
    push si
    push di
    mov si, input_buffer
    add si, 6
.skip_spaces:
    cmp byte [si], ' '
    je .next
    jmp .check
.next:
    inc si
    jmp .skip_spaces
.check:
    cmp byte [si], 0
    je .show_help
    mov di, theme_white
    call strcmp
    jc .set_white
    mov di, theme_black
    call strcmp
    jc .set_black
    mov si, theme_unknown
    call print_string
    jmp .done
.show_help:
    mov si, theme_help
    call print_string
    jmp .done
.set_white:
    call set_theme_white
    call clear_screen
    mov si, banner
    call print_string
    mov si, theme_ok_white
    call print_string
    jmp .done
.set_black:
    call set_theme_black
    call clear_screen
    mov si, banner
    call print_string
    mov si, theme_ok_black
    call print_string
.done:
    pop di
    pop si
    ret

; =============================================
; SNAKE
; =============================================

do_snake:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call clear_screen
    mov ah, 0x01
    mov cx, 0x2607
    int 0x10
    mov byte [snake_len], 4
    mov byte [snake_dir], 1
    mov byte [snake_x], 40
    mov byte [snake_y], 12
    mov byte [snake_x + 1], 39
    mov byte [snake_y + 1], 12
    mov byte [snake_x + 2], 38
    mov byte [snake_y + 2], 12
    mov byte [snake_x + 3], 37
    mov byte [snake_y + 3], 12
    call spawn_apple
.game_loop:
    call draw_apple
    call draw_snake
    mov cx, 1
    mov dx, 0x86A0
    mov ah, 0x86
    int 0x15
    mov ah, 0x01
    int 0x16
    jz .move
    xor ax, ax
    int 0x16
    cmp al, 27
    je .exit
    cmp ah, 0x48
    je .up
    cmp ah, 0x50
    je .down
    cmp ah, 0x4B
    je .left
    cmp ah, 0x4D
    je .right
    jmp .move
.up:
    cmp byte [snake_dir], 2
    je .move
    mov byte [snake_dir], 0
    jmp .move
.right:
    cmp byte [snake_dir], 3
    je .move
    mov byte [snake_dir], 1
    jmp .move
.down:
    cmp byte [snake_dir], 0
    je .move
    mov byte [snake_dir], 2
    jmp .move
.left:
    cmp byte [snake_dir], 1
    je .move
    mov byte [snake_dir], 3
.move:
    call clear_tail
    mov cl, [snake_len]
    dec cl
    mov si, cx
.shift:
    dec si
    mov al, [snake_x + si]
    mov [snake_x + si + 1], al
    mov al, [snake_y + si]
    mov [snake_y + si + 1], al
    cmp si, 0
    jne .shift
    mov al, [snake_x]
    mov ah, [snake_y]
    cmp byte [snake_dir], 0
    je .up_move
    cmp byte [snake_dir], 1
    je .right_move
    cmp byte [snake_dir], 2
    je .down_move
    cmp byte [snake_dir], 3
    je .left_move
.up_move:
    dec ah
    jmp .check
.right_move:
    inc al
    jmp .check
.down_move:
    inc ah
    jmp .check
.left_move:
    dec al
.check:
    cmp al, 79
    jae .game_over
    cmp ah, 24
    jae .game_over
    mov [snake_x], al
    mov [snake_y], ah
    mov cl, [snake_len]
    dec cl
    mov si, 1
.check_self:
    mov al, [snake_x]
    cmp al, [snake_x + si]
    jne .next_seg
    mov ah, [snake_y]
    cmp ah, [snake_y + si]
    je .game_over
.next_seg:
    inc si
    loop .check_self
    mov al, [snake_x]
    cmp al, [apple_x]
    jne .game_loop
    mov al, [snake_y]
    cmp al, [apple_y]
    jne .game_loop
    cmp byte [snake_len], 60
    jae .spawn
    inc byte [snake_len]
.spawn:
    call spawn_apple
    jmp .game_loop
.game_over:
    call clear_screen
    mov si, snake_over_msg
    call print_string
    xor ax, ax
    int 0x16
.exit:
    mov ah, 0x01
    mov cx, 0x0607
    int 0x10
    call clear_screen
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

clear_tail:
    push ax
    push bx
    push cx
    push dx
    push di
    xor ah, ah
    mov al, [snake_len]
    dec al
    mov si, ax
    mov ah, 0x02
    mov bh, 0
    mov dl, [snake_x + si]
    mov dh, [snake_y + si]
    int 0x10
    mov ax, 0x0920
    mov bl, [theme_color]
    mov cx, 1
    int 0x10
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

draw_snake:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    xor si, si
    mov cl, [snake_len]
    xor ch, ch
.draw:
    mov ah, 0x02
    mov bh, 0
    mov dl, [snake_x + si]
    mov dh, [snake_y + si]
    int 0x10
    mov ax, 0x0923
    mov bl, 0x0A
    push cx
    mov cx, 1
    int 0x10
    pop cx
    inc si
    loop .draw
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

draw_apple:
    push ax
    push bx
    push cx
    push dx
    push di
    mov ah, 0x02
    mov bh, 0
    mov dl, [apple_x]
    mov dh, [apple_y]
    int 0x10
    mov ax, 0x092A
    mov bl, 0x0C
    mov cx, 1
    int 0x10
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

spawn_apple:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
.generate:
    mov ah, 0x00
    int 0x1a
    mov ax, dx
    and ax, 0x00FF
    xor dx, dx
    mov bx, 76
    div bx
    inc dl
    inc dl
    mov [apple_x], dl
    mov ah, 0x00
    int 0x1a
    mov ax, dx
    shr ax, 4
    and ax, 0x00FF
    xor dx, dx
    mov bx, 21
    div bx
    inc dl
    inc dl
    mov [apple_y], dl
    xor si, si
    mov cl, [snake_len]
    xor ch, ch
.check:
    mov al, [apple_x]
    cmp al, [snake_x + si]
    jne .next
    mov al, [apple_y]
    cmp al, [snake_y + si]
    je .generate
.next:
    inc si
    loop .check
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =============================================
; VISUAL16
; =============================================

do_visual16:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [v16_selected], 0
.visual_loop:
    call v16_draw_screen
    call v16_wait_key
    cmp al, 27
    je .exit
    cmp ah, 0x48
    je .up
    cmp ah, 0x50
    je .down
    cmp al, 0x0d
    je .select
    jmp .visual_loop
.up:
    cmp byte [v16_selected], 0
    je .visual_loop
    dec byte [v16_selected]
    jmp .visual_loop
.down:
    cmp byte [v16_selected], 10
    je .visual_loop
    inc byte [v16_selected]
    jmp .visual_loop
.select:
    cmp byte [v16_selected], 0
    je .app_clock
    cmp byte [v16_selected], 1
    je .app_hello
    cmp byte [v16_selected], 2
    je .app_info
    cmp byte [v16_selected], 3
    je .app_calc
    cmp byte [v16_selected], 4
    je .app_snake
    cmp byte [v16_selected], 5
    je .app_neofetch
    cmp byte [v16_selected], 6
    je .app_editor
    cmp byte [v16_selected], 7
    je .app_graphics
    cmp byte [v16_selected], 8
    je .app_files
    cmp byte [v16_selected], 9
    je .app_mines
    cmp byte [v16_selected], 10
    je .exit
    jmp .visual_loop
.app_clock:
    call v16_show_clock
    jmp .visual_loop
.app_hello:
    call v16_show_hello
    jmp .visual_loop
.app_info:
    call v16_show_info
    jmp .visual_loop
.app_calc:
    call v16_show_calc
    jmp .visual_loop
.app_snake:
    call v16_show_snake
    jmp .visual_loop
.app_neofetch:
    call v16_show_neofetch
    jmp .visual_loop
.app_editor:
    call do_editor
    jmp .visual_loop
.app_graphics:
    call do_graphics
    jmp .visual_loop
.app_files:
    call v16_show_files
    jmp .visual_loop
.app_mines:
    call do_mines
    jmp .visual_loop
.exit:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

v16_draw_screen:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call clear_screen
    mov si, v16_top
    call print_string
    mov si, v16_title_line
    call print_string
    mov si, v16_sep
    call print_string
    cmp byte [v16_selected], 0
    jne .i1n
    mov si, v16_item1_sel
    call print_string
    jmp .i2
.i1n:
    mov si, v16_item1
    call print_string
.i2:
    cmp byte [v16_selected], 1
    jne .i2n
    mov si, v16_item2_sel
    call print_string
    jmp .i3
.i2n:
    mov si, v16_item2
    call print_string
.i3:
    cmp byte [v16_selected], 2
    jne .i3n
    mov si, v16_item3_sel
    call print_string
    jmp .i4
.i3n:
    mov si, v16_item3
    call print_string
.i4:
    cmp byte [v16_selected], 3
    jne .i4n
    mov si, v16_item4_sel
    call print_string
    jmp .i5
.i4n:
    mov si, v16_item4
    call print_string
.i5:
    cmp byte [v16_selected], 4
    jne .i5n
    mov si, v16_item5_sel
    call print_string
    jmp .i6
.i5n:
    mov si, v16_item5
    call print_string
.i6:
    cmp byte [v16_selected], 5
    jne .i6n
    mov si, v16_item6_sel
    call print_string
    jmp .i7
.i6n:
    mov si, v16_item6
    call print_string
.i7:
    cmp byte [v16_selected], 6
    jne .i7n
    mov si, v16_item7_sel
    call print_string
    jmp .i8
.i7n:
    mov si, v16_item7
    call print_string
.i8:
    cmp byte [v16_selected], 7
    jne .i8n
    mov si, v16_item8_sel
    call print_string
    jmp .i9
.i8n:
    mov si, v16_item8
    call print_string
.i9:
    cmp byte [v16_selected], 8
    jne .i9n
    mov si, v16_item9_sel
    call print_string
    jmp .i10
.i9n:
    mov si, v16_item9
    call print_string
.i10:
    cmp byte [v16_selected], 9
    jne .i10n
    mov si, v16_item10_sel
    call print_string
    jmp .i11
.i10n:
    mov si, v16_item10
    call print_string
.i11:
    cmp byte [v16_selected], 10
    jne .i11n
    mov si, v16_item11_sel
    call print_string
    jmp .bot
.i11n:
    mov si, v16_item11
    call print_string
.bot:
    mov si, v16_bot
    call print_string
    mov si, v16_hint
    call print_string
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

v16_wait_key:
    xor ax, ax
    int 0x16
    ret

v16_show_clock:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
.clock_loop:
    call clear_screen
    mov si, v16_clock_top
    call print_string
    mov si, v16_clock_title
    call print_string
    mov si, v16_clock_sep
    call print_string
    mov si, v16_clock_empty
    call print_string
    mov si, v16_clock_label
    call print_string
    call do_time_real
    mov si, v16_clock_pad
    call print_string
    mov si, v16_clock_empty
    call print_string
    mov si, v16_clock_hint
    call print_string
    mov si, v16_clock_bot
    call print_string
    mov cx, 0x000F
    mov dx, 0x4240
    mov ah, 0x86
    int 0x15
    mov ah, 0x01
    int 0x16
    jz .clock_loop
    xor ax, ax
    int 0x16
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

v16_show_hello:
    push si
    call clear_screen
    mov si, v16_hello_screen
    call print_string
    xor ax, ax
    int 0x16
    pop si
    ret

v16_show_info:
    push si
    call clear_screen
    mov si, v16_info_screen
    call print_string
    xor ax, ax
    int 0x16
    pop si
    ret

v16_show_calc:
    push si
    call clear_screen
    mov si, v16_calc_screen
    call print_string
    call do_calc
    xor ax, ax
    int 0x16
    pop si
    ret

v16_show_snake:
    call do_snake
    ret

v16_show_neofetch:
    push si
    call clear_screen
    mov si, v16_neofetch_screen
    call print_string
    call do_neofetch
    mov si, v16_press_key
    call print_string
    xor ax, ax
    int 0x16
    pop si
    ret

v16_show_files:
    push si
    call clear_screen
    call do_dir
    mov si, v16_press_key
    call print_string
    xor ax, ax
    int 0x16
    pop si
    ret

; =============================================
; AUTOEXEC
; =============================================

run_autoexec:
    push si
    push di
    push cx
    call fs_load_dir
    jc .done
    mov di, fs_dir_buffer
    mov cx, 32
.search:
    cmp byte [di + 15], 1
    jne .next
    push cx
    push di
    mov si, autoexec_name
    call fs_match_name
    pop di
    pop cx
    jc .found
.next:
    add di, 16
    dec cx
    jnz .search
    jmp .done
.found:
    mov si, autoexec_cmd
    mov di, input_buffer
.copy:
    lodsb
    stosb
    test al, al
    jnz .copy
    call do_run
.done:
    pop cx
    pop di
    pop si
    ret

autoexec_name db 'AUTOEXEC', 0
autoexec_cmd  db 'run AUTOEXEC', 0


; =============================================
; MINESWEEPER (text mode)
; Controls: arrows move, Space open, F flag, R restart, Esc exit
; =============================================

do_mines:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

.start_game:
    call mines_init
    mov byte [mine_cur_x], 0
    mov byte [mine_cur_y], 0
    mov byte [mine_game_over], 0
    mov byte [mine_win], 0

    call clear_screen
    call mines_draw_frame
    call mines_draw_board

.game_loop:
    call mines_draw_status
    call mines_draw_cursor

    ; wait for key
    xor ax, ax
    int 0x16

    cmp al, 27              ; Esc
    je .exit
    cmp al, 'r'
    je .start_game
    cmp al, 'R'
    je .start_game

    cmp ah, 0x48            ; up
    je .up
    cmp ah, 0x50            ; down
    je .down
    cmp ah, 0x4B            ; left
    je .left
    cmp ah, 0x4D            ; right
    je .right
    cmp al, ' '
    je .open
    cmp al, 'f'
    je .flag
    cmp al, 'F'
    je .flag
    jmp .game_loop

.up:
    cmp byte [mine_cur_y], 0
    je .game_loop
    dec byte [mine_cur_y]
    call mines_draw_board
    jmp .game_loop
.down:
    cmp byte [mine_cur_y], 9
    je .game_loop
    inc byte [mine_cur_y]
    call mines_draw_board
    jmp .game_loop
.left:
    cmp byte [mine_cur_x], 0
    je .game_loop
    dec byte [mine_cur_x]
    call mines_draw_board
    jmp .game_loop
.right:
    cmp byte [mine_cur_x], 9
    je .game_loop
    inc byte [mine_cur_x]
    call mines_draw_board
    jmp .game_loop

.flag:
    cmp byte [mine_game_over], 0
    jne .game_loop
    call mines_get_index        ; BX = index
    mov si, mine_state
    add si, bx
    mov al, [si]
    cmp al, 1                   ; opened?
    je .game_loop
    cmp al, 2
    je .unflag
    mov byte [si], 2
    jmp .after_action
.unflag:
    mov byte [si], 0
    jmp .after_action

.open:
    cmp byte [mine_game_over], 0
    jne .game_loop
    call mines_get_index
    mov si, mine_state
    add si, bx
    cmp byte [si], 2            ; flagged
    je .game_loop
    cmp byte [si], 1            ; already open
    je .game_loop
    ; safe first click: if no opened cells and this is mine, relocate mine
    mov di, mine_board
    add di, bx
    cmp byte [di], 9
    jne .not_mine
    call mines_count_opened
    cmp ax, 0
    jne .hit_mine
    ; relocate mine: clear this cell and place mine elsewhere
    mov byte [di], 0
    push bx
.reloc:
    call mines_rand_cell
    mov si, mine_board
    add si, ax
    cmp byte [si], 9
    je .reloc
    ; don't place on same cell
    cmp ax, bx
    je .reloc
    mov byte [si], 9
    pop bx
    call mines_recalc_numbers
    ; reload di/bx context for opening
    call mines_get_index
    mov di, mine_board
    add di, bx
.not_mine:
    ; open cell (flood fill if zero)
    mov al, [mine_cur_x]
    mov ah, [mine_cur_y]
    call mines_flood_open
    call mines_check_win
    jmp .after_action

.hit_mine:
    mov byte [si], 1
    mov byte [mine_game_over], 1
    call mines_reveal_all
    jmp .after_action

.after_action:
    call mines_draw_board
    jmp .game_loop

.exit:
    call clear_screen
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; BX = y*10 + x
mines_get_index:
    push ax
    mov al, [mine_cur_y]
    mov bl, 10
    mul bl
    mov bl, [mine_cur_x]
    xor bh, bh
    add ax, bx
    mov bx, ax
    pop ax
    ret

mines_count_opened:
    push bx
    push cx
    push si
    xor ax, ax
    mov si, mine_state
    mov cx, 100
.co:
    cmp byte [si], 1
    jne .co_next
    inc ax
.co_next:
    inc si
    loop .co
    pop si
    pop cx
    pop bx
    ret

mines_recalc_numbers:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [mine_tmp_y], 0
.ry:
    mov byte [mine_tmp_x], 0
.rx:
    mov al, [mine_tmp_y]
    mov bl, 10
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov bx, ax
    mov si, mine_board
    add si, bx
    cmp byte [si], 9
    je .rnext
    xor dl, dl
    mov al, [mine_tmp_y]
    mov [mine_ny], al
    dec byte [mine_ny]
.rny:
    mov al, [mine_tmp_x]
    mov [mine_nx], al
    dec byte [mine_nx]
.rnx:
    cmp byte [mine_ny], 10
    jae .rskip
    cmp byte [mine_nx], 10
    jae .rskip
    mov al, [mine_ny]
    mov ah, 10
    mul ah
    mov bl, [mine_nx]
    xor bh, bh
    add ax, bx
    mov di, mine_board
    add di, ax
    cmp byte [di], 9
    jne .rskip
    inc dl
.rskip:
    inc byte [mine_nx]
    mov al, [mine_tmp_x]
    inc al
    cmp [mine_nx], al
    jle .rnx
    inc byte [mine_ny]
    mov al, [mine_tmp_y]
    inc al
    cmp [mine_ny], al
    jle .rny
    mov al, [mine_tmp_y]
    mov bl, 10
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov di, mine_board
    add di, ax
    mov [di], dl
.rnext:
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 10
    jb .rx
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 10
    jb .ry
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

mines_init:
    push ax
    push bx
    push cx
    push di

    ; clear board/state
    mov di, mine_board
    mov cx, 100
    xor al, al
.mclr:
    mov [di], al
    inc di
    loop .mclr
    mov di, mine_state
    mov cx, 100
    xor al, al
.sclr:
    mov [di], al
    inc di
    loop .sclr

    ; place 10 mines using BIOS tick RNG
    mov cx, 10
.place:
    call mines_rand_cell        ; returns AX = index 0..99
    mov di, mine_board
    add di, ax
    cmp byte [di], 9
    je .place                   ; already mine, retry
    mov byte [di], 9
    loop .place

    ; compute numbers
    mov byte [mine_tmp_y], 0
.y:
    mov byte [mine_tmp_x], 0
.x:
    mov al, [mine_tmp_y]
    mov bl, 10
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov bx, ax
    mov si, mine_board
    add si, bx
    cmp byte [si], 9
    je .next_cell
    ; count adjacent mines
    xor dl, dl                  ; count
    mov al, [mine_tmp_y]
    mov [mine_ny], al
    dec byte [mine_ny]
.ny:
    mov al, [mine_tmp_x]
    mov [mine_nx], al
    dec byte [mine_nx]
.nx:
    ; bounds check
    cmp byte [mine_ny], 0
    jl .skip_n
    cmp byte [mine_ny], 9
    jg .skip_n
    cmp byte [mine_nx], 0
    jl .skip_n
    cmp byte [mine_nx], 9
    jg .skip_n
    ; index
    mov al, [mine_ny]
    mov ah, 10
    mul ah
    mov bl, [mine_nx]
    xor bh, bh
    add ax, bx
    mov di, mine_board
    add di, ax
    cmp byte [di], 9
    jne .skip_n
    inc dl
.skip_n:
    inc byte [mine_nx]
    mov al, [mine_tmp_x]
    inc al
    cmp [mine_nx], al
    jle .nx
    inc byte [mine_ny]
    mov al, [mine_tmp_y]
    inc al
    cmp [mine_ny], al
    jle .ny
    ; store count
    mov al, [mine_tmp_y]
    mov bl, 10
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov di, mine_board
    add di, ax
    mov [di], dl
.next_cell:
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 10
    jb .x
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 10
    jb .y

    pop di
    pop cx
    pop bx
    pop ax
    ret

; returns AX in 0..99
mines_rand_cell:
    push bx
    push cx
    push dx
    ; read BIOS timer ticks
    xor ah, ah
    int 0x1A                ; DX low tick
    mov ax, dx
    add ax, [mine_seed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [mine_seed], ax
    xor dx, dx
    mov bx, 100
    div bx                  ; DX = remainder 0..99
    mov ax, dx
    pop dx
    pop cx
    pop bx
    ret

; Flood open from AL=x, AH=y
mines_flood_open:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; stack pointer for flood stack (word indices stored as bytes x,y pairs)
    mov word [mine_fsp], 0
    ; push start
    call mines_fpush
    jc .done

.floop:
    cmp word [mine_fsp], 0
    je .done
    call mines_fpop            ; AL=x AH=y
    ; bounds
    cmp al, 10
    jae .floop
    cmp ah, 10
    jae .floop
    mov [mine_tx], al
    mov [mine_ty], ah
    ; index
    mov bl, ah
    xor bh, bh
    mov dl, 10
    mov al, bl
    mul dl
    mov bl, [mine_tx]
    xor bh, bh
    add ax, bx
    mov bx, ax
    ; already open or flagged?
    mov si, mine_state
    add si, bx
    cmp byte [si], 1
    je .floop
    cmp byte [si], 2
    je .floop
    ; open it
    mov byte [si], 1
    ; if number > 0 don't expand
    mov di, mine_board
    add di, bx
    cmp byte [di], 0
    jne .floop
    ; push neighbors (8 dirs)
    mov al, [mine_ty]
    dec al
    mov [mine_ny], al
.ny2:
    mov al, [mine_tx]
    dec al
    mov [mine_nx], al
.nx2:
    ; bounds
    mov al, [mine_ny]
    cmp al, 10
    jae .skip2
    mov al, [mine_nx]
    cmp al, 10
    jae .skip2
    ; skip if already opened/flagged
    push bx
    push si
    mov al, [mine_ny]
    mov bl, 10
    mul bl
    mov bl, [mine_nx]
    xor bh, bh
    add ax, bx
    mov bx, ax
    mov si, mine_state
    add si, bx
    cmp byte [si], 0
    pop si
    pop bx
    jne .skip2
    mov al, [mine_nx]
    mov ah, [mine_ny]
    call mines_fpush
.skip2:
    inc byte [mine_nx]
    mov al, [mine_tx]
    inc al
    inc al
    cmp byte [mine_nx], al
    jb .nx2
    inc byte [mine_ny]
    mov al, [mine_ty]
    inc al
    inc al
    cmp byte [mine_ny], al
    jb .ny2
    jmp .floop

.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; push AL=x AH=y to flood stack
mines_fpush:
    push bx
    push si
    mov bx, [mine_fsp]
    cmp bx, 200
    jae .full
    mov si, mine_fstack
    add si, bx
    mov [si], al
    mov [si+1], ah
    add word [mine_fsp], 2
    clc
    pop si
    pop bx
    ret
.full:
    stc
    pop si
    pop bx
    ret

; pop into AL=x AH=y
mines_fpop:
    push bx
    push si
    mov bx, [mine_fsp]
    sub bx, 2
    mov [mine_fsp], bx
    mov si, mine_fstack
    add si, bx
    mov al, [si]
    mov ah, [si+1]
    pop si
    pop bx
    ret

mines_reveal_all:
    push ax
    push bx
    push cx
    push si
    mov si, mine_state
    mov bx, mine_board
    mov cx, 100
.r:
    cmp byte [bx], 9
    jne .nr
    mov byte [si], 1
.nr:
    inc si
    inc bx
    loop .r
    pop si
    pop cx
    pop bx
    pop ax
    ret

mines_check_win:
    push ax
    push bx
    push cx
    push si
    push di
    ; win if all non-mine cells opened
    mov si, mine_state
    mov di, mine_board
    mov cx, 100
.w:
    cmp byte [di], 9
    je .ok
    cmp byte [si], 1
    jne .notwin
.ok:
    inc si
    inc di
    loop .w
    mov byte [mine_win], 1
    mov byte [mine_game_over], 1
.notwin:
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

; --- Drawing ---

mines_draw_frame:
    push ax
    push bx
    push cx
    push dx
    push si

    ; title
    mov dh, 1
    mov dl, 26
    call mines_set_cursor
    mov si, mines_title
    call print_string

    mov dh, 2
    mov dl, 10
    call mines_set_cursor
    mov si, mines_help
    call print_string

    ; grid border top
    mov dh, 4
    mov dl, 20
    call mines_set_cursor
    mov si, mines_border_top
    call print_string

    ; grid rows borders
    mov byte [mine_tmp_y], 0
.rowb:
    mov dh, [mine_tmp_y]
    add dh, 5
    mov dl, 20
    call mines_set_cursor
    mov al, '|'
    call mines_putc_plain
    mov al, ' '
    call mines_putc_plain
    ; content area placeholder
    mov dl, 42
    mov dh, [mine_tmp_y]
    add dh, 5
    call mines_set_cursor
    mov al, '|'
    call mines_putc_plain
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 10
    jb .rowb

    mov dh, 15
    mov dl, 20
    call mines_set_cursor
    mov si, mines_border_bot
    call print_string

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

mines_draw_board:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov byte [mine_tmp_y], 0
.y:
    mov byte [mine_tmp_x], 0
.x:
    ; compute screen pos: row = 5+y, col = 22 + x*2
    mov dh, [mine_tmp_y]
    add dh, 5
    mov al, [mine_tmp_x]
    shl al, 1
    add al, 22
    mov dl, al
    call mines_set_cursor

    ; index
    mov al, [mine_tmp_y]
    mov bl, 10
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov bx, ax

    ; state
    mov si, mine_state
    add si, bx
    mov al, [si]
    mov di, mine_board
    add di, bx

    cmp al, 2
    je .flag
    cmp al, 1
    je .open

    ; hidden
    mov al, '#'
    mov bl, 0x17            ; white on blue
    jmp .emit

.flag:
    mov al, 'F'
    mov bl, 0x1E            ; yellow on blue
    jmp .emit

.open:
    mov al, [di]
    cmp al, 9
    je .mine
    cmp al, 0
    je .empty
    ; number
    add al, '0'
    ; color by number
    mov bl, 0x1B            ; cyan default
    cmp byte [di], 1
    jne .n2
    mov bl, 0x19            ; light blue
    jmp .emit
.n2:
    cmp byte [di], 2
    jne .n3
    mov bl, 0x1A            ; green
    jmp .emit
.n3:
    cmp byte [di], 3
    jne .emit
    mov bl, 0x1C            ; red
    jmp .emit

.empty:
    mov al, '.'
    mov bl, 0x18            ; dark gray on blue
    jmp .emit

.mine:
    mov al, '*'
    mov bl, 0x1C            ; red

.emit:
    ; highlight cursor
    mov ah, [mine_cur_x]
    cmp ah, [mine_tmp_x]
    jne .no_cur
    mov ah, [mine_cur_y]
    cmp ah, [mine_tmp_y]
    jne .no_cur
    mov bl, 0xE0            ; black on yellow (cursor)
.no_cur:
    call mines_putc_attr

    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 10
    jb .x
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 10
    jb .y

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

mines_draw_cursor:
    ; cursor is drawn as highlight in draw_board; just ensure board drawn
    ret

mines_draw_status:
    push ax
    push bx
    push cx
    push dx
    push si

    mov dh, 16
    mov dl, 10
    call mines_set_cursor
    mov si, mines_status_blank
    call print_string

    mov dh, 16
    mov dl, 10
    call mines_set_cursor

    cmp byte [mine_win], 1
    je .win
    cmp byte [mine_game_over], 1
    je .lose

    ; show flags/mines left
    mov si, mines_status_play
    call print_string
    ; count flags
    call mines_count_flags
    ; mines left = 10 - flags (clamped display)
    mov al, 10
    sub al, cl
    xor ah, ah
    call print_number_ax
    jmp .end

.win:
    mov si, mines_status_win
    call print_string
    jmp .end
.lose:
    mov si, mines_status_lose
    call print_string
.end:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

mines_count_flags:
    push ax
    push bx
    push si
    xor cx, cx
    mov si, mine_state
    mov bx, 100
.cf:
    cmp byte [si], 2
    jne .n
    inc cx
.n:
    inc si
    dec bx
    jnz .cf
    pop si
    pop bx
    pop ax
    ret

; DH=row DL=col
mines_set_cursor:
    push ax
    push bx
    mov ah, 0x02
    mov bh, 0
    int 0x10
    pop bx
    pop ax
    ret

; AL=char, BL=attr
mines_putc_attr:
    push ax
    push bx
    push cx
    mov ah, 0x09
    mov bh, 0
    mov cx, 1
    int 0x10
    ; advance cursor
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    pop cx
    pop bx
    pop ax
    ret

mines_putc_plain:
    push ax
    push bx
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    pop bx
    pop ax
    ret

; =============================================
; SMALL UTIL COMMANDS
; =============================================

do_ver:
    push si
    mov si, ver_msg
    call print_string
    pop si
    ret

do_mem:
    push ax
    push si
    int 0x12            ; AX = KB of conventional memory
    mov si, mem_msg
    call print_string
    call print_number_ax
    mov si, mem_kb_msg
    call print_string
    pop si
    pop ax
    ret

do_beep:
    push ax
    push bx
    push cx
    push si
    mov si, beep_msg
    call print_string
    mov ax, 440         ; Hz
    mov bx, 3           ; ticks
    call speaker_tone
    pop si
    pop cx
    pop bx
    pop ax
    ret

; AX = frequency Hz, BX = duration in timer ticks (~18.2Hz)
speaker_tone:
    push ax
    push bx
    push cx
    push dx
    push di
    mov di, ax          ; freq
    cmp di, 0
    je .done
    ; PIT divisor = 1193180 / freq
    mov ax, 0x34DC
    mov dx, 0x0012      ; DX:AX = 1193180
    cmp di, 0
    je .done
    div di              ; AX = divisor
    mov cx, ax
    mov al, 0xB6
    out 0x43, al
    mov al, cl
    out 0x42, al
    mov al, ch
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al
    ; wait BX ticks
.wait:
    cmp bx, 0
    je .off
    mov ah, 0
    int 0x1A
    mov cx, dx
.wait_tick:
    mov ah, 0
    int 0x1A
    cmp dx, cx
    je .wait_tick
    dec bx
    jmp .wait
.off:
    in al, 0x61
    and al, 0xFC
    out 0x61, al
.done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

do_date:
    push ax
    push bx
    push cx
    push dx
    push si
    mov si, date_msg
    call print_string
    mov ah, 0x04        ; BIOS read RTC date
    int 0x1A
    jc .fail
    ; CH=century BCD, CL=year, DH=month, DL=day
    push dx
    mov al, ch
    call print_bcd
    mov al, cl
    call print_bcd
    mov al, '-'
    call print_char_al
    pop dx
    push dx
    mov al, dh
    call print_bcd
    mov al, '-'
    call print_char_al
    pop dx
    mov al, dl
    call print_bcd
    call newline
    jmp .done
.fail:
    mov si, calc_error
    call print_string
.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_bcd:
    push ax
    push bx
    mov bl, al
    shr al, 4
    and al, 0x0F
    add al, '0'
    call print_char_al
    mov al, bl
    and al, 0x0F
    add al, '0'
    call print_char_al
    pop bx
    pop ax
    ret

; =============================================
; 2048 (text mode)
; Arrows move, R restart, Esc exit
; =============================================

do_2048:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
.start:
    call g2048_init
    call clear_screen
    call g2048_draw
.loop:
    xor ax, ax
    int 0x16
    cmp al, 27
    je .exit
    cmp al, 'r'
    je .start
    cmp al, 'R'
    je .start
    cmp ah, 0x48
    je .up
    cmp ah, 0x50
    je .down
    cmp ah, 0x4B
    je .left
    cmp ah, 0x4D
    je .right
    jmp .loop
.up:
    call g2048_move_up
    jmp .after
.down:
    call g2048_move_down
    jmp .after
.left:
    call g2048_move_left
    jmp .after
.right:
    call g2048_move_right
    jmp .after
.after:
    cmp al, 0
    je .loop            ; no move
    call g2048_spawn
    call g2048_draw
    call g2048_check
    jmp .loop
.exit:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

g2048_init:
    push ax
    push cx
    push di
    mov di, g2048_board
    mov cx, 16
    xor ax, ax
.cl:
    mov [di], ax
    add di, 2
    loop .cl
    mov word [g2048_score], 0
    mov byte [g2048_moved], 0
    call g2048_spawn
    call g2048_spawn
    pop di
    pop cx
    pop ax
    ret

; returns in AL!=0 if board changed
g2048_spawn:
    push bx
    push cx
    push dx
    push si
    ; count empties
    xor cx, cx
    mov si, g2048_board
    mov bx, 16
.cnt:
    cmp word [si], 0
    jne .ne
    inc cx
.ne:
    add si, 2
    dec bx
    jnz .cnt
    cmp cx, 0
    je .done
    ; pick random empty slot
    mov ah, 0
    int 0x1A
    mov ax, dx
    add ax, [mine_seed]
    mov dx, 0
    mov bx, cx
    div bx          ; DX = index among empties
    mov bx, dx
    ; find that empty
    mov si, g2048_board
.find:
    cmp word [si], 0
    jne .skip
    cmp bx, 0
    je .place
    dec bx
.skip:
    add si, 2
    jmp .find
.place:
    ; 10% chance of 4
    mov ah, 0
    int 0x1A
    test dx, 3
    jz .four
    mov word [si], 2
    jmp .done
.four:
    mov word [si], 4
.done:
    pop si
    pop dx
    pop cx
    pop bx
    ret

g2048_draw:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    ; title/score
    mov dh, 1
    mov dl, 24
    call mines_set_cursor
    mov si, g2048_title
    call print_string
    mov dh, 2
    mov dl, 20
    call mines_set_cursor
    mov si, g2048_help
    call print_string
    mov dh, 3
    mov dl, 24
    call mines_set_cursor
    mov si, g2048_score_msg
    call print_string
    mov ax, [g2048_score]
    call print_number_ax
    mov si, g2048_pad
    call print_string

    ; grid
    mov byte [mine_tmp_y], 0
.row:
    mov byte [mine_tmp_x], 0
    ; row separator
    mov dh, [mine_tmp_y]
    mov al, dh
    mov ah, 2
    mul ah
    add al, 5
    mov dh, al
    mov dl, 20
    call mines_set_cursor
    mov si, g2048_sep
    call print_string
    ; cells
    mov dh, [mine_tmp_y]
    mov al, dh
    mov ah, 2
    mul ah
    add al, 6
    mov dh, al
    mov dl, 20
    call mines_set_cursor
    mov al, '|'
    call mines_putc_plain
.col:
    mov al, ' '
    call mines_putc_plain
    ; get value
    mov al, [mine_tmp_y]
    mov bl, 4
    mul bl
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    shl ax, 1
    mov si, g2048_board
    add si, ax
    mov ax, [si]
    cmp ax, 0
    jne .num
    ; empty
    mov si, g2048_empty
    call print_string
    jmp .after_num
.num:
    ; print number padded to 4 chars
    call g2048_print_num4
.after_num:
    mov al, ' '
    call mines_putc_plain
    mov al, '|'
    call mines_putc_plain
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 4
    jb .col
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 4
    jb .row
    ; bottom separator
    mov dh, 13
    mov dl, 20
    call mines_set_cursor
    mov si, g2048_sep
    call print_string
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; print AX as 4-char right-ish field
g2048_print_num4:
    push ax
    push bx
    push cx
    push dx
    push si
    ; convert to decimal string in g2048_num
    mov di, g2048_num+3
    mov byte [g2048_num], ' '
    mov byte [g2048_num+1], ' '
    mov byte [g2048_num+2], ' '
    mov byte [g2048_num+3], ' '
    mov byte [g2048_num+4], 0
    mov bx, 10
    mov cx, 4
.pn:
    xor dx, dx
    div bx
    add dl, '0'
    mov [di], dl
    dec di
    cmp ax, 0
    je .pn_done
    loop .pn
.pn_done:
    mov si, g2048_num
    call print_string
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; move left. AL=1 if moved else 0
g2048_move_left:
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [g2048_moved], 0
    mov byte [mine_tmp_y], 0
.row:
    ; load row into line
    mov al, [mine_tmp_y]
    mov bl, 4
    mul bl
    xor bh, bh
    mov bl, al
    shl bl, 1
    mov si, g2048_board
    add si, bx
    ; copy 4 cells
    mov ax, [si]
    mov [g2048_line], ax
    mov ax, [si+2]
    mov [g2048_line+2], ax
    mov ax, [si+4]
    mov [g2048_line+4], ax
    mov ax, [si+6]
    mov [g2048_line+6], ax
    call g2048_compress_merge_line
    ; write back if changed
    mov ax, [g2048_line]
    cmp ax, [si]
    jne .chg
    mov ax, [g2048_line+2]
    cmp ax, [si+2]
    jne .chg
    mov ax, [g2048_line+4]
    cmp ax, [si+4]
    jne .chg
    mov ax, [g2048_line+6]
    cmp ax, [si+6]
    jne .chg
    jmp .nchg
.chg:
    mov byte [g2048_moved], 1
    mov ax, [g2048_line]
    mov [si], ax
    mov ax, [g2048_line+2]
    mov [si+2], ax
    mov ax, [g2048_line+4]
    mov [si+4], ax
    mov ax, [g2048_line+6]
    mov [si+6], ax
.nchg:
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 4
    jb .row
    mov al, [g2048_moved]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

; reverse g2048_line, move_left, reverse
g2048_move_right:
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [g2048_moved], 0
    mov byte [mine_tmp_y], 0
.row:
    mov al, [mine_tmp_y]
    mov bl, 4
    mul bl
    xor bh, bh
    mov bl, al
    shl bl, 1
    mov si, g2048_board
    add si, bx
    ; load reversed
    mov ax, [si+6]
    mov [g2048_line], ax
    mov ax, [si+4]
    mov [g2048_line+2], ax
    mov ax, [si+2]
    mov [g2048_line+4], ax
    mov ax, [si]
    mov [g2048_line+6], ax
    call g2048_compress_merge_line
    ; reverse back and compare/write
    mov ax, [g2048_line+6]
    cmp ax, [si]
    jne .chg
    mov ax, [g2048_line+4]
    cmp ax, [si+2]
    jne .chg
    mov ax, [g2048_line+2]
    cmp ax, [si+4]
    jne .chg
    mov ax, [g2048_line]
    cmp ax, [si+6]
    jne .chg
    jmp .nchg
.chg:
    mov byte [g2048_moved], 1
    mov ax, [g2048_line+6]
    mov [si], ax
    mov ax, [g2048_line+4]
    mov [si+2], ax
    mov ax, [g2048_line+2]
    mov [si+4], ax
    mov ax, [g2048_line]
    mov [si+6], ax
.nchg:
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 4
    jb .row
    mov al, [g2048_moved]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

g2048_move_up:
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [g2048_moved], 0
    mov byte [mine_tmp_x], 0
.col:
    mov al, [mine_tmp_x]
    xor ah, ah
    shl ax, 1
    mov si, g2048_board
    add si, ax
    ; load column
    mov ax, [si]
    mov [g2048_line], ax
    mov ax, [si+8]
    mov [g2048_line+2], ax
    mov ax, [si+16]
    mov [g2048_line+4], ax
    mov ax, [si+24]
    mov [g2048_line+6], ax
    call g2048_compress_merge_line
    ; write back
    mov ax, [g2048_line]
    cmp ax, [si]
    jne .chg
    mov ax, [g2048_line+2]
    cmp ax, [si+8]
    jne .chg
    mov ax, [g2048_line+4]
    cmp ax, [si+16]
    jne .chg
    mov ax, [g2048_line+6]
    cmp ax, [si+24]
    jne .chg
    jmp .nchg
.chg:
    mov byte [g2048_moved], 1
    mov ax, [g2048_line]
    mov [si], ax
    mov ax, [g2048_line+2]
    mov [si+8], ax
    mov ax, [g2048_line+4]
    mov [si+16], ax
    mov ax, [g2048_line+6]
    mov [si+24], ax
.nchg:
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 4
    jb .col
    mov al, [g2048_moved]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

g2048_move_down:
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [g2048_moved], 0
    mov byte [mine_tmp_x], 0
.col:
    mov al, [mine_tmp_x]
    xor ah, ah
    shl ax, 1
    mov si, g2048_board
    add si, ax
    ; load reversed column
    mov ax, [si+24]
    mov [g2048_line], ax
    mov ax, [si+16]
    mov [g2048_line+2], ax
    mov ax, [si+8]
    mov [g2048_line+4], ax
    mov ax, [si]
    mov [g2048_line+6], ax
    call g2048_compress_merge_line
    ; write back reversed
    mov ax, [g2048_line+6]
    cmp ax, [si]
    jne .chg
    mov ax, [g2048_line+4]
    cmp ax, [si+8]
    jne .chg
    mov ax, [g2048_line+2]
    cmp ax, [si+16]
    jne .chg
    mov ax, [g2048_line]
    cmp ax, [si+24]
    jne .chg
    jmp .nchg
.chg:
    mov byte [g2048_moved], 1
    mov ax, [g2048_line+6]
    mov [si], ax
    mov ax, [g2048_line+4]
    mov [si+8], ax
    mov ax, [g2048_line+2]
    mov [si+16], ax
    mov ax, [g2048_line]
    mov [si+24], ax
.nchg:
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 4
    jb .col
    mov al, [g2048_moved]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

; compress and merge g2048_line (4 words) to the left
g2048_compress_merge_line:
    push ax
    push bx
    push cx
    push si
    push di
    ; compress
    mov si, g2048_line
    mov di, g2048_tmp
    xor cx, cx
    mov bx, 4
.c:
    mov ax, [si]
    cmp ax, 0
    je .cz
    mov [di], ax
    add di, 2
    inc cx
.cz:
    add si, 2
    dec bx
    jnz .c
    ; fill zeros
.fill:
    cmp cx, 4
    jae .merge
    mov word [di], 0
    add di, 2
    inc cx
    jmp .fill
.merge:
    ; merge adjacent equal
    mov si, g2048_tmp
    cmp word [si], 0
    je .nom
    mov ax, [si]
    cmp ax, [si+2]
    jne .m1
    add ax, ax
    mov [si], ax
    add [g2048_score], ax
    mov ax, [si+4]
    mov [si+2], ax
    mov ax, [si+6]
    mov [si+4], ax
    mov word [si+6], 0
    jmp .m2
.m1:
.m2:
    cmp word [si+2], 0
    je .nom
    mov ax, [si+2]
    cmp ax, [si+4]
    jne .m3
    add ax, ax
    mov [si+2], ax
    add [g2048_score], ax
    mov ax, [si+6]
    mov [si+4], ax
    mov word [si+6], 0
    jmp .nom
.m3:
    cmp word [si+4], 0
    je .nom
    mov ax, [si+4]
    cmp ax, [si+6]
    jne .nom
    add ax, ax
    mov [si+4], ax
    add [g2048_score], ax
    mov word [si+6], 0
.nom:
    ; copy back
    mov ax, [g2048_tmp]
    mov [g2048_line], ax
    mov ax, [g2048_tmp+2]
    mov [g2048_line+2], ax
    mov ax, [g2048_tmp+4]
    mov [g2048_line+4], ax
    mov ax, [g2048_tmp+6]
    mov [g2048_line+6], ax
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

g2048_check:
    ; check win (2048 tile) / no moves (simple: any empty or merge possible)
    push ax
    push bx
    push si
    mov si, g2048_board
    mov bx, 16
.chk:
    cmp word [si], 2048
    je .win
    add si, 2
    dec bx
    jnz .chk
    ; check empty
    mov si, g2048_board
    mov bx, 16
.e:
    cmp word [si], 0
    je .ok
    add si, 2
    dec bx
    jnz .e
    ; check merges horizontally
    mov si, g2048_board
    mov bx, 4
.h:
    mov ax, [si]
    cmp ax, [si+2]
    je .ok
    mov ax, [si+2]
    cmp ax, [si+4]
    je .ok
    mov ax, [si+4]
    cmp ax, [si+6]
    je .ok
    add si, 8
    dec bx
    jnz .h
    ; vertical
    mov si, g2048_board
    mov bx, 4
.v:
    mov ax, [si]
    cmp ax, [si+8]
    je .ok
    mov ax, [si+8]
    cmp ax, [si+16]
    je .ok
    mov ax, [si+16]
    cmp ax, [si+24]
    je .ok
    add si, 2
    dec bx
    jnz .v
    ; game over
    mov dh, 15
    mov dl, 22
    call mines_set_cursor
    mov si, g2048_over
    call print_string
    jmp .ok
.win:
    mov dh, 15
    mov dl, 22
    call mines_set_cursor
    mov si, g2048_win
    call print_string
.ok:
    pop si
    pop bx
    pop ax
    ret

; =============================================
; TETRIS (text mode)
; =============================================

do_tetris:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
.start:
    call tet_init
    call clear_screen
    call tet_draw
.loop:
    ; check timer for gravity
    mov ah, 0
    int 0x1A
    mov ax, dx
    sub ax, [tet_tick]
    cmp ax, 6           ; ~1/3 sec
    jb .no_gravity
    mov ah, 0
    int 0x1A
    mov [tet_tick], dx
    call tet_down
    call tet_draw
.no_gravity:
    mov ah, 0x01
    int 0x16
    jz .loop
    xor ax, ax
    int 0x16
    cmp al, 27
    je .exit
    cmp al, 'r'
    je .start
    cmp al, 'R'
    je .start
    cmp ah, 0x4B
    je .left
    cmp ah, 0x4D
    je .right
    cmp ah, 0x48
    je .rot
    cmp ah, 0x50
    je .down_key
    cmp al, ' '
    je .drop
    jmp .loop
.left:
    call tet_move_left
    call tet_draw
    jmp .loop
.right:
    call tet_move_right
    call tet_draw
    jmp .loop
.rot:
    call tet_rotate
    call tet_draw
    jmp .loop
.down_key:
    call tet_down
    call tet_draw
    jmp .loop
.drop:
    call tet_hard_drop
    call tet_draw
    jmp .loop
.exit:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

tet_init:
    push ax
    push cx
    push di
    mov di, tet_field
    mov cx, 200
    xor al, al
.cl:
    mov [di], al
    inc di
    loop .cl
    mov word [tet_score], 0
    mov ah, 0
    int 0x1A
    mov [tet_tick], dx
    call tet_spawn
    pop di
    pop cx
    pop ax
    ret

tet_spawn:
    push ax
    mov ah, 0
    int 0x1A
    mov ax, dx
    xor ah, ah
    mov bl, 7
    div bl
    mov [tet_piece], ah
    mov byte [tet_rot], 0
    mov byte [tet_px], 3
    mov byte [tet_py], 0
    ; if collision at spawn => game over (clear field message handled by draw/check)
    call tet_can_place
    cmp al, 0
    jne .ok
    ; reset field as simple game-over signal by setting score high bit? simpler: clear
    mov byte [tet_py], 0
.ok:
    pop ax
    ret

; SI -> current shape data (16 bytes)
tet_shape_ptr:
    push ax
    push bx
    mov al, [tet_piece]
    mov bl, 64          ; 4 rotations * 16 bytes
    mul bl
    mov bx, ax
    mov al, [tet_rot]
    mov ah, 16
    mul ah
    add bx, ax
    mov si, tet_shapes
    add si, bx
    pop bx
    pop ax
    ret

; returns AL=1 if current piece can be placed at tet_px,tet_py,tet_rot
tet_can_place:
    push bx
    push cx
    push dx
    push si
    push di
    call tet_shape_ptr
    mov byte [g2048_moved], 1   ; reuse as ok flag (1=ok)
    xor bh, bh
.row:
    cmp bh, 4
    jae .rows_done
    xor bl, bl
.col:
    cmp bl, 4
    jae .cols_done
    mov al, [si]
    cmp al, 0
    je .next
    mov al, [tet_px]
    add al, bl
    mov dl, [tet_py]
    add dl, bh
    cmp al, 10
    jae .bad
    cmp dl, 20
    jae .bad
    ; occupied?
    push bx
    push ax
    mov al, dl
    mov ah, 10
    mul ah
    mov bx, ax
    pop ax
    xor ah, ah
    add bx, ax
    mov di, tet_field
    add di, bx
    mov al, [di]
    pop bx
    cmp al, 0
    jne .bad
.next:
    inc si
    inc bl
    jmp .col
.cols_done:
    inc bh
    jmp .row
.bad:
    mov byte [g2048_moved], 0
.rows_done:
    mov al, [g2048_moved]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret

tet_move_left:
    dec byte [tet_px]
    call tet_can_place
    cmp al, 1
    je .ok
    inc byte [tet_px]
.ok:
    ret

tet_move_right:
    inc byte [tet_px]
    call tet_can_place
    cmp al, 1
    je .ok
    dec byte [tet_px]
.ok:
    ret

tet_rotate:
    push ax
    mov al, [tet_rot]
    inc al
    and al, 3
    mov [tet_rot], al
    call tet_can_place
    cmp al, 1
    je .ok
    ; undo
    mov al, [tet_rot]
    dec al
    and al, 3
    mov [tet_rot], al
.ok:
    pop ax
    ret

tet_down:
    inc byte [tet_py]
    call tet_can_place
    cmp al, 1
    je .ok
    dec byte [tet_py]
    call tet_lock
    call tet_clear_lines
    call tet_spawn
    ; if can't place after spawn -> game over
    call tet_can_place
    cmp al, 1
    je .ok
    ; game over: show message and wait key
    mov dh, 12
    mov dl, 22
    call mines_set_cursor
    mov si, tet_over_msg
    call print_string
    xor ax, ax
    int 0x16
    cmp al, 'r'
    je .restart
    cmp al, 'R'
    je .restart
    ; exit by setting py to sentinel? just reinit on next loop via R; else ignore
    jmp .ok
.restart:
    call tet_init
.ok:
    ret

tet_hard_drop:
.hd:
    inc byte [tet_py]
    call tet_can_place
    cmp al, 1
    je .hd
    dec byte [tet_py]
    call tet_lock
    call tet_clear_lines
    call tet_spawn
    ret

tet_lock:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call tet_shape_ptr
    xor bh, bh
.row:
    cmp bh, 4
    jae .done
    xor bl, bl
.col:
    cmp bl, 4
    jae .next_row
    mov al, [si]
    cmp al, 0
    je .next
    mov al, [tet_px]
    add al, bl
    mov dl, [tet_py]
    add dl, bh
    cmp al, 10
    jae .next
    cmp dl, 20
    jae .next
    push bx
    push ax
    mov al, dl
    mov ah, 10
    mul ah
    mov bx, ax
    pop ax
    xor ah, ah
    add bx, ax
    mov di, tet_field
    add di, bx
    mov byte [di], 1
    pop bx
.next:
    inc si
    inc bl
    jmp .col
.next_row:
    inc bh
    jmp .row
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

tet_clear_lines:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov byte [mine_tmp_y], 19
.row:
    cmp byte [mine_tmp_y], 0xFF
    je .done
    ; check full
    mov al, [mine_tmp_y]
    mov ah, 10
    mul ah
    mov si, tet_field
    add si, ax
    mov cx, 10
    xor bx, bx
.chk:
    cmp byte [si+bx], 0
    je .notfull
    inc bx
    loop .chk
    ; full line: move everything down
    add word [tet_score], 10
    mov al, [mine_tmp_y]
    cmp al, 0
    je .clear_top
    xor ch, ch
    mov cl, al            ; number of rows to move down
.mv:
    ; copy row cx-1 to cx
    push cx
    mov al, cl
    dec al
    mov ah, 10
    mul ah
    mov si, tet_field
    add si, ax
    mov di, si
    add di, 10
    mov cx, 10
.cpy:
    mov al, [si]
    mov [di], al
    inc si
    inc di
    loop .cpy
    pop cx
    loop .mv
.clear_top:
    mov di, tet_field
    mov cx, 10
.top:
    mov byte [di], 0
    inc di
    loop .top
    ; recheck same row
    jmp .row
.notfull:
    dec byte [mine_tmp_y]
    jmp .row
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

tet_draw:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    ; title
    mov dh, 1
    mov dl, 28
    call mines_set_cursor
    mov si, tet_title
    call print_string
    mov dh, 2
    mov dl, 18
    call mines_set_cursor
    mov si, tet_help
    call print_string
    mov dh, 3
    mov dl, 28
    call mines_set_cursor
    mov si, tet_score_msg
    call print_string
    mov ax, [tet_score]
    call print_number_ax
    mov si, tet_pad
    call print_string
    ; border + field
    mov byte [mine_tmp_y], 0
.row:
    mov dh, [mine_tmp_y]
    add dh, 4
    mov dl, 25
    call mines_set_cursor
    mov al, '|'
    call mines_putc_plain
    mov byte [mine_tmp_x], 0
.col:
    ; is field occupied or current piece?
    call tet_cell_filled
    cmp al, 0
    je .empty
    mov al, '#'
    mov bl, 0x0A
    call mines_putc_attr
    jmp .next
.empty:
    mov al, '.'
    mov bl, 0x08
    call mines_putc_attr
.next:
    inc byte [mine_tmp_x]
    cmp byte [mine_tmp_x], 10
    jb .col
    mov al, '|'
    mov bl, 0x07
    call mines_putc_attr
    inc byte [mine_tmp_y]
    cmp byte [mine_tmp_y], 20
    jb .row
    ; bottom
    mov dh, 24
    mov dl, 25
    call mines_set_cursor
    mov si, g2048_sep
    call print_string
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; returns AL=1 if cell mine_tmp_x, mine_tmp_y is filled (field or active piece)
tet_cell_filled:
    push bx
    push cx
    push dx
    push si
    push di
    ; check field
    mov al, [mine_tmp_y]
    mov ah, 10
    mul ah
    mov bl, [mine_tmp_x]
    xor bh, bh
    add ax, bx
    mov si, tet_field
    add si, ax
    cmp byte [si], 0
    jne .yes
    ; check active piece
    call tet_shape_ptr
    xor bh, bh
.pr:
    cmp bh, 4
    jae .no
    xor bl, bl
.pc:
    cmp bl, 4
    jae .prn
    mov al, [si]
    cmp al, 0
    je .pn
    mov al, [tet_px]
    add al, bl
    mov dl, [tet_py]
    add dl, bh
    cmp al, [mine_tmp_x]
    jne .pn
    cmp dl, [mine_tmp_y]
    jne .pn
    jmp .yes
.pn:
    inc si
    inc bl
    jmp .pc
.prn:
    inc bh
    jmp .pr
.no:
    xor al, al
    jmp .done
.yes:
    mov al, 1
.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
