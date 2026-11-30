	.text
	.file	"misa.ll"
	.globl	qax_misa_route
	.p2align	2
	.type	qax_misa_route,@function
qax_misa_route:
	cbz	x1, .LBB0_16
	mov	x8, x0
	cmp	x0, #2
	mov	x0, xzr
	b.gt	.LBB0_8
	cmp	x8, #1
	b.eq	.LBB0_11
	cmp	x8, #2
	b.ne	.LBB0_17
	cmp	x1, #20
	mov	x0, xzr
	b.hi	.LBB0_17
	cmp	x2, #2
	b.ne	.LBB0_17
	cbnz	x3, .LBB0_17
	cmp	x1, #19
	mov	w8, #7
	mov	w9, #4
	csel	x0, x9, x8, hi
	ret
.LBB0_8:
	cmp	x8, #3
	b.eq	.LBB0_18
	cmp	x8, #4
	b.ne	.LBB0_17
	cmp	x3, #0
	mov	w8, #3072
	ccmp	x2, #1, #0, eq
	ccmp	x1, x8, #0, eq
	mov	w8, #6
	csel	x0, x8, xzr, eq
	ret
.LBB0_11:
	cmp	x3, #1
	b.hi	.LBB0_16
	cbz	x2, .LBB0_20
	cmp	x2, #1
	b.eq	.LBB0_19
	cmp	x2, #2
	b.ne	.LBB0_16
	cmp	x1, #21
	mov	w8, #3
	csel	x0, x8, xzr, lo
	ret
.LBB0_16:
	mov	x0, xzr
.LBB0_17:
	ret
.LBB0_18:
	cmp	x3, #2
	and	x8, x1, #0x1
	ccmp	x2, #3, #0, eq
	ccmp	x8, #0, #0, eq
	mov	w8, #57
	ccmp	x1, x8, #2, eq
	mov	w8, #5
	ccmp	x1, #3, #0, lo
	csel	x0, x8, xzr, hi
	ret
.LBB0_19:
	cmp	x3, #0
	mov	w8, #3073
	ccmp	x1, x8, #2, eq
	mov	w8, #2
	csel	x0, x8, xzr, lo
	ret
.LBB0_20:
	cmp	x1, #9
	cset	w0, lo
	ret
.Lfunc_end0:
	.size	qax_misa_route, .Lfunc_end0-qax_misa_route

	.globl	qax_cell_xor
	.p2align	2
	.type	qax_cell_xor,@function
qax_cell_xor:
	and	x8, x1, x2
	eor	x0, x0, x8
	ret
.Lfunc_end1:
	.size	qax_cell_xor, .Lfunc_end1-qax_cell_xor

	.globl	qax_misa_decode
	.p2align	2
	.type	qax_misa_decode,@function
qax_misa_decode:
	mov	x8, x0
	mov	x0, xzr
.LBB2_1:
	ldr	x9, [x8, x0, lsl #3]
	cmp	x9, x1
	b.eq	.LBB2_4
	add	x0, x0, #1
	cmp	x0, #2048
	b.ne	.LBB2_1
	mov	x0, #-1
.LBB2_4:
	ret
.Lfunc_end2:
	.size	qax_misa_decode, .Lfunc_end2-qax_misa_decode

	.globl	qax_crc16
	.p2align	2
	.type	qax_crc16,@function
qax_crc16:
	cbz	x1, .LBB3_6
	mov	x8, x0
	mov	x9, xzr
	mov	w0, #65535
	mov	w10, #4129
.LBB3_2:
	ldrb	w11, [x8, x9]
	eor	w0, w0, w11, lsl #8
	mov	w11, #8
.LBB3_3:
	tst	w0, #0x8000
	csel	w12, w10, wzr, ne
	subs	w11, w11, #1
	eor	w12, w12, w0, lsl #1
	and	w0, w12, #0xffff
	b.ne	.LBB3_3
	add	x9, x9, #1
	cmp	x9, x1
	b.ne	.LBB3_2
	ret
.LBB3_6:
	mov	w0, #65535
	ret
.Lfunc_end3:
	.size	qax_crc16, .Lfunc_end3-qax_crc16

	.section	".note.GNU-stack","",@progbits
