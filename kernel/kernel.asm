; microDOS kernel (16-bit real mode)
; Split into modules for maintainability (original was a single 3367-line file).
; Build: nasm -f bin -I kernel/ kernel/kernel.asm -o build/kernel.bin

%include "entry.asm"
%include "shell.asm"
%include "apps.asm"
%include "data.asm"
