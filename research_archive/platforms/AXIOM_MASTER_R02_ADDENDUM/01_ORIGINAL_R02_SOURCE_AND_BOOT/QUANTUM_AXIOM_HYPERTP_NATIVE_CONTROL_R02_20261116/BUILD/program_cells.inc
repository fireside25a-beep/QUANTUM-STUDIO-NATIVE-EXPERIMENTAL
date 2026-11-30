    /* 0: HyperTP SOURCE = FRAME 7 */
    movw frame,%ax
    addw $7,%ax
    movw %ax,node_values+0
    /* 1: HyperTP SPIN = FRAME 19 */
    movw frame,%ax
    addw $19,%ax
    movw %ax,node_values+2
    /* 2: HyperTP BRAID = XOR SOURCE SPIN */
    movw node_values+0,%ax
    movw node_values+2,%bx
    xorw %bx,%ax
    movw %ax,node_values+4
    /* 3: HyperTP FIELD = CONST 13 */
    movw $13,%ax
    movw %ax,node_values+6
    /* 4: HyperTP WAVE = ADD BRAID FIELD */
    movw node_values+4,%ax
    movw node_values+6,%bx
    addw %bx,%ax
    movw %ax,node_values+8
    /* 5: HyperTP PHASE = XOR WAVE SOURCE */
    movw node_values+8,%ax
    movw node_values+0,%bx
    xorw %bx,%ax
    movw %ax,node_values+10
    /* 6: HyperTP RELAY = TRANSFER PHASE FIRST NEXT */
    movw node_values+10,%ax
    movw %ax,region_src_value
    movw %ax,transfer_input
    call transfer_cell
    movw %ax,node_values+12
    /* 7: HyperTP RESULT = ADD RELAY SPIN */
    movw node_values+12,%ax
    movw node_values+2,%bx
    addw %bx,%ax
    movw %ax,node_values+14
