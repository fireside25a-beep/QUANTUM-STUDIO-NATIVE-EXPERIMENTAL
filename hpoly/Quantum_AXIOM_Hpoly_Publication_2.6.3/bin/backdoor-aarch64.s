	.text
	.file	"backdoor.ll"
	.p2align	2
	.type	bit,@function
bit:
	.cfi_startproc
	mul	x8, x2, x1
	add	x8, x8, x3, lsr #6
	ldr	x8, [x0, x8, lsl #3]
	lsr	x8, x8, x3
	and	w0, w8, #0x1
	ret
.Lfunc_end0:
	.size	bit, .Lfunc_end0-bit
	.cfi_endproc

	.p2align	2
	.type	rowop,@function
rowop:
	.cfi_startproc
	mul	x9, x2, x1
	mul	x8, x3, x1
	add	x9, x0, x9, lsl #3
	add	x8, x0, x8, lsl #3
	b	.LBB1_2
.LBB1_1:
	eor	x10, x10, x11
	str	x10, [x9], #8
	subs	x1, x1, #1
	add	x8, x8, #8
	b.eq	.LBB1_4
.LBB1_2:
	ldr	x10, [x9]
	ldr	x11, [x8]
	tbz	w4, #0, .LBB1_1
	str	x11, [x9], #8
	str	x10, [x8], #8
	subs	x1, x1, #1
	b.ne	.LBB1_2
.LBB1_4:
	ret
.Lfunc_end1:
	.size	rowop, .Lfunc_end1-rowop
	.cfi_endproc

	.globl	qax_dynamic_rref
	.p2align	2
	.type	qax_dynamic_rref,@function
qax_dynamic_rref:
	stp	x29, x30, [sp, #-96]!
	stp	x24, x23, [sp, #48]
	mov	x24, x0
	cmn	x1, #64
	mov	w0, #65
	stp	x28, x27, [sp, #16]
	stp	x26, x25, [sp, #32]
	stp	x22, x21, [sp, #64]
	stp	x20, x19, [sp, #80]
	b.hi	.LBB2_27
	add	x8, x1, #63
	mov	x21, x3
	mov	x23, x1
	lsr	x29, x8, #6
	add	x8, x29, #1
	cmp	x3, x8
	b.ne	.LBB2_27
	add	x8, x24, x29, lsl #3
	lsl	x28, x21, #3
	mov	x19, x5
	mov	x22, x4
	mov	x20, x2
	mov	w0, #65
	mov	x9, x2
	b	.LBB2_4
.LBB2_3:
	add	x8, x8, x28
	sub	x9, x9, #1
.LBB2_4:
	cbz	x9, .LBB2_8
	ldr	x10, [x8]
	cmp	x10, #1
	b.hi	.LBB2_27
	ands	x10, x23, #0x3f
	b.eq	.LBB2_3
	ldur	x11, [x8, #-8]
	lsr	x10, x11, x10
	cbz	x10, .LBB2_3
	b	.LBB2_27
.LBB2_8:
	mov	x25, xzr
	mov	x26, xzr
	b	.LBB2_11
.LBB2_9:
	add	x25, x25, #1
.LBB2_10:
	add	x26, x26, #1
.LBB2_11:
	cmp	x26, x23
	b.eq	.LBB2_22
	cmp	x20, x25
	mov	x27, x25
	b.eq	.LBB2_22
	cmp	x20, x27
	b.eq	.LBB2_10
.LBB2_14:
	mov	x0, x24
	mov	x1, x21
	mov	x2, x27
	mov	x3, x26
	bl	bit
	tbnz	w0, #0, .LBB2_16
	add	x27, x27, #1
	cmp	x20, x27
	b.ne	.LBB2_14
	b	.LBB2_10
.LBB2_16:
	mov	x0, x24
	mov	x1, x21
	mov	x2, x25
	mov	x3, x27
	mov	w4, #1
	bl	rowop
	mov	x27, xzr
	str	x26, [x22, x25, lsl #3]
	b	.LBB2_18
.LBB2_17:
	add	x27, x27, #1
.LBB2_18:
	cmp	x20, x27
	b.eq	.LBB2_9
	cmp	x25, x27
	b.eq	.LBB2_17
	mov	x0, x24
	mov	x1, x21
	mov	x2, x27
	mov	x3, x26
	bl	bit
	tbz	w0, #0, .LBB2_17
	mov	x0, x24
	mov	x1, x21
	mov	x2, x27
	mov	x3, x25
	mov	w4, wzr
	bl	rowop
	b	.LBB2_17
.LBB2_22:
	madd	x8, x21, x25, x29
	sub	x10, x20, x25
	add	x9, x24, x8, lsl #3
	mov	w8, #1
	cbz	x10, .LBB2_26
.LBB2_23:
	ldr	x11, [x9]
	cbnz	x11, .LBB2_25
	add	x9, x9, x28
	sub	x10, x10, #1
	cbnz	x10, .LBB2_23
	b	.LBB2_26
.LBB2_25:
	mov	x8, xzr
.LBB2_26:
	mov	x0, xzr
	stp	x25, x8, [x19]
.LBB2_27:
	ldp	x20, x19, [sp, #80]
	ldp	x22, x21, [sp, #64]
	ldp	x24, x23, [sp, #48]
	ldp	x26, x25, [sp, #32]
	ldp	x28, x27, [sp, #16]
	ldp	x29, x30, [sp], #96
	ret
.Lfunc_end2:
	.size	qax_dynamic_rref, .Lfunc_end2-qax_dynamic_rref

	.section	".note.GNU-stack","",@progbits
