; =============================================
; DATA
; =============================================

menu_selected db 0

menu_top:
db 0x0d, 0x0a
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a, 0

menu_title:
db 0xBA, '                    microDOS v0.9.6 Boot Menu               ', 0xBA, 0x0d, 0x0a, 0

menu_sep:
db 0xCC
times 60 db 0xCD
db 0xB9, 0x0d, 0x0a, 0

menu_item1:
db 0xBA, '    [ 1 ]  Visual16 (All Apps)                              ', 0xBA, 0x0d, 0x0a, 0
menu_item1_sel:
db 0xBA, ' >> [ 1 ]  Visual16 (All Apps)                              ', 0xBA, 0x0d, 0x0a, 0

menu_item2:
db 0xBA, '    [ 2 ]  Text Mode (Command Shell)                        ', 0xBA, 0x0d, 0x0a, 0
menu_item2_sel:
db 0xBA, ' >> [ 2 ]  Text Mode (Command Shell)                        ', 0xBA, 0x0d, 0x0a, 0

menu_bot:
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

menu_hint:
db 0x0d, 0x0a
db '  Use UP/DOWN arrows, ENTER to select', 0x0d, 0x0a, 0

v16_selected db 0

v16_top:
db 0x0d, 0x0a
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a, 0

v16_title_line:
db 0xBA, '                    microDOS Visual16 v0.9.6                ', 0xBA, 0x0d, 0x0a, 0

v16_sep:
db 0xCC
times 60 db 0xCD
db 0xB9, 0x0d, 0x0a, 0

v16_item1:
db 0xBA, '    [ 1 ]  Clock                                            ', 0xBA, 0x0d, 0x0a, 0
v16_item1_sel:
db 0xBA, ' >> [ 1 ]  Clock                                            ', 0xBA, 0x0d, 0x0a, 0

v16_item2:
db 0xBA, '    [ 2 ]  Hello                                            ', 0xBA, 0x0d, 0x0a, 0
v16_item2_sel:
db 0xBA, ' >> [ 2 ]  Hello                                            ', 0xBA, 0x0d, 0x0a, 0

v16_item3:
db 0xBA, '    [ 3 ]  Info                                             ', 0xBA, 0x0d, 0x0a, 0
v16_item3_sel:
db 0xBA, ' >> [ 3 ]  Info                                             ', 0xBA, 0x0d, 0x0a, 0

v16_item4:
db 0xBA, '    [ 4 ]  Calc                                             ', 0xBA, 0x0d, 0x0a, 0
v16_item4_sel:
db 0xBA, ' >> [ 4 ]  Calc                                             ', 0xBA, 0x0d, 0x0a, 0

v16_item5:
db 0xBA, '    [ 5 ]  Snake                                            ', 0xBA, 0x0d, 0x0a, 0
v16_item5_sel:
db 0xBA, ' >> [ 5 ]  Snake                                            ', 0xBA, 0x0d, 0x0a, 0

v16_item6:
db 0xBA, '    [ 6 ]  Neofetch                                         ', 0xBA, 0x0d, 0x0a, 0
v16_item6_sel:
db 0xBA, ' >> [ 6 ]  Neofetch                                         ', 0xBA, 0x0d, 0x0a, 0

v16_item7:
db 0xBA, '    [ 7 ]  Editor                                           ', 0xBA, 0x0d, 0x0a, 0
v16_item7_sel:
db 0xBA, ' >> [ 7 ]  Editor                                           ', 0xBA, 0x0d, 0x0a, 0

v16_item8:
db 0xBA, '    [ 8 ]  Graphics                                         ', 0xBA, 0x0d, 0x0a, 0
v16_item8_sel:
db 0xBA, ' >> [ 8 ]  Graphics                                         ', 0xBA, 0x0d, 0x0a, 0

v16_item9:
db 0xBA, '    [ 9 ]  Files (DIR)                                      ', 0xBA, 0x0d, 0x0a, 0
v16_item9_sel:
db 0xBA, ' >> [ 9 ]  Files (DIR)                                      ', 0xBA, 0x0d, 0x0a, 0

