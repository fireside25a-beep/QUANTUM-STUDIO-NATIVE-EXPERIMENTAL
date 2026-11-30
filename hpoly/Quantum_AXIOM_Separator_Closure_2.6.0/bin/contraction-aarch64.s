	.text
	.file	"contraction.ll"
	.globl	qax_add
	.p2align	2
	.type	qax_add,@function
qax_add:
	.cfi_startproc
	cbz	x3, .LBB0_4
	mov	x8, xzr
.LBB0_2:
	ldr	x9, [x1], #8
	ldr	x10, [x2], #8
	adds	x9, x9, x10
	cset	w10, hs
	adds	x9, x9, x8
	csinc	w8, w10, wzr, lo
	subs	x3, x3, #1
	str	x9, [x0], #8
	b.ne	.LBB0_2
	cmp	w8, #0
	mov	w8, #66
	csel	x0, x8, xzr, ne
	ret
.LBB0_4:
	mov	w0, #65
	ret
.Lfunc_end0:
	.size	qax_add, .Lfunc_end0-qax_add
	.cfi_endproc

	.globl	qax_mul
	.p2align	2
	.type	qax_mul,@function
qax_mul:
	.cfi_startproc
	cbz	x3, .LBB1_14
	mov	x8, xzr
.LBB1_2:
	str	xzr, [x0, x8, lsl #3]
	add	x8, x8, #1
	cmp	x3, x8
	b.ne	.LBB1_2
	add	x11, x2, x3, lsl #3
	mov	x9, xzr
	mov	x10, xzr
	mov	w8, #66
	b	.LBB1_5
.LBB1_4:
	add	x10, x10, #1
	sub	x9, x9, #1
.LBB1_5:
	cmp	x10, x3
	b.eq	.LBB1_15
	ldr	x12, [x1, x10, lsl #3]
	cbz	x12, .LBB1_4
	mov	x13, xzr
	mov	x14, x2
	mov	x15, x10
.LBB1_8:
	ldr	x16, [x14], #8
	ldr	x18, [x0, x15, lsl #3]
	mul	x17, x12, x16
	umulh	x16, x12, x16
	adds	x17, x17, x18
	cinc	x16, x16, hs
	adds	x13, x17, x13
	str	x13, [x0, x15, lsl #3]
	add	x15, x15, #1
	cinc	x13, x16, hs
	cmp	x3, x15
	b.ne	.LBB1_8
	cbnz	x13, .LBB1_13
	mov	x12, x9
.LBB1_11:
	cbz	x12, .LBB1_4
	ldr	x13, [x11, x12, lsl #3]
	add	x12, x12, #1
	cbz	x13, .LBB1_11
.LBB1_13:
	mov	x0, x8
	ret
.LBB1_14:
	mov	w8, #65
	mov	x0, x8
	ret
.LBB1_15:
	mov	x0, xzr
	ret
.Lfunc_end1:
	.size	qax_mul, .Lfunc_end1-qax_mul
	.cfi_endproc

	.globl	qax_project
	.p2align	2
	.type	qax_project,@function
qax_project:
	.cfi_startproc
	mov	x9, xzr
	mov	x8, xzr
	cbz	x1, .LBB2_2
.LBB2_1:
	and	x10, x1, #0x1
	lsr	x1, x1, #1
	and	x11, x0, x10
	lsr	x0, x0, #1
	lsl	x11, x11, x9
	add	x9, x9, x10
	orr	x8, x8, x11
	cbnz	x1, .LBB2_1
.LBB2_2:
	mov	x0, x8
	ret
.Lfunc_end2:
	.size	qax_project, .Lfunc_end2-qax_project
	.cfi_endproc

	.globl	qax_contract
	.p2align	2
	.type	qax_contract,@function
qax_contract:
	.cfi_startproc
	sub	sp, sp, #128
	stp	x29, x30, [sp, #32]
	stp	x28, x27, [sp, #48]
	stp	x26, x25, [sp, #64]
	stp	x24, x23, [sp, #80]
	stp	x22, x21, [sp, #96]
	stp	x20, x19, [sp, #112]
	.cfi_def_cfa_offset 128
	.cfi_offset w19, -8
	.cfi_offset w20, -16
	.cfi_offset w21, -24
	.cfi_offset w22, -32
	.cfi_offset w23, -40
	.cfi_offset w24, -48
	.cfi_offset w25, -56
	.cfi_offset w26, -64
	.cfi_offset w27, -72
	.cfi_offset w28, -80
	.cfi_offset w30, -88
	.cfi_offset w29, -96
	mov	x22, x0
	mov	w0, #65
	cbz	x22, .LBB3_11
	cbz	x1, .LBB3_11
	lsl	x8, x22, #3
	mov	x19, x7
	mov	x21, x5
	mov	x23, x4
	mov	x24, x3
	mov	x25, x2
	mov	x27, xzr
	mov	x20, x6
	stp	x8, x1, [sp, #8]
	str	x6, [sp, #24]
.LBB3_3:
	mul	x8, x27, x22
	add	x28, x6, x8, lsl #3
	mov	x8, xzr
.LBB3_4:
	cmp	x8, #0
	cset	w9, eq
	str	x9, [x20, x8, lsl #3]
	add	x8, x8, #1
	cmp	x22, x8
	b.ne	.LBB3_4
	mov	x26, xzr
	cmp	xzr, x25
	b.eq	.LBB3_10
.LBB3_6:
	ldr	x1, [x24, x26, lsl #3]
	ldr	x29, [x23, x26, lsl #3]
	mov	x0, x27
	bl	qax_project
	add	x8, x29, x0
	mov	x0, x19
	mov	x1, x28
	mul	x8, x8, x22
	mov	x3, x22
	add	x2, x21, x8, lsl #3
	bl	qax_mul
	cbnz	x0, .LBB3_11
	mov	x8, xzr
.LBB3_8:
	ldr	x9, [x19, x8, lsl #3]
	str	x9, [x20, x8, lsl #3]
	add	x8, x8, #1
	cmp	x22, x8
	b.ne	.LBB3_8
	add	x26, x26, #1
	cmp	x26, x25
	b.ne	.LBB3_6
.LBB3_10:
	ldp	x8, x1, [sp, #8]
	add	x27, x27, #1
	ldr	x6, [sp, #24]
	mov	x0, xzr
	cmp	x27, x1
	add	x20, x20, x8
	b.ne	.LBB3_3
.LBB3_11:
	ldp	x20, x19, [sp, #112]
	ldp	x22, x21, [sp, #96]
	ldp	x24, x23, [sp, #80]
	ldp	x26, x25, [sp, #64]
	ldp	x28, x27, [sp, #48]
	ldp	x29, x30, [sp, #32]
	add	sp, sp, #128
	ret
.Lfunc_end3:
	.size	qax_contract, .Lfunc_end3-qax_contract
	.cfi_endproc

	.globl	qax_marginal
	.p2align	2
	.type	qax_marginal,@function
qax_marginal:
	.cfi_startproc
	str	x30, [sp, #-64]!
	stp	x24, x23, [sp, #16]
	stp	x22, x21, [sp, #32]
	stp	x20, x19, [sp, #48]
	.cfi_def_cfa_offset 64
	.cfi_offset w19, -8
	.cfi_offset w20, -16
	.cfi_offset w21, -24
	.cfi_offset w22, -32
	.cfi_offset w23, -40
	.cfi_offset w24, -48
	.cfi_offset w30, -64
	mov	x22, x0
	mov	w0, #65
	cbz	x22, .LBB4_6
	mov	x21, x1
	cbz	x1, .LBB4_6
	mul	x8, x21, x22
	lsl	x24, x22, #3
	mov	x19, x3
	mov	x20, x2
	lsl	x23, x8, #3
.LBB4_3:
	add	x2, x20, x23
	mov	x0, x19
	mov	x1, x20
	mov	x3, x22
	bl	qax_add
	cbnz	x0, .LBB4_6
	subs	x21, x21, #1
	add	x20, x20, x24
	add	x19, x19, x24
	b.ne	.LBB4_3
	mov	x0, xzr
.LBB4_6:
	ldp	x20, x19, [sp, #48]
	ldp	x22, x21, [sp, #32]
	ldp	x24, x23, [sp, #16]
	ldr	x30, [sp], #64
	ret
.Lfunc_end4:
	.size	qax_marginal, .Lfunc_end4-qax_marginal
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
