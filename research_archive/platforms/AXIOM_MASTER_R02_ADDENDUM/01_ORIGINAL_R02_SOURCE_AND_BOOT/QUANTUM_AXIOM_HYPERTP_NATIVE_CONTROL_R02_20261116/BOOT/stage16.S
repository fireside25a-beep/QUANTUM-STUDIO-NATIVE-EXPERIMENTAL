/*
 * HyperTP generated-cells execution carrier: native x86 real-mode machine code,
 * NOT a C program / Linux process / ELF loader / generic bytecode interpreter.
 * The externally authored HyperTP graph is statically compiled to unique cells.
 * BIOS is needed only for legacy boot/loading, VGA mode and text overlay.
 * VGA framebuffer writes are bounded to A0000:0000..F9FF.
 */
.code16
.section .text
.global _stage
_stage:
    cli
    movw %cs,%ax
    movw %ax,%ds
    movw $0x7000,%ax
    movw %ax,%ss
    movw $0xfffe,%sp
    movw $0xa000,%ax
    movw %ax,%es
    sti
    movw $1,region_src_generation
    movw $1,region_dst_generation
    movw $1,epoch
    movw $0,last_nonce
    movw $0,frame
main_cycle:
    call monitor_poll
    cmpb $1,monitor_quit
    je finished
    cmpb $1,monitor_paused
    je monitor_draw
    cmpw $FRAME_LIMIT,frame
    jae monitor_auto_pause
    call native_cells
    cmpw $0,transfer_rejected
    jne security_halt
monitor_draw:
    call render_native
    call monitor_overlay
    call controlled_delay
    cmpb $1,monitor_paused
    je main_cycle
    incw frame
    jmp main_cycle
monitor_auto_pause:
    movb $1,monitor_paused
    jmp monitor_draw
finished:
    cli
halt_forever:
    hlt
    jmp halt_forever
security_halt:
    movw $1,security_status
    cli
    jmp halt_forever

native_cells:
    movw $0,transfer_rejected
    /* Independent native cell expressions produced from HyperTP relationships. */
    .include "program_cells.inc"
    ret

/* Copy-only, generation+authority+monotonic nonce checked. */
transfer_cell:
    cmpw $1,authority_transfer
    jne transfer_fail
    cmpw $1,region_src_owner
    jne transfer_fail
    cmpw $1,region_dst_owner
    jne transfer_fail
    movw frame,%ax
    incw %ax
    cmpw last_nonce,%ax
    jbe transfer_fail
    cmpw $0,region_src_generation
    je transfer_fail
    cmpw $0,region_dst_generation
    je transfer_fail
    /* stage new value, then commit and invalidate previous source generation */
    movw transfer_input,%ax
    movw %ax,staged_value
    movw staged_value,%ax
    movw %ax,region_dst_value
    movw $0,region_src_value
    incw region_src_generation
    incw region_dst_generation
    incw epoch
    movw frame,%ax
    incw %ax
    movw %ax,last_nonce
    movw region_dst_value,%ax
    ret
transfer_fail:
    movw $1,transfer_rejected
    xorw %ax,%ax
    ret

/* VGA 13h framebuffer access; first 64,000 bytes only. */
render_native:
    movw $0xa000,%ax
    movw %ax,%es
    xorw %di,%di
    movw $0x0101,%ax
    movw $32000,%cx
    cld
    rep stosw
    /* upper and lower trajectories */
    movw $29,rect_x
    movw $91,rect_y
    movw $270,rect_w
    movw $2,rect_h
    movb $3,rect_col
    call rect_native
    movw $29,rect_x
    movw $139,rect_y
    movb $5,rect_col
    call rect_native
    xorw %si,%si