v16_item10:
db 0xBA, '    [ 10]  Minesweeper                                      ', 0xBA, 0x0d, 0x0a, 0
v16_item10_sel:
db 0xBA, ' >> [ 10]  Minesweeper                                      ', 0xBA, 0x0d, 0x0a, 0

v16_item11:
db 0xBA, '    [ 11]  Exit to Text Mode                                ', 0xBA, 0x0d, 0x0a, 0
v16_item11_sel:
db 0xBA, ' >> [ 11]  Exit to Text Mode                                ', 0xBA, 0x0d, 0x0a, 0

v16_bot:
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_hint:
db 0x0d, 0x0a
db '  UP/DOWN - select, ENTER - open, ESC - exit', 0x0d, 0x0a, 0

v16_clock_top:
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a, 0
v16_clock_title:
db 0xBA, '                        CLOCK APP                           ', 0xBA, 0x0d, 0x0a, 0
v16_clock_sep:
db 0xCC
times 60 db 0xCD
db 0xB9, 0x0d, 0x0a, 0
v16_clock_empty:
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a, 0
v16_clock_label:
db 0xBA, '                        Time: ', 0
v16_clock_pad:
db '                         ', 0xBA, 0x0d, 0x0a, 0
v16_clock_hint:
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xBA, '                  Press any key to return...                ', 0xBA, 0x0d, 0x0a, 0
v16_clock_bot:
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_hello_screen:
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a
db 0xBA, '                        HELLO APP                           ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xBA, '                  Welcome to microDOS!                      ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xBA, '                  Press any key to return...                ', 0xBA, 0x0d, 0x0a
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_info_screen:
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a
db 0xBA, '                       SYSTEM INFO                          ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xBA, '                     microDOS v0.9.6                        ', 0xBA, 0x0d, 0x0a
db 0xBA, '                      16-bit Real Mode                      ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xBA, '                  Press any key to return...                ', 0xBA, 0x0d, 0x0a
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_calc_screen:
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a
db 0xBA, '                     CALCULATOR APP                         ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_neofetch_screen:
db 0xC9
times 60 db 0xCD
db 0xBB, 0x0d, 0x0a
db 0xBA, '                      NEOFETCH APP                          ', 0xBA, 0x0d, 0x0a
db 0xBA, '                                                            ', 0xBA, 0x0d, 0x0a
db 0xC8
times 60 db 0xCD
db 0xBC, 0x0d, 0x0a, 0

v16_press_key:
db 0x0d, 0x0a, 'Press any key to return...', 0

editor_bar:
db ' microDOS Editor | ESC: Exit | "save" to store            ', 0

banner          db 'microDOS v0.9.6 PyShell - 16-bit OS', 0x0d, 0x0a
                db 'type "help", "run FILE" for scripts', 0x0d, 0x0a, 0
prompt          db '> ', 0
unknown_msg     db 'unknown command', 0x0d, 0x0a, 0
help_msg        db 'commands:', 0x0d, 0x0a
                db '  help dir type save del copy ren edit run', 0x0d, 0x0a
                db '  time date clear cls info neofetch calc mem ver', 0x0d, 0x0a
                db '  snake mines tetris 2048 gfx visual16 theme beep reboot', 0x0d, 0x0a
                db '', 0x0d, 0x0a
                db 'script example:', 0x0d, 0x0a
                db '  x = 5', 0x0d, 0x0a
                db '  name = "World"', 0x0d, 0x0a
                db '  print("Hi ", name)', 0x0d, 0x0a
                db '  if x > 3:', 0x0d, 0x0a
                db '      print("big")', 0x0d, 0x0a
                db '  else:', 0x0d, 0x0a
                db '      print("small")', 0x0d, 0x0a
                db '  input("name? ")', 0x0d, 0x0a, 0
