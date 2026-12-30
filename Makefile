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

# Optional: build bootable ISO (El Torito floppy emulation) if tool is available
iso: $(IMAGE)
	@mkdir -p $(BUILD)/iso
	@cp $(IMAGE) $(BUILD)/iso/microdos.img
	@if command -v xorriso >/dev/null 2>&1; then \
		xorriso -as mkisofs -o $(BUILD)/microdos.iso -V MICRODOS -b microdos.img $(BUILD)/iso; \
	elif command -v genisoimage >/dev/null 2>&1; then \
		genisoimage -o $(BUILD)/microdos.iso -V MICRODOS -b microdos.img $(BUILD)/iso; \
	elif command -v mkisofs >/dev/null 2>&1; then \
		mkisofs -o $(BUILD)/microdos.iso -V MICRODOS -b microdos.img $(BUILD)/iso; \
	else \
		echo "No ISO tool found (xorriso/genisoimage/mkisofs). IMG is available at $(IMAGE)"; exit 1; \
	fi

clean:
	rm -rf $(BUILD)

.PHONY: all run run-hdd iso clean
