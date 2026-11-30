	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zmmul1p0"
	.file	"affine.ll"
	.p2align	1
	.type	getbit,@function
getbit:
	.cfi_startproc
	slli	a3, a1, 5
	add	a1, a1, a3
	srli	a3, a2, 6
	add	a1, a1, a3
	slli	a1, a1, 3
	add	a0, a0, a1
	ld	a0, 0(a0)
	srl	a0, a0, a2
	andi	a0, a0, 1
	ret
.Lfunc_end0:
	.size	getbit, .Lfunc_end0-getbit
	.cfi_endproc

	.p2align	1
	.type	rhs,@function
rhs:
	.cfi_startproc
	li	a2, 264
	mul	a1, a1, a2
	add	a0, a0, a1
	ld	a0, 256(a0)
	ret
.Lfunc_end1:
	.size	rhs, .Lfunc_end1-rhs
	.cfi_endproc

	.p2align	1
	.type	swap,@function
swap:
	.cfi_startproc
	mul	a2, a3, a2
	slli	a2, a2, 3
	add	a2, a2, a0
	mul	a1, a3, a1
	slli	a1, a1, 3
	add	a0, a0, a1
.LBB2_1:
	ld	a1, 0(a0)
	ld	a4, 0(a2)
	sd	a1, 0(a2)
	sd	a4, 0(a0)
	addi	a3, a3, -1
	addi	a2, a2, 8
	addi	a0, a0, 8
	bnez	a3, .LBB2_1
	ret
.Lfunc_end2:
	.size	swap, .Lfunc_end2-swap
	.cfi_endproc

	.p2align	1
	.type	xorrows,@function
xorrows:
	.cfi_startproc
	mul	a2, a3, a2
	slli	a2, a2, 3
	add	a2, a2, a0
	mul	a1, a3, a1
	slli	a1, a1, 3
	add	a0, a0, a1
.LBB3_1:
	ld	a1, 0(a0)
	ld	a4, 0(a2)
	xor	a1, a1, a4
	sd	a1, 0(a0)
	addi	a3, a3, -1
	addi	a2, a2, 8
	addi	a0, a0, 8
	bnez	a3, .LBB3_1
	ret
.Lfunc_end3:
	.size	xorrows, .Lfunc_end3-xorrows
	.cfi_endproc

	.globl	qax_affine_rref
	.p2align	1
	.type	qax_affine_rref,@function
qax_affine_rref:
	addi	sp, sp, -96
	sd	ra, 88(sp)
	sd	s0, 80(sp)
	sd	s1, 72(sp)
	sd	s2, 64(sp)
	sd	s3, 56(sp)
	sd	s4, 48(sp)
	sd	s5, 40(sp)
	sd	s6, 32(sp)
	sd	s7, 24(sp)
	sd	s8, 16(sp)
	sd	s9, 8(sp)
	sd	s10, 0(sp)
	beqz	a1, .LBB4_10
	mv	s5, a1
	mv	s6, a0
	li	a0, 2047
	bltu	a0, a1, .LBB4_10
	mv	s7, a2
	li	a0, 128
	bltu	a0, a2, .LBB4_10
	mv	s2, a5
	mv	s3, a4
	mv	s4, a3
	li	s10, 0
	srli	s1, s5, 6
	slli	s8, s1, 3
	add	s8, s8, s6
	addi	s1, s1, -32
	li	s9, 1
	li	a0, -1
	sll	s0, a0, s5
	beq	zero, s7, .LBB4_9
.LBB4_4:
	mv	a0, s6
	mv	a1, s10
	call	rhs
	bltu	s9, a0, .LBB4_10
	li	a0, 0
	mv	a1, s8
	beqz	s1, .LBB4_8
.LBB4_6:
	ld	a2, 0(a1)
	seqz	a3, a0
	addi	a3, a3, -1
	or	a3, a3, s0
	and	a2, a2, a3
	bnez	a2, .LBB4_10
	addi	a0, a0, -1
	addi	a1, a1, 8
	bne	s1, a0, .LBB4_6
