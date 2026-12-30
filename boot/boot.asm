; microDOS boot sector
; Loads kernel from disk to 0x1000:0000 and jumps to it.
; Robust: preserves BIOS boot drive, uses INT 13h extensions when available,
; falls back to CHS using queried drive geometry.

[org 0x7C00]
[bits 16]

%define KERNEL_SEG      0x1000
%define KERNEL_OFF      0x0000
%define KERNEL_SECTORS  128

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    mov si, msg_loading
    call print

    ; reset disk
    xor ax, ax
    mov dl, [boot_drive]
    int 0x13

    ; try LBA extensions (AH=41h)
    mov ah, 0x41
    mov bx, 0x55AA
    mov dl, [boot_drive]
    int 0x13
    jc .no_ext
    cmp bx, 0xAA55
    jne .no_ext
    test cx, 1
    jz .no_ext

    ; Extended read (AH=42h) - load all sectors at once
    mov si, dap
    mov ah, 0x42
    mov dl, [boot_drive]
    int 0x13
    jnc .load_done
    ; fallthrough to CHS on failure

.no_ext:
    ; Query drive params for CHS
    mov ah, 0x08
    mov dl, [boot_drive]
    xor di, di
    mov es, di                  ; ES:DI = 0 for some BIOSes
    int 0x13
    jc .chs_default

    ; CL bits 0-5 = sectors per track, DH = max head index
    mov al, cl
    and al, 0x3F
    mov [spt], al
    mov al, dh
    inc al
    mov [heads], al
    jmp .chs_ready

.chs_default:
    ; floppy defaults
    mov byte [spt], 18
    mov byte [heads], 2

.chs_ready:
    ; reload ES for destination
    mov ax, KERNEL_SEG
    mov es, ax
    xor bx, bx

    mov byte [sector], 2        ; LBA 1 = second sector
    mov byte [head], 0
    mov byte [cyl], 0
    mov word [remaining], KERNEL_SECTORS

.chs_loop:
    cmp word [remaining], 0
    je .load_done

    mov ah, 0x02
    mov al, 1
    mov ch, [cyl]
    mov cl, [sector]
    mov dh, [head]
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    add bx, 512
    dec word [remaining]

    ; advance CHS
    inc byte [sector]
    mov al, [spt]
    inc al
    cmp byte [sector], al
    jb .chs_loop
    mov byte [sector], 1
    inc byte [head]
    mov al, [heads]
    cmp byte [head], al
    jb .chs_loop
    mov byte [head], 0
    inc byte [cyl]
    jmp .chs_loop

.load_done:
    mov si, msg_ok
    call print
    mov dl, [boot_drive]
    jmp KERNEL_SEG:KERNEL_OFF

disk_error:
    mov [disk_err_code], ah
    mov si, msg_error
    call print
    mov al, [disk_err_code]
    call print_hex
    mov si, msg_crlf
    call print
.hang:
    hlt
    jmp .hang

print:
    push ax
    push si
.loop:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    jmp .loop
.done:
    pop si
    pop ax
    ret

print_hex:
    push ax
    push bx
    mov bl, al
    shr al, 4
    call .nibble
    mov al, bl
    and al, 0x0F
    call .nibble
    pop bx
    pop ax
    ret
.nibble:
    cmp al, 9
    jbe .digit
    add al, 'A' - 10
    jmp .out
.digit:
    add al, '0'
.out:
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    ret

; Disk Address Packet for INT 13h AH=42h
dap:
    db 0x10             ; size
    db 0                ; reserved
    dw KERNEL_SECTORS   ; sectors to read
    dw KERNEL_OFF       ; offset
    dw KERNEL_SEG       ; segment
    dq 1                ; starting LBA (sector 1 = second sector)

boot_drive    db 0
sector        db 0
head          db 0
cyl           db 0
spt           db 18
heads         db 2
remaining     dw 0
disk_err_code db 0

msg_loading db 'microDOS: loading kernel...', 13, 10, 0
msg_ok      db 'microDOS: kernel loaded', 13, 10, 0
msg_error   db 'Disk read error, code: ', 0
msg_crlf    db 13, 10, 0

times 510 - ($ - $$) db 0
dw 0xAA55
