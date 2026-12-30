ASM=nasm
BUILD=build
BOOT=$(BUILD)/boot.bin
KERNEL=$(BUILD)/kernel.bin
IMAGE=$(BUILD)/microdos.img

all: $(IMAGE)

$(BUILD):
	mkdir -p $(BUILD)

$(BOOT): boot/boot.asm | $(BUILD)
	$(ASM) -f bin $< -o $@

$(KERNEL): kernel/kernel.asm kernel/entry.asm kernel/shell.asm kernel/apps.asm kernel/data.asm | $(BUILD)
	$(ASM) -f bin -I kernel/ $< -o $@

$(IMAGE): $(BOOT) $(KERNEL)
	cat $(BOOT) $(KERNEL) > $@
	truncate -s 1474560 $@

# Floppy boot (recommended for this image format)
run: $(IMAGE)
	qemu-system-i386 -fda $(IMAGE) -boot a

# HDD boot (also works; bootloader supports LBA/CHS)
run-hdd: $(IMAGE)
	qemu-system-i386 -drive format=raw,file=$(IMAGE) -boot c

clean:
	rm -rf $(BUILD)

.PHONY: all run run-hdd clean
