qemu-system-x86_64 -bios /usr/share/ovmf/OVMF.fd \
    -drive if=ide,file=fat:rw:image,index=0,media=disk,format=raw \
    -drive if=ide,file=fs.img,index=1,media=disk,format=raw \
    -m 2048 -smp 1 \
    -serial mon:stdio \
    -vga std