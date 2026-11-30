	.text
	.file	"affine.ll"
	.p2align	2
	.type	getbit,@function
getbit:
	.cfi_startproc
	add	x8, x1, x1, lsl #5
	add	x8, x8, x2, lsr #6
	ldr	x8, [x0, x8, lsl #3]
	lsr	x8, x8, x2
	and	x0, x8, #0x1
	ret
.Lfunc_end0:
	.size	getbit, .Lfunc_end0-getbit
	.cfi_endproc

	.p2align	2
	.type	rhs,@function
rhs:
	.cfi_startproc
	mov	w8, #264
	madd	x8, x1, x8, x0
	ldr	x0, [x8, #256]
	ret
.Lfunc_end1:
	.size	rhs, .Lfunc_end1-rhs
	.cfi_endproc

	.p2align	2
	.type	swap,@function
swap:
	.cfi_startproc
	mul	x8, x3, x2
	mul	x9, x3, x1
	add	x8, x0, x8, lsl #3
	add	x9, x0, x9, lsl #3
.LBB2_1:
	ldr	x10, [x9]
	ldr	x11, [x8]
	subs	x3, x3, #1
	str	x10, [x8], #8
	str	x11, [x9], #8
	b.ne	.LBB2_1
	ret
.Lfunc_end2:
	.size	swap, .Lfunc_end2-swap
	.cfi_endproc

	.p2align	2
	.type	xorrows,@function
xorrows:
	.cfi_startproc
	mul	x8, x3, x2
	mul	x9, x3, x1
	add	x8, x0, x8, lsl #3
	add	x9, x0, x9, lsl #3
.LBB3_1:
	ldr	x10, [x9]
	ldr	x11, [x8], #8
	subs	x3, x3, #1
	eor	x10, x10, x11
	str	x10, [x9], #8
	b.ne	.LBB3_1
	ret
.Lfunc_end3:
	.size	xorrows, .Lfunc_end3-xorrows
	.cfi_endproc

	.globl	qax_affine_rref
	.p2align	2
	.type	qax_affine_rref,@function
qax_affine_rref:
	stp	x29, x30, [sp, #-96]!
	stp	x26, x25, [sp, #32]
	mov	x25, #-2
	stp	x28, x27, [sp, #16]
	stp	x24, x23, [sp, #48]
	stp	x22, x21, [sp, #64]
	stp	x20, x19, [sp, #80]
	cbz	x1, .LBB4_11
	mov	x24, x1
	cmp	x1, #2047
	b.hi	.LBB4_11
	mov	x20, x2
	cmp	x2, #128
	b.hi	.LBB4_11
	lsr	x8, x24, #6
	mov	x9, #-1
	mov	w10, #32
	lsl	x27, x9, x24
	mov	x19, x5
	mov	x22, x4
	add	x26, x0, x8, lsl #3
	mov	x23, x3
	mov	x21, x0
	mov	x25, xzr
	sub	x28, x10, x8
	mov	w29, #1
	cmp	xzr, x20
	b.eq	.LBB4_9
.LBB4_4:
	mov	x0, x21
	mov	x1, x25
	bl	rhs
	cmp	x0, #1
	b.hi	.LBB4_10
	mov	x8, xzr
	cmp	x28, xzr
	b.eq	.LBB4_8
.LBB4_6:
	ldr	x9, [x26, x8, lsl #3]
	cmp	x8, #0
	csinv	x10, x27, xzr, eq
	tst	x9, x10
	b.ne	.LBB4_10
	add	x8, x8, #1
	cmp	x28, x8
	b.ne	.LBB4_6
.LBB4_8:
	lsl	x8, x29, x25
	add	x9, x22, x25, lsl #4
	cmp	x25, #64
	add	x25, x25, #1
	add	x26, x26, #264
	csel	x10, x8, xzr, lo
	csel	x8, xzr, x8, lo
	stp	x10, x8, [x9]
	cmp	x25, x20
	b.ne	.LBB4_4
.LBB4_9:
	mov	x25, xzr
	mov	x26, xzr
	b	.LBB4_14
.LBB4_10:
	mov	x25, #-2
.LBB4_11:
	mov	x0, x25
	ldp	x20, x19, [sp, #80]
	ldp	x22, x21, [sp, #64]
	ldp	x24, x23, [sp, #48]
	ldp	x26, x25, [sp, #32]
	ldp	x28, x27, [sp, #16]
	ldp	x29, x30, [sp], #96
	ret
.LBB4_12:
	add	x25, x25, #1
.LBB4_13:
	add	x26, x26, #1
.LBB4_14:
	cmp	x26, x24
	b.eq	.LBB4_25
	cmp	x25, x20
	mov	x27, x25
	b.eq	.LBB4_25
	cmp	x20, x27
	b.eq	.LBB4_13
.LBB4_17:
	mov	x0, x21
	mov	x1, x27
	mov	x2, x26
	bl	getbit
	cbnz	x0, .LBB4_19
	add	x27, x27, #1
	cmp	x20, x27
	b.ne	.LBB4_17
	b	.LBB4_13
.LBB4_19:
	mov	x0, x21
	mov	x1, x25
	mov	x2, x27
	mov	w3, #33
	bl	swap
	mov	x0, x22
	mov	x1, x25
	mov	x2, x27
	mov	w3, #2
	bl	swap
	mov	x27, xzr
	str	x26, [x23, x25, lsl #3]
	b	.LBB4_21
.LBB4_20:
	add	x27, x27, #1
.LBB4_21:
	cmp	x20, x27
	b.eq	.LBB4_12
	cmp	x25, x27
	b.eq	.LBB4_20
	mov	x0, x21
	mov	x1, x27
	mov	x2, x26
	bl	getbit
	cbz	x0, .LBB4_20
	mov	x0, x21
	mov	x1, x27
	mov	x2, x25
	mov	w3, #33
	bl	xorrows
	mov	x0, x22
	mov	x1, x27
	mov	x2, x25
	mov	w3, #2
	bl	xorrows
	b	.LBB4_20
.LBB4_25:
	add	x8, x22, x25, lsl #4
	mov	x22, x25
	add	x23, x8, #8
	cmp	x20, x25
	b.eq	.LBB4_11
.LBB4_26:
	mov	x0, x21
	mov	x1, x22
	bl	rhs
	cbnz	x0, .LBB4_28
	add	x22, x22, #1
	add	x23, x23, #16
	cmp	x20, x22
	b.ne	.LBB4_26
	b	.LBB4_11
.LBB4_28:
	ldp	x8, x9, [x23, #-8]
	mov	x25, #-1
	stp	x8, x9, [x19]
	b	.LBB4_11
.Lfunc_end4:
	.size	qax_affine_rref, .Lfunc_end4-qax_affine_rref

	.p2align	2
	.type	emit,@function
emit:
	.cfi_startproc
	ldr	x8, [x1]
	cmp	x8, #4, lsl #12
	b.hs	.LBB5_2
	add	x9, x0, x8, lsl #5
	add	x8, x8, #1
	mov	w0, #1
	stp	x2, x3, [x9, #64]
	stp	x4, x5, [x9, #80]
	str	x8, [x1]
	ret
.LBB5_2:
	mov	w0, wzr
	ret
.Lfunc_end5:
	.size	emit, .Lfunc_end5-emit
	.cfi_endproc

	.globl	qax_affine_packet
	.p2align	2
	.type	qax_affine_packet,@function
qax_affine_packet:
	sub	sp, sp, #112
	stp	x28, x27, [sp, #32]
	mov	x28, x3
	mov	x27, xzr
	stp	x26, x25, [sp, #48]
	mov	x25, x1
	mov	x26, xzr
	stp	x24, x23, [sp, #64]
	mov	x23, x5
	mov	x24, x4
	stp	x22, x21, [sp, #80]
	mov	x22, x0
	stp	x20, x19, [sp, #96]
	mov	x19, x6
	mov	x20, x2
	stp	x29, x30, [sp, #16]
	str	xzr, [sp, #8]
	b	.LBB6_3
.LBB6_1:
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #1
	mov	x3, x26
	mov	x4, xzr
	mov	x5, xzr
	bl	emit
	tbz	w0, #0, .LBB6_32
.LBB6_2:
	add	x26, x26, #1
.LBB6_3:
	cmp	x20, x26
	b.eq	.LBB6_7
	cmp	x27, x24
	b.hs	.LBB6_1
	ldr	x8, [x23, x27, lsl #3]
	cmp	x26, x8
	b.ne	.LBB6_1
	add	x27, x27, #1
	b	.LBB6_2
.LBB6_7:
	mov	x26, xzr
	str	x22, [sp]
	cmp	xzr, x24
	b.eq	.LBB6_19
.LBB6_8:
	ldr	x27, [x23, x26, lsl #3]
	mov	x0, x25
	mov	x1, x26
	bl	rhs
	cbz	x0, .LBB6_10
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #5
	mov	x3, x27
	mov	x4, xzr
	mov	x5, xzr
	bl	emit
	tbz	w0, #0, .LBB6_32
.LBB6_10:
	mov	x22, x28
	add	x28, x26, x26, lsl #5
	mov	x29, xzr
	b	.LBB6_12
.LBB6_11:
	add	x29, x29, #1
.LBB6_12:
	cmp	x29, #32
	b.eq	.LBB6_18
	add	x8, x28, x29
	ldr	x21, [x25, x8, lsl #3]
	b	.LBB6_15
.LBB6_14:
	sub	x8, x21, #1
	and	x21, x21, x8
.LBB6_15:
	cbz	x21, .LBB6_11
	rbit	x8, x21
	clz	x8, x8
	add	x3, x8, x29, lsl #6
	cmp	x3, x27
	b.eq	.LBB6_14
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #4
	mov	x4, x27
	mov	x5, xzr
	bl	emit
	tbnz	w0, #0, .LBB6_14
	b	.LBB6_32
.LBB6_18:
	mov	x28, x22
	ldr	x22, [sp]
	add	x26, x26, #1
	cmp	x26, x24
	b.ne	.LBB6_8
.LBB6_19:
	mov	x23, xzr
	cmp	xzr, x28
	b.eq	.LBB6_29
.LBB6_20:
	add	x24, x23, x23, lsl #5
	mov	x25, xzr
	cmp	x25, #32
	b.eq	.LBB6_25
.LBB6_21:
	add	x8, x24, x25
	ldr	x21, [x22, x8, lsl #3]
	cbz	x21, .LBB6_24
.LBB6_22:
	rbit	x8, x21
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #4
	mov	x4, x20
	mov	x5, xzr
	clz	x8, x8
	add	x3, x8, x25, lsl #6
	bl	emit
	tbz	w0, #0, .LBB6_32
	sub	x8, x21, #1
	and	x21, x21, x8
	cbnz	x21, .LBB6_22
.LBB6_24:
	add	x25, x25, #1
	cmp	x25, #32
	b.ne	.LBB6_21
.LBB6_25:
	mov	x0, x22
	mov	x1, x23
	bl	rhs
	mov	x24, x0
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #8
	mov	x3, x20
	mov	x4, xzr
	mov	x5, x24
	bl	emit
	tbz	w0, #0, .LBB6_32
	cbz	x24, .LBB6_28
	add	x1, sp, #8
	mov	x0, x19
	mov	w2, #5
	mov	x3, x20
	mov	x4, xzr
	mov	x5, xzr
	bl	emit
	tbz	w0, #0, .LBB6_32
.LBB6_28:
	add	x23, x23, #1
	cmp	x23, x28
	b.ne	.LBB6_20
.LBB6_29:
	mov	x8, #22593
	ldr	x9, [sp, #8]
	mov	w10, #2
	movk	x8, #21329, lsl #16
	add	x11, x20, #1
	str	xzr, [x19, #56]
	movk	x8, #12848, lsl #32
	stp	x11, x9, [x19, #16]
	mov	x11, #435
	stp	x8, x10, [x19]
	lsl	x8, x9, #5
	mov	w10, #1
	add	x9, x19, #64
	movk	x11, #256, lsl #32
	add	x0, x8, #64
	stp	x0, x10, [x19, #32]
	mov	x10, #8997
	movk	x10, #33826, lsl #16
	movk	x10, #40164, lsl #32
	movk	x10, #52210, lsl #48
	cbz	x8, .LBB6_31
.LBB6_30:
	ldrb	w12, [x9], #1
	sub	x8, x8, #1
	eor	x10, x10, x12
	mul	x10, x10, x11
	cbnz	x8, .LBB6_30
.LBB6_31:
	str	x10, [x19, #48]
	b	.LBB6_33
.LBB6_32:
	mov	x0, xzr
.LBB6_33:
	ldp	x20, x19, [sp, #96]
	ldp	x22, x21, [sp, #80]
	ldp	x24, x23, [sp, #64]
	ldp	x26, x25, [sp, #48]
	ldp	x28, x27, [sp, #32]
	ldp	x29, x30, [sp, #16]
	add	sp, sp, #112
	ret
.Lfunc_end6:
	.size	qax_affine_packet, .Lfunc_end6-qax_affine_packet

	.section	".note.GNU-stack","",@progbits
