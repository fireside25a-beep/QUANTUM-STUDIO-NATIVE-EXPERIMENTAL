/* Vine HyperTP fixed 1.44M floppy read-only BIOS bootstrap; no host disk writes. */
.code16
.section .text
.global _start
_start:
    cli
    xorw %ax,%ax
    movw %ax,%ds
    movw %ax,%ss
    movw $0x7c00,%sp
    sti
    movb %dl,boot_drive
    movb $0x02,%ah        /* BIOS disk READ, never WRITE */
    movb $STAGE_SECTORS,%al
    movb $0,%ch
    movb $2,%cl
    movb $0,%dh
    movb boot_drive,%dl
    movw $0x1000,%bx
    movw %bx,%es
    xorw %bx,%bx
    int $0x13
    jc read_error
    movw $0x0013,%ax     /* VGA 320x200x256, firmware video only */
    int $0x10
    ljmp $0x1000,$0x0000
read_error:
    cli
error_halt:
    hlt
    jmp error_halt
boot_drive: .byte 0
.org 510
.word 0xaa55