.LBB4_8:
	slli	a0, s10, 4
	add	a0, a0, s3
	sll	a1, s9, s10
	sltiu	a2, s10, 64
	neg	a3, a2
	and	a3, a3, a1
	addi	a2, a2, -1
	and	a1, a1, a2
	sd	a3, 0(a0)
	sd	a1, 8(a0)
	addi	s10, s10, 1
	addi	s8, s8, 264
	bne	s10, s7, .LBB4_4
.LBB4_9:
	li	s8, 0
	li	s1, 0
	j	.LBB4_14
.LBB4_10:
	li	a0, -2
.LBB4_11:
	ld	ra, 88(sp)
	ld	s0, 80(sp)
	ld	s1, 72(sp)
	ld	s2, 64(sp)
	ld	s3, 56(sp)
	ld	s4, 48(sp)
	ld	s5, 40(sp)
	ld	s6, 32(sp)
	ld	s7, 24(sp)
	ld	s8, 16(sp)
	ld	s9, 8(sp)
	ld	s10, 0(sp)
	addi	sp, sp, 96
	ret
.LBB4_12:
	addi	s8, s8, 1
.LBB4_13:
	addi	s1, s1, 1
.LBB4_14:
	beq	s1, s5, .LBB4_25
	mv	s0, s8
	beq	s8, s7, .LBB4_25
	beq	s7, s0, .LBB4_13
.LBB4_17:
	mv	a0, s6
	mv	a1, s0
	mv	a2, s1
	call	getbit
	bnez	a0, .LBB4_19
	addi	s0, s0, 1
	bne	s7, s0, .LBB4_17
	j	.LBB4_13
.LBB4_19:
	li	a3, 33
	mv	a0, s6
	mv	a1, s8
	mv	a2, s0
	call	swap
	li	a3, 2
	mv	a0, s3
	mv	a1, s8
	mv	a2, s0
	call	swap
	li	s0, 0
	slli	a0, s8, 3
	add	a0, a0, s4
	sd	s1, 0(a0)
	j	.LBB4_21
.LBB4_20:
	addi	s0, s0, 1
.LBB4_21:
	beq	s7, s0, .LBB4_12
	beq	s8, s0, .LBB4_20
	mv	a0, s6
	mv	a1, s0
	mv	a2, s1
	call	getbit
	beqz	a0, .LBB4_20
	li	a3, 33
	mv	a0, s6
	mv	a1, s0
	mv	a2, s8
	call	xorrows
	li	a3, 2
	mv	a0, s3
	mv	a1, s0
	mv	a2, s8
	call	xorrows
	j	.LBB4_20
.LBB4_25:
	slli	a0, s8, 4
	add	a0, a0, s3
	addi	s1, a0, 8
	mv	s0, s8
	beq	s7, s8, .LBB4_28
.LBB4_26:
	mv	a0, s6
	mv	a1, s0
	call	rhs
	bnez	a0, .LBB4_29
	addi	s0, s0, 1
	addi	s1, s1, 16
	bne	s7, s0, .LBB4_26
.LBB4_28:
	mv	a0, s8
	j	.LBB4_11
.LBB4_29:
	ld	a0, -8(s1)
	ld	a1, 0(s1)
	sd	a0, 0(s2)
	li	a0, -1
	sd	a1, 8(s2)
	j	.LBB4_11
.Lfunc_end4:
	.size	qax_affine_rref, .Lfunc_end4-qax_affine_rref

	.p2align	1
	.type	emit,@function
emit:
	.cfi_startproc
	ld	a6, 0(a1)
	srli	a7, a6, 14
	bnez	a7, .LBB5_2
	slli	a7, a6, 5
	add	a0, a0, a7
	sd	a2, 64(a0)
	sd	a3, 72(a0)
	sd	a4, 80(a0)
	sd	a5, 88(a0)
	addi	a6, a6, 1
	li	a0, 1
	sd	a6, 0(a1)
	ret
.LBB5_2:
	li	a0, 0
	ret
.Lfunc_end5:
	.size	emit, .Lfunc_end5-emit
	.cfi_endproc

	.section	.srodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI6_0:
	.quad	151050438420815295
.LCPI6_2:
	.quad	55183137658945