next_node:
    cmpw $NODE_COUNT,%si
    jae nodes_finished
    movw %si,%bx
    movb node_x(%bx),%al
    xorb %ah,%ah
    movw %ax,rect_x
    movb node_y(%bx),%al
    xorb %ah,%ah
    movw %ax,rect_y
    movw %si,%bx
    shlw $1,%bx
    movw node_values(%bx),%ax
    andw $7,%ax
    addw $9,%ax
    movb %al,rect_col
    movw $28,rect_w
    movw $18,rect_h
    call rect_native
    /* inner value bar is proportional to a bounded 0..23 low-bit modulus */
    movw %si,%bx
    shlw $1,%bx
    movw node_values(%bx),%ax
    andw $23,%ax
    addw $3,%ax
    movw %ax,rect_w
    incw rect_x
    addw $7,rect_y
    movw $3,rect_h
    movb $15,rect_col
    call rect_native
    incw %si
    jmp next_node
nodes_finished:
    /* Firmware glyphs overlay the graph: output is still native VGA video. */
    movb $1,%dh
    movb $2,%dl
    movw $title,%si
    call print_bios
    movb $3,%dh
    movb $2,%dl
    movw $subtitle,%si
    call print_bios
    movb $6,%dh
    movb $2,%dl
    movw $row_one,%si
    call print_bios
    movb $13,%dh
    movb $2,%dl
    movw $row_two,%si
    call print_bios
    movb $20,%dh
    movb $2,%dl
    movw $footer,%si
    call print_bios
    ret

/* Fixed rectangle values: x<=299 y<=150 width<=270 height<=18. */
rect_native:
    pushw %ax
    pushw %bx
    pushw %cx
    pushw %dx
    pushw %di
    pushw %bp
    xorw %dx,%dx
    movw rect_y,%ax
    movw $320,%bx
    mulw %bx
    addw rect_x,%ax
    movw %ax,%di
    movw rect_h,%bp
row_rect:
    movw rect_w,%cx
    movb rect_col,%al
    rep stosb
    subw rect_w,%di
    addw $320,%di
    decw %bp
    jnz row_rect
    popw %bp
    popw %di
    popw %dx
    popw %cx
    popw %bx
    popw %ax
    ret

/* BIOS video interrupt can only change display, never storage/network. */
print_bios:
    pushw %ax
    pushw %bx
    pushw %dx
    pushw %si
    movb $2,%ah
    movb $0,%bh
    int $0x10
next_letter:
    lodsb
    testb %al,%al
    jz done_letters
    movb $0x0e,%ah
    movb $0,%bh
    movb $15,%bl
    int $0x10
    jmp next_letter
done_letters:
    popw %si
    popw %dx
    popw %bx
    popw %ax
    ret

controlled_delay:
    pushw %cx
    pushw %dx
    movw $48,%dx
wait_outer:
    movw $0xffff,%cx
wait_inner:
    loop wait_inner
    decw %dx
    jnz wait_outer
    popw %dx
    popw %cx
    ret

.align 2
node_values: .space NODE_COUNT*2
node_x: .byte 31,101,171,241,31,101,171,241
node_y: .byte 72,72,72,72,120,120,120,120
frame: .word 0
rect_x: .word 0
rect_y: .word 0
rect_w: .word 0
rect_h: .word 0
rect_col: .byte 0
region_src_owner: .word 1
region_dst_owner: .word 1
authority_transfer: .word 1
region_src_generation: .word 1
region_dst_generation: .word 1
region_src_value: .word 0
region_dst_value: .word 0
staged_value: .word 0
transfer_input: .word 0
last_nonce: .word 0
epoch: .word 1
transfer_rejected: .word 0
security_status: .word 0
title: .asciz "QUANTUM AXIOM / HYPERTP MONITOR"
subtitle: .asciz "NO LINUX GUEST  -  NATIVE CELLS"
row_one: .asciz " SOURCE    SPIN     BRAID    FIELD"
row_two: .asciz " WAVE      PHASE    RELAY    RESULT"
footer: .asciz "DISPLAY CAP | REGION TRANSFER | EPOCH"

    .include "monitor16.inc"