time_msg        db 'time: ', 0
date_msg        db 'date: ', 0
ver_msg         db 'microDOS v0.9.6 (16-bit real mode)', 0x0d, 0x0a, 0
mem_msg         db 'Base memory: ', 0
mem_kb_msg      db ' KB', 0x0d, 0x0a, 0
beep_msg        db 'Beep!', 0x0d, 0x0a, 0
colon           db ':', 0
reboot_msg      db 'reboot...', 0x0d, 0x0a, 0
info_msg        db 'microDOS v0.9.6 PyShell', 0x0d, 0x0a
                db '16-bit Real Mode, FlatFS', 0x0d, 0x0a
                db 'Python-like script engine', 0x0d, 0x0a, 0
crlf            db 0x0d, 0x0a, 0

neo_logo        db 0x0d, 0x0a
                db '_   _  ____ ____  ____  ____  ____  ____ ', 0x0d, 0x0a
                db '/ \__/|/ \/   _Y  __\/  _ \/  _ \/  _ \/ ___\\', 0x0d, 0x0a
                db '| |\/||| ||  / |  \/|| / \|| | \|| / \||    \\', 0x0d, 0x0a
                db '| |  ||| ||  \_|    /| \_/|| |_/|| \_/|\___ |', 0x0d, 0x0a
                db '\_/  \|\_/\____|_/\_\\____/\____/\____/\____/', 0x0d, 0x0a
                db 0
neo_os          db 'OS:           microDOS 0.9.6', 0x0d, 0x0a, 0
neo_kernel      db 'Kernel:       16-bit x86', 0x0d, 0x0a, 0
neo_arch        db 'Architecture: 8086/80286', 0x0d, 0x0a, 0
neo_time_label  db 'Time:         ', 0
neo_mem_label   db 'Memory:       ', 0
neo_mem_unit    db ' KB', 0x0d, 0x0a, 0
neo_bios_label  db 'BIOS:         ', 0
neo_bios_ok     db 'IBM PC/AT compatible', 0x0d, 0x0a, 0

calc_prompt     db 'Calc: ', 0
calc_result     db '= ', 0
calc_error      db 'Error!', 0x0d, 0x0a, 0
calc_divzero    db 'Division by zero!', 0x0d, 0x0a, 0

theme_white     db 'white', 0
theme_black     db 'black', 0
theme_ok_white  db 'Theme: WHITE', 0x0d, 0x0a, 0
theme_ok_black  db 'Theme: BLACK', 0x0d, 0x0a, 0
theme_unknown   db 'Unknown theme.', 0x0d, 0x0a, 0
theme_help      db 'Usage: theme white / theme black', 0x0d, 0x0a, 0

snake_over_msg  db 'Game Over! Press any key...', 0x0d, 0x0a, 0
snake_len       db 4
snake_dir       db 1
apple_x         db 20
apple_y         db 8
snake_x         times 64 db 0
snake_y         times 64 db 0

cmd_dir         db 'dir', 0
cmd_type        db 'type', 0
cmd_save        db 'save', 0
cmd_help        db 'help', 0
cmd_time        db 'time', 0
cmd_clear       db 'clear', 0
cmd_info        db 'info', 0
cmd_reboot      db 'reboot', 0
cmd_neofetch    db 'neofetch', 0
cmd_calc        db 'calc', 0
cmd_del         db 'del ', 0
cmd_copy        db 'copy ', 0
cmd_ren         db 'ren ', 0
cmd_snake       db 'snake', 0
cmd_mines       db 'mines', 0
cmd_date        db 'date', 0
cmd_ver         db 'ver', 0
cmd_mem         db 'mem', 0
cmd_cls         db 'cls', 0
cmd_beep        db 'beep', 0
cmd_tetris      db 'tetris', 0
cmd_2048        db '2048', 0
cmd_theme       db 'theme', 0
cmd_edit        db 'edit', 0
cmd_gfx         db 'gfx', 0
cmd_visual16    db 'visual16', 0
cmd_run         db 'run', 0