.LCPI6_3:
	.quad	-3750763034362895579
	.section	.rodata,"a",@progbits
.LCPI6_1:
	.ascii	"\000\001\002\007\003\r\b\023\004\031\016\034\t\"\024(\005\021\032&\017.\0350\n\037#6\0252)9?\006\f\022\030\033!'\020%-/\036518>\013\027 $,47=\026+3<*;:"
	.text
	.globl	qax_affine_packet
	.p2align	1
	.type	qax_affine_packet,@function
qax_affine_packet:
	addi	sp, sp, -144
	sd	ra, 136(sp)
	sd	s0, 128(sp)
	sd	s1, 120(sp)
	sd	s2, 112(sp)
	sd	s3, 104(sp)
	sd	s4, 96(sp)
	sd	s5, 88(sp)
	sd	s6, 80(sp)
	sd	s7, 72(sp)
	sd	s8, 64(sp)
	sd	s9, 56(sp)
	sd	s10, 48(sp)
	sd	s11, 40(sp)
	mv	s8, a6
	mv	s4, a5
	mv	s9, a4
	sd	a3, 8(sp)
	mv	s5, a2
	sd	a1, 24(sp)
	sd	a0, 16(sp)
	li	s0, 0
	li	s1, 0
	sd	zero, 32(sp)
	bnez	a2, .LBB6_2
	j	.LBB6_6
.LBB6_1:
	addi	s1, s1, 1
	addi	s0, s0, 1
	beq	s5, s0, .LBB6_6
.LBB6_2:
	bgeu	s1, s9, .LBB6_4
	slli	a0, s1, 3
	add	a0, a0, s4
	ld	a0, 0(a0)
	beq	s0, a0, .LBB6_1
.LBB6_4:
	addi	a1, sp, 32
	li	a2, 1
	mv	a0, s8
	mv	a3, s0
	li	a4, 0
	li	a5, 0
	call	emit
	andi	a0, a0, 1
	beqz	a0, .LBB6_31
	addi	s0, s0, 1
	bne	s5, s0, .LBB6_2
.LBB6_6:
	li	s7, 0
.Lpcrel_hi0:
	auipc	a0, %pcrel_hi(.LCPI6_0)
	ld	s10, %pcrel_lo(.Lpcrel_hi0)(a0)
.Lpcrel_hi1:
	auipc	a0, %pcrel_hi(.LCPI6_1)
	addi	s1, a0, %pcrel_lo(.Lpcrel_hi1)
	beq	zero, s9, .LBB6_18
.LBB6_7:
	slli	a0, s7, 3
	add	a0, a0, s4
	ld	s0, 0(a0)
	ld	a0, 24(sp)
	mv	a1, s7
	call	rhs
	beqz	a0, .LBB6_9
	addi	a1, sp, 32
	li	a2, 5
	mv	a0, s8
	mv	a3, s0
	li	a4, 0
	li	a5, 0
	call	emit
	andi	a0, a0, 1
	beqz	a0, .LBB6_31
.LBB6_9:
	li	s6, 0
	slli	s3, s7, 5
	add	s3, s3, s7
	j	.LBB6_11
.LBB6_10:
	addi	s6, s6, 1
.LBB6_11:
	li	a0, 32
	beq	s6, a0, .LBB6_17
	add	a0, s3, s6
	slli	a0, a0, 3
	ld	a1, 24(sp)
	add	a0, a0, a1
	ld	s11, 0(a0)
	slli	s2, s6, 6
	j	.LBB6_14
.LBB6_13:
	addi	a0, s11, -1
	and	s11, s11, a0
.LBB6_14:
	beqz	s11, .LBB6_10
	neg	a0, s11
	and	a0, s11, a0
	mul	a0, a0, s10
	srli	a0, a0, 58
	add	a0, a0, s1
	lbu	a3, 0(a0)
	add	a3, a3, s2
	beq	a3, s0, .LBB6_13
	addi	a1, sp, 32
	li	a2, 4
	mv	a0, s8
	mv	a4, s0
	li	a5, 0
	call	emit
	andi	a0, a0, 1
	bnez	a0, .LBB6_13
	j	.LBB6_31
