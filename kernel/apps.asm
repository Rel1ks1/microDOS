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
