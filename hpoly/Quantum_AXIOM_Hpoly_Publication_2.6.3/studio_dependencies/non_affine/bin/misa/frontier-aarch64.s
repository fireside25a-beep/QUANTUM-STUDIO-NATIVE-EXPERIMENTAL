	.text
	.file	"frontier.ll"
	.globl	qax_counts
	.p2align	2
	.type	qax_counts,@function
qax_counts:
	.cfi_startproc
	cmp	x0, #2
	mov	w8, #65
	b.lo	.LBB0_13
	cbz	x1, .LBB0_13
	lsl	x8, x1, #1
	mov	x9, x3
.LBB0_3:
	subs	x8, x8, #1
	str	xzr, [x9], #8
	b.ne	.LBB0_3
	lsl	x9, x1, #3
	mov	w8, #1
	add	x10, x3, x1, lsl #4
	mov	w11, #2
	str	x8, [x3, x9]
	mov	w8, #65
	cmp	x11, x0
	b.eq	.LBB0_11
.LBB0_5:
	add	x12, x2, x11, lsl #4
	ldr	x14, [x12]
	cmp	x14, x11
	b.hs	.LBB0_13
	ldr	x13, [x12, #8]
	cmp	x13, x11
	b.hs	.LBB0_13
	madd	x13, x9, x13, x3
	mov	x12, xzr
	mov	x15, x10
	mov	x16, x1
	madd	x14, x9, x14, x3
.LBB0_8:
	ldr	x17, [x14], #8
	ldr	x18, [x13], #8
	adds	x17, x17, x18
	cset	w18, hs
	adds	x17, x17, x12
	csinc	w12, w18, wzr, lo
	subs	x16, x16, #1
	str	x17, [x15], #8
	b.ne	.LBB0_8
	tbnz	w12, #0, .LBB0_12
	add	x11, x11, #1
	add	x10, x10, x9
	cmp	x11, x0
	b.ne	.LBB0_5
.LBB0_11:
	mov	x0, xzr
	ret
.LBB0_12:
	mov	w8, #66
.LBB0_13:
	mov	x0, x8
	ret
.Lfunc_end0:
	.size	qax_counts, .Lfunc_end0-qax_counts
	.cfi_endproc

	.globl	qax_frontier_step
	.p2align	2
	.type	qax_frontier_step,@function
qax_frontier_step:
	.cfi_startproc
	mov	x8, x0
	mov	w0, #1
	cbz	x8, .LBB1_3
.LBB1_1:
	ldr	x9, [x1]
	ldr	x10, [x2]
	ldr	x11, [x3]
	orr	x9, x9, x10
	bics	xzr, x11, x9
	b.ne	.LBB1_4
	ldr	x10, [x4], #8
	add	x3, x3, #8
	add	x2, x2, #8
	add	x1, x1, #8
	sub	x8, x8, #1
	and	x9, x9, x10
	str	x9, [x5], #8
	cbnz	x8, .LBB1_1
.LBB1_3:
	mov	x0, xzr
.LBB1_4:
	ret
.Lfunc_end1:
	.size	qax_frontier_step, .Lfunc_end1-qax_frontier_step
	.cfi_endproc

	.globl	qax_xor_transition
	.p2align	2
	.type	qax_xor_transition,@function
qax_xor_transition:
	.cfi_startproc
	mov	x8, x0
	cmp	x2, #2
	mov	w0, #65
	b.lo	.LBB2_6
	cmp	x2, x8
	b.hs	.LBB2_6
	cmp	x3, #1
	b.hi	.LBB2_6
	add	x8, x3, x2, lsl #1
	ldr	x8, [x1, x8, lsl #3]
	cmp	x8, x2
	b.hs	.LBB2_5
	ldr	x9, [x4]
	mov	x0, xzr
	eor	x8, x9, x8
	str	x8, [x4]
	ret
.LBB2_5:
	mov	w0, #65
.LBB2_6:
	ret
.Lfunc_end2:
	.size	qax_xor_transition, .Lfunc_end2-qax_xor_transition
	.cfi_endproc

	.globl	qax_gates
	.p2align	2
	.type	qax_gates,@function
qax_gates:
	.cfi_startproc
	mov	w8, #65
	cbz	x1, .LBB3_18
	cmp	x4, #1
	b.hi	.LBB3_18
	add	x9, x2, #16
	mov	x10, x3
	b	.LBB3_4
.LBB3_3:
	add	x9, x9, #32
	sub	x10, x10, #1
.LBB3_4:
	cbz	x10, .LBB3_20
	ldr	x12, [x9, #8]
	cmp	x12, x1
	b.hs	.LBB3_19
	ldp	x13, x8, [x9, #-16]
	ldr	x11, [x9]
	cmp	x13, #3
	b.eq	.LBB3_13
	cmp	x13, #2
	b.eq	.LBB3_10
	cmp	x13, #1
	b.ne	.LBB3_19
	orr	x8, x8, x11
	cbz	x8, .LBB3_3
	b	.LBB3_19
.LBB3_10:
	cmp	x8, x1
	b.hs	.LBB3_19
	cmp	x8, x12
	b.eq	.LBB3_19
	mov	w8, #65
	cbz	x11, .LBB3_3
	b	.LBB3_18
.LBB3_13:
	cmp	x8, x1
	b.hs	.LBB3_19
	cmp	x11, x1
	b.hs	.LBB3_19
	cmp	x8, x12
	b.eq	.LBB3_19
	cmp	x11, x12
	b.eq	.LBB3_19
	cmp	x8, x11
	mov	w8, #65
	b.ne	.LBB3_3
.LBB3_18:
	mov	x0, x8
	ret
.LBB3_19:
	mov	w8, #65
	mov	x0, x8
	ret
.LBB3_20:
	mov	x9, xzr
	sub	x10, x3, #1
	mov	w8, #65
	b	.LBB3_23
.LBB3_21:
	ldr	x12, [x12, #16]
	ldr	x13, [x0, x13, lsl #3]
	ldr	x12, [x0, x12, lsl #3]
	and	x12, x13, x12
.LBB3_22:
	ldr	x13, [x0, x11, lsl #3]
	add	x9, x9, #1
	sub	x10, x10, #1
	eor	x12, x13, x12
	str	x12, [x0, x11, lsl #3]
.LBB3_23:
	cmn	x10, #1
	b.eq	.LBB3_29
	cmp	x4, #0
	csel	x11, x10, x9, ne
	add	x12, x2, x11, lsl #5
	ldr	x14, [x12]
	ldr	x11, [x12, #24]
	cmp	x14, #1
	b.eq	.LBB3_28
	ldr	x13, [x12, #8]
	cmp	x14, #3
	b.eq	.LBB3_21
	cmp	x14, #2
	b.ne	.LBB3_18
	ldr	x12, [x0, x13, lsl #3]
	b	.LBB3_22
.LBB3_28:
	mov	x12, #-1
	b	.LBB3_22
.LBB3_29:
	mov	x0, xzr
	ret
.Lfunc_end3:
	.size	qax_gates, .Lfunc_end3-qax_gates
	.cfi_endproc

	.globl	qax_branch
	.p2align	2
	.type	qax_branch,@function
qax_branch:
	.cfi_startproc
	fsqrt	d1, d1
	fmul	d1, d1, d0
	fsqrt	d2, d2
	fmul	d0, d2, d0
	stp	d1, d0, [x0]
	ret
.Lfunc_end4:
	.size	qax_branch, .Lfunc_end4-qax_branch
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
