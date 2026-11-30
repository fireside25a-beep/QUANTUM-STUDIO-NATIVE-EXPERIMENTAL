/* Vine HyperTP native monitor. Freestanding BIOS display and keyboard only.
 * Three pages: live HyperTP cell values; stored QFabric QJournal capsule;
 * capability/validation status. NO filesystem, network or I/O-port commands.
 * QFabric is read-only replay data, NOT a live bare-metal executor.
 */
monitor_poll:
    movb $0x01,%ah
    int $0x16
    jz monitor_poll_done
    movb $0x00,%ah
    int $0x16
    cmpb $'1',%al
    jne poll_2
    movb $0,monitor_mode
    jmp monitor_poll_done
poll_2:
    cmpb $'2',%al
    jne poll_3
    movb $1,monitor_mode
    jmp monitor_poll_done
poll_3:
    cmpb $'3',%al
    jne poll_space
    movb $2,monitor_mode
    jmp monitor_poll_done
poll_space:
    cmpb $' ',%al
    jne poll_restart
    xorb $1,monitor_paused
    jmp monitor_poll_done
poll_restart:
    cmpb $'r',%al
    jne poll_esc
    movw $0,frame
    movw $1,epoch
    movw $0,last_nonce
    movw $1,region_src_generation
    movw $1,region_dst_generation
    movb $0,monitor_paused
    jmp monitor_poll_done
poll_esc:
    cmpb $27,%al
    jne monitor_poll_done
    movb $1,monitor_quit
monitor_poll_done:
    ret

/* Capsule is loaded by read-only BIOS floppy READ together with the stage.
 * The byte array begins at physical 0x11000 (segment 0x1100).
 */
monitor_validate_capsule:
    movb $0,monitor_capsule_valid
    movw $0x1100,%ax
    movw %ax,%fs
    cmpw $0x4651,%fs:0
    jne cap_invalid
    cmpw $0x5043,%fs:2
    jne cap_invalid
    cmpw $0x0031,%fs:4
    jne cap_invalid
    cmpw $0,%fs:6
    jne cap_invalid
    cmpw $1,%fs:8
    jne cap_invalid
    cmpw $24,%fs:10
    jne cap_invalid
    cmpw $3,%fs:12
    jne cap_invalid
    cmpw $3,%fs:14
    jne cap_invalid
    cmpb $0,%fs:19
    jne cap_invalid
    cmpw $0,%fs:22
    jne cap_invalid
    xorw %si,%si
    movw $0xffff,%bx
cap_next_byte:
    movb %fs:(%si),%al
    xorb %al,%bh
    movw $8,%cx
cap_next_bit:
    shlw $1,%bx
    jnc cap_no_xor
    xorw $0x1021,%bx
cap_no_xor:
    loop cap_next_bit
    incw %si
    cmpw $20,%si
    jb cap_next_byte
    cmpw %fs:20,%bx
    jne cap_invalid
    /* Strictly measured 0/1 values, not arbitrary receipt bytes. */
    cmpb $1,%fs:16
    ja cap_invalid
    cmpb $1,%fs:17
    ja cap_invalid
    cmpb $1,%fs:18
    ja cap_invalid
    movb $1,monitor_capsule_valid
cap_invalid:
    ret

monitor_overlay:
    movb $17,%dh
    movb $2,%dl
    movw $ui_navigation,%si
    call print_bios
    cmpb $0,monitor_mode
    jne page_qfabric
    movb $19,%dh
    movb $2,%dl
    movw $ui_cells,%si
    call print_bios
    movw node_values+14,%ax
    call print_hex16
    jmp monitor_footer
page_qfabric:
    cmpb $1,monitor_mode
    jne page_security
    call monitor_validate_capsule
    movb $19,%dh
    movb $2,%dl
    cmpb $1,monitor_capsule_valid
    jne page_invalid
    movw $ui_qfabric,%si
    call print_bios
    /* Render actual three bits from authenticated source receipt capsule. */
    movb %fs:16,%al
    call print_bit
    movb %fs:17,%al
    call print_bit
    movb %fs:18,%al
    call print_bit
    jmp monitor_footer
page_invalid:
    movw $ui_invalid,%si
    call print_bios
    jmp monitor_footer
page_security:
    movb $19,%dh
    movb $2,%dl
    movw $ui_security,%si
    call print_bios
monitor_footer:
    movb $22,%dh
    movb $2,%dl
    movw $ui_footer,%si
    call print_bios
    ret
print_bit:
    addb $'0',%al
    movb $0x0e,%ah
    movw $0x000f,%bx
    int $0x10
    ret
print_hex16:
    pushw %bx
    pushw %cx
    movw %ax,%bx
    movb $4,%cl
hex_one:
    rolw $4,%bx
    movb %bl,%al
    andb $15,%al
    cmpb $10,%al
    jb hex_digit
    addb $7,%al
hex_digit:
    addb $48,%al
    movb $0x0e,%ah
    pushw %bx
    movw $0x000f,%bx
    int $0x10
    popw %bx
    decb %cl
    jnz hex_one
    popw %cx
    popw %bx
    ret

monitor_mode:          .byte 0
monitor_paused:        .byte 0
monitor_quit:          .byte 0
monitor_capsule_valid: .byte 0
ui_navigation: .asciz "1 CELLS  2 QFABRIC  3 SAFETY"
ui_cells:      .asciz "LIVE CELL OUTPUT 0x"
ui_qfabric:    .asciz "QJ1 3Q 3 EVENTS = "
ui_invalid:    .asciz "QJ1 CAPSULE REJECTED"
ui_security:   .asciz "R/O QJ1 | NO HOST DISK/NET"
ui_footer:     .asciz "SPACE=PAUSE  R=RESET  ESC=HALT"