kw_if           db 'if ', 0
kw_else         db 'else', 0
kw_print        db 'print(', 0
kw_input        db 'input(', 0

run_not_found   db 'Script not found.', 0x0d, 0x0a, 0
run_usage       db 'Usage: run FILENAME', 0x0d, 0x0a, 0
run_done        db 'Script finished.', 0x0d, 0x0a, 0

var_input_name  db 'v_input', 0

fs_dir_title    db ' microDOS FlatFS Directory:', 0x0d, 0x0a
                db ' NAME        SIZE', 0x0d, 0x0a
                db ' -----------------------', 0x0d, 0x0a, 0
fs_col_sep      db '  ', 0
fs_bytes_lbl    db ' B', 0x0d, 0x0a, 0
fs_empty_lbl    db ' (no files on disk)', 0x0d, 0x0a, 0
fs_prompt_name  db 'Filename: ', 0
fs_prompt_save  db 'Save as filename: ', 0
fs_not_found    db 'File not found!', 0x0d, 0x0a, 0
fs_del_ok       db 'File deleted.', 0x0d, 0x0a, 0
fs_copy_ok      db 'File copied.', 0x0d, 0x0a, 0
fs_ren_ok       db 'File renamed.', 0x0d, 0x0a, 0
fs_usage_del    db 'Usage: del NAME', 0x0d, 0x0a, 0
fs_usage_copy   db 'Usage: copy SRC DST', 0x0d, 0x0a, 0
fs_usage_ren    db 'Usage: ren SRC DST', 0x0d, 0x0a, 0
fs_same_name    db 'Source and dest are same', 0x0d, 0x0a, 0
fs_save_ok      db 'File saved.', 0x0d, 0x0a, 0
fs_err_full     db 'Directory full!', 0x0d, 0x0a, 0
fs_err_empty_buf db 'Editor empty! Write text first.', 0x0d, 0x0a, 0
fs_err_read     db 'Disk read error!', 0x0d, 0x0a, 0
fs_err_write    db 'Disk write error!', 0x0d, 0x0a, 0

boot_drive      db 0x00

input_buffer    times 64 db 0

editor_len      dw 0
editor_cur      dw 0
editor_buffer   times 1024 db 0

fs_dir_buffer   times 512 db 0
fs_file_buffer  times 1024 db 0

gfx_title       db 'microDOS 0.9.6 Graphics', 0
gfx_box_text    db 'Mode 13h', 0
gfx_hint        db 'Press any key to return...', 0

script_buffer   times 1024 db 0
script_ptr      dw 0

line_buffer     times 128 db 0
cur_indent      dw 0

if_stack        times 8 db 0
if_depth        db 0

cond_buffer     times 64 db 0
arg1_buffer     times 32 db 0
arg2_buffer     times 32 db 0

tmp_si          dw 0
print_tmp_si    dw 0
tmp_di          dw 0

var_count       db 0
var_names       times 16 * 16 db 0
var_values      times 16 * 16 db 0

; --- Minesweeper data ---
mines_title       db 'MICRODOS MINESWEEPER', 0
mines_help        db 'Arrows=move  Space=open  F=flag  R=restart  Esc=exit', 0
mines_border_top  db '+--------------------+', 0
mines_border_bot  db '+--------------------+', 0
mines_status_play db 'Mines left: ', 0
mines_status_win  db 'YOU WIN! Press R or Esc        ', 0
mines_status_lose db 'BOOM! Game over. R or Esc      ', 0
mines_status_blank db '                                        ', 0

mine_board      times 100 db 0
mine_state      times 100 db 0
mine_fstack     times 220 db 0   ; x,y pairs stack
mine_fsp        dw 0
mine_cur_x      db 0
mine_cur_y      db 0
mine_tmp_x      db 0
mine_tmp_y      db 0
mine_nx         db 0
mine_ny         db 0
mine_tx         db 0
mine_ty         db 0
mine_game_over  db 0
mine_win        db 0
mine_seed       dw 12345

