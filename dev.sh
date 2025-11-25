#!/bin/bash

set -e

export TARGET=i686-elf
omggcc=$TARGET-gcc
omgas=$TARGET-as
export PATH="$HOME/opt/cross/bin:$PATH"

self=$0
op=$1

echo "op: '$op'"
case $op in 
	"asm")
		"$omgas" ./boot.s -o ./out/boot.o
		;;
	"c")
		"$omggcc" -c kernel.c -o ./out/kernel.o -std=gnu99 -ffreestanding -O2 -Wall -Wextra
		;;
	"iso")
		mkdir -p out/isodir/boot/grub
		cp ./out/omgos.bin ./out/isodir/boot/omgos.bin
		cp ./grub.cfg ./out/isodir/boot/grub/grub.cfg
		grub-mkrescue -o ./out/omgos.iso ./out/isodir
		;;
	"build")
		"$self" asm
		"$self" c
		"$omggcc" -T linker.ld -o ./out/omgos.bin -ffreestanding -O2 -nostdlib ./out/boot.o ./out/kernel.o -lgcc
		grub-file --is-x86-multiboot ./out/omgos.bin || echo "ERROR: omgos.bin is not a valid multiboot file"
		"$self" iso
		;;
	"run")
		"$self" build
		qemu-system-i386 -cdrom ./out/omgos.iso -display sdl
		;;
	*)
	echo "unknown '$op'"
	;;
esac