.LBB6_17:
	addi	s7, s7, 1
	bne	s7, s9, .LBB6_7
.LBB6_18:
	li	s2, 0
	li	s6, 32
	ld	a0, 8(sp)
	beqz	a0, .LBB6_28
.LBB6_19:
	li	s4, 0
	slli	s3, s2, 5
	add	s3, s3, s2
	beq	zero, s6, .LBB6_24
.LBB6_20:
	add	a0, s3, s4
	slli	a0, a0, 3
	ld	a1, 16(sp)
	add	a0, a0, a1
	ld	s0, 0(a0)
	slli	s7, s4, 6
	beqz	s0, .LBB6_23
.LBB6_21:
	neg	a0, s0
	and	a0, a0, s0
	mul	a0, a0, s10
	srli	a0, a0, 58
	add	a0, a0, s1
	lbu	a3, 0(a0)
	add	a3, a3, s7
	addi	a1, sp, 32
	li	a2, 4
	mv	a0, s8
	mv	a4, s5
	li	a5, 0
	call	emit
	andi	a0, a0, 1
	beqz	a0, .LBB6_31
	addi	a0, s0, -1
	and	s0, s0, a0
	bnez	s0, .LBB6_21
.LBB6_23:
	addi	s4, s4, 1
	bne	s4, s6, .LBB6_20
.LBB6_24:
	ld	a0, 16(sp)
	mv	a1, s2
	call	rhs
	mv	s4, a0
	addi	a1, sp, 32
	li	a2, 8
	mv	a0, s8
	mv	a3, s5
	li	a4, 0
	mv	a5, s4
	call	emit
	andi	a0, a0, 1
	beqz	a0, .LBB6_31
	beqz	s4, .LBB6_27
	addi	a1, sp, 32
	li	a2, 5
	mv	a0, s8
	mv	a3, s5
	li	a4, 0
	li	a5, 0
	call	emit
	andi	a0, a0, 1
	beqz	a0, .LBB6_31
.LBB6_27:
	addi	s2, s2, 1
	ld	a0, 8(sp)
	bne	s2, a0, .LBB6_19
.LBB6_28:
	ld	a2, 32(sp)
.Lpcrel_hi2:
	auipc	a0, %pcrel_hi(.LCPI6_2)
	ld	a3, %pcrel_lo(.Lpcrel_hi2)(a0)
	slli	a1, a2, 5
	addi	a0, a1, 64
	addi	s5, s5, 1
	sd	a3, 0(s8)
	li	a3, 2
	sd	a3, 8(s8)
	sd	s5, 16(s8)
	sd	a2, 24(s8)
	sd	a0, 32(s8)
	li	a4, 1
	sd	a4, 40(s8)
	sd	zero, 56(s8)
.Lpcrel_hi3:
	auipc	a2, %pcrel_hi(.LCPI6_3)
	ld	a2, %pcrel_lo(.Lpcrel_hi3)(a2)
	addi	a3, s8, 64
	slli	a4, a4, 40
	addi	a4, a4, 435
	beqz	a1, .LBB6_30
.LBB6_29:
	lbu	a5, 0(a3)
	xor	a2, a2, a5
	mul	a2, a2, a4
	addi	a3, a3, 1
	addi	a1, a1, -1
	bnez	a1, .LBB6_29
.LBB6_30:
	sd	a2, 48(s8)
	j	.LBB6_32
.LBB6_31:
	li	a0, 0
.LBB6_32:
	ld	ra, 136(sp)
	ld	s0, 128(sp)
	ld	s1, 120(sp)
	ld	s2, 112(sp)
	ld	s3, 104(sp)
	ld	s4, 96(sp)
	ld	s5, 88(sp)
	ld	s6, 80(sp)
	ld	s7, 72(sp)
	ld	s8, 64(sp)
	ld	s9, 56(sp)
	ld	s10, 48(sp)
	ld	s11, 40(sp)
	addi	sp, sp, 144
	ret
.Lfunc_end6:
	.size	qax_affine_packet, .Lfunc_end6-qax_affine_packet

	.section	".note.GNU-stack","",@progbits