; --- FS extra buffers ---
fs_name_buf     times 13 db 0
fs_name2_buf    times 13 db 0
fs_tmp_word     dw 0
fs_tmp_len      dw 0

hist_buf        times 512 db 0
hist_count      db 0
hist_next       db 0
hist_view       db 0

; --- 2048 data ---
g2048_title     db '2048 (text mode)', 0
g2048_help      db 'Arrows=move R=restart Esc=exit', 0
g2048_score_msg db 'Score: ', 0
g2048_pad       db '      ', 0
g2048_sep       db '+------+------+------+------+', 0
g2048_empty     db '    ', 0
g2048_over      db 'GAME OVER! R / Esc      ', 0
g2048_win       db 'YOU WIN! R / Esc        ', 0
g2048_num       times 6 db 0
g2048_board     times 16 dw 0
g2048_line      times 4 dw 0
g2048_tmp       times 4 dw 0
g2048_score     dw 0
g2048_moved     db 0

; --- Tetris data ---
tet_title       db 'TETRIS (text mode)', 0
tet_help        db 'Arrows=move/rotate  Space=drop  Esc=exit', 0
tet_score_msg   db 'Score: ', 0
tet_over_msg    db 'GAME OVER! R / Esc', 0
tet_pad         db '      ', 0
tet_field       times 200 db 0   ; 10x20
tet_piece       db 0
tet_rot         db 0
tet_px          db 0
tet_py          db 0
tet_score       dw 0
tet_tick        dw 0
; pieces: 7 pieces * 4 rotations * 4 rows (bitmask in low 4 bits)
; I, O, T, S, Z, J, L
tet_shapes:
; I
db 0,0,0,0, 1,1,1,1, 0,0,0,0, 0,0,0,0
db 0,0,1,0, 0,0,1,0, 0,0,1,0, 0,0,1,0
db 0,0,0,0, 0,0,0,0, 1,1,1,1, 0,0,0,0
db 0,1,0,0, 0,1,0,0, 0,1,0,0, 0,1,0,0
; O
db 0,1,1,0, 0,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,1,0, 0,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,1,0, 0,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,1,0, 0,1,1,0, 0,0,0,0, 0,0,0,0
; T
db 0,1,0,0, 1,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,0,0, 0,1,1,0, 0,1,0,0, 0,0,0,0
db 0,0,0,0, 1,1,1,0, 0,1,0,0, 0,0,0,0
db 0,1,0,0, 1,1,0,0, 0,1,0,0, 0,0,0,0
; S
db 0,1,1,0, 1,1,0,0, 0,0,0,0, 0,0,0,0
db 0,1,0,0, 0,1,1,0, 0,0,1,0, 0,0,0,0
db 0,0,0,0, 0,1,1,0, 1,1,0,0, 0,0,0,0
db 1,0,0,0, 1,1,0,0, 0,1,0,0, 0,0,0,0
; Z
db 1,1,0,0, 0,1,1,0, 0,0,0,0, 0,0,0,0
db 0,0,1,0, 0,1,1,0, 0,1,0,0, 0,0,0,0
db 0,0,0,0, 1,1,0,0, 0,1,1,0, 0,0,0,0
db 0,1,0,0, 1,1,0,0, 1,0,0,0, 0,0,0,0
; J
db 1,0,0,0, 1,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,1,0, 0,1,0,0, 0,1,0,0, 0,0,0,0
db 0,0,0,0, 1,1,1,0, 0,0,1,0, 0,0,0,0
db 0,1,0,0, 0,1,0,0, 1,1,0,0, 0,0,0,0
; L
db 0,0,1,0, 1,1,1,0, 0,0,0,0, 0,0,0,0
db 0,1,0,0, 0,1,0,0, 0,1,1,0, 0,0,0,0
db 0,0,0,0, 1,1,1,0, 1,0,0,0, 0,0,0,0
db 1,1,0,0, 0,1,0,0, 0,1,0,0, 0,0,0,0
