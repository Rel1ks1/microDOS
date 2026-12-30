# microDOS (16-bit)

A small 16-bit real-mode DOS-like toy OS (boot sector + kernel) written in NASM assembly.

This project is a cleaned-up/refactored version of the original [microDOS prototype](https://github.com/Rel1ks1/microDOS), with boot fixes and a Minesweeper game.

## Features

- 16-bit real-mode boot sector + kernel (BIOS interrupts)
- Boot menu (Visual16 menu / text shell)
- Text shell with commands and a tiny script engine
- Built-in apps: editor, snake, minesweeper, tetris, 2048, clock, calc, neofetch, graphics demo, files (DIR)
- Visual16 menu (text UI)
- PC speaker beep, RTC date/time, base memory info
- Command history (Up/Down)

## What was fixed/improved vs original

- **Boot drive preserved:** bootloader keeps BIOS `DL` (boot drive) instead of hardcoding `dl=0`.
- **Reliable kernel loading:** reset disk + LBA (INT 13h AH=42h) when available, CHS fallback with queried geometry.
- **CHS rollover fixed:** no invalid sector number on track/head boundaries (fixes BIOS error `01h`).
- **Boot error diagnostics:** bootloader prints BIOS disk error code on read failure.
- **Project structure:** split monolithic 3367-line kernel into modules (`entry`, `shell`, `apps`, `data`) + `boot/` and `kernel/` layout.
- **Build workflow:** added `Makefile` (`make`, `make run`, `make clean`).
- **New game:** Minesweeper (`mines` command and Visual16 menu).

## Commands (shell)

- `help`, `dir`, `type`, `save`, `del`, `copy`, `ren`, `edit`, `run`
- `time`, `date`, `clear`/`cls`, `info`, `neofetch`, `calc`, `mem`, `ver`, `beep`
- `snake`, `mines`, `tetris`, `2048`, `gfx`, `visual16`, `theme`, `reboot`

Shell extras:
- `Up/Down` arrow: command history (last command recall)

## Minesweeper controls

- Arrow keys: move cursor
- `Space`: open cell
- `F`: place/remove flag
- `R`: restart
- `Esc`: exit to shell/menu

## Project layout

```text
.
├── Makefile
├── README.md
├── LICENSE
├── boot/
│   └── boot.asm          # MBR boot sector (loads kernel)
└── kernel/
    ├── kernel.asm        # main include file
    ├── entry.asm         # entry, menu, core I/O
    ├── shell.asm         # shell/commands/runtime
    ├── apps.asm          # apps/games (editor/snake/mines/graphics/etc.)
    └── data.asm          # strings/data/buffers
```

## Requirements

- `nasm`
- `qemu-system-i386` (for testing)

On Debian/Ubuntu:

```bash
sudo apt install nasm qemu-system-x86
```

## Build

```bash
make
```

Output image: `build/microdos.img` (1.44MB floppy image)

## Run (QEMU)

```bash
make run      # floppy boot (recommended)
# or
make run-hdd  # HDD-style boot
```

## Notes

- This is a **16-bit real-mode** prototype (not protected mode / not 32-bit).
- Kernel filesystem is a simple custom sector-based FlatFS (not FAT yet).
- GitHub Actions workflow builds `microdos.img` on push.
