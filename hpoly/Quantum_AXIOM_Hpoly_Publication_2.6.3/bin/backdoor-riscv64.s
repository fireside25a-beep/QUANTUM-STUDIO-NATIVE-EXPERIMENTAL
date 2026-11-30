	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zmmul1p0"
	.file	"backdoor.ll"
	.p2align	1
	.type	bit,@function
bit:
	.cfi_startproc
	mul	a1, a2, a1
	srli	a2, a3, 6
	add	a1, a1, a2
	slli	a1, a1, 3
	add	a0, a0, a1
	ld	a0, 0(a0)
	srl	a0, a0, a3
	ret
.Lfunc_end0:
	.size	bit, .Lfunc_end0-bit
	.cfi_endproc

	.p2align	1
	.type	rowop,@function
rowop:
	.cfi_startproc
	mul	a5, a2, a1
	mul	a2, a3, a1
	slli	a2, a2, 3
	add	a2, a2, a0
	slli	a5, a5, 3
	add	a0, a0, a5
	andi	a4, a4, 1
	j	.LBB1_2
.LBB1_1:
	xor	a3, a3, a5
	sd	a3, 0(a0)
	addi	a1, a1, -1
	addi	a2, a2, 8
	addi	a0, a0, 8
	beqz	a1, .LBB1_4
.LBB1_2:
	ld	a3, 0(a0)
	ld	a5, 0(a2)
	beqz	a4, .LBB1_1
	sd	a5, 0(a0)
	sd	a3, 0(a2)
	addi	a1, a1, -1
	addi	a2, a2, 8
	addi	a0, a0, 8
	bnez	a1, .LBB1_2
.LBB1_4:
	ret
.Lfunc_end1:
	.size	rowop, .Lfunc_end1-rowop
	.cfi_endproc

	.globl	qax_dynamic_rref
	.p2align	1
	.type	qax_dynamic_rref,@function
qax_dynamic_rref:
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
	li	s1, -64
	bltu	s1, a1, .LBB2_8
	mv	s7, a3
	mv	s5, a1
	mv	s3, a0
	addi	a0, a1, 63
	srli	s10, a0, 6
	addi	a0, s10, 1
	bne	a3, a0, .LBB2_8
	mv	s2, a5
	mv	s4, a4
	mv	s8, a2
	slli	a0, s10, 3
	add	a0, a0, s3
	slli	s9, s7, 3
	li	a1, 1
	andi	a2, s5, 63
	mv	a3, s8
	j	.LBB2_4
.LBB2_3:
	add	a0, a0, s9
	addi	a3, a3, -1
.LBB2_4:
	beqz	a3, .LBB2_10
	ld	a4, 0(a0)
	bltu	a1, a4, .LBB2_8
	beqz	a2, .LBB2_3
	ld	a4, -8(a0)
	srl	a4, a4, a2
	beqz	a4, .LBB2_3
.LBB2_8:
	li	a0, 65
.LBB2_9:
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
.LBB2_10:
	li	s6, 0
	li	s0, 0
	j	.LBB2_13
.LBB2_11:
	addi	s6, s6, 1
.LBB2_12:
	addi	s0, s0, 1
.LBB2_13:
	beq	s0, s5, .LBB2_24
	mv	s1, s6
	beq	s8, s6, .LBB2_24
	beq	s8, s1, .LBB2_12
.LBB2_16:
	mv	a0, s3
	mv	a1, s7
	mv	a2, s1
	mv	a3, s0
	call	bit
	andi	a0, a0, 1
	bnez	a0, .LBB2_18
	addi	s1, s1, 1
	bne	s8, s1, .LBB2_16
	j	.LBB2_12
.LBB2_18:
	li	a4, 1
	mv	a0, s3
	mv	a1, s7
	mv	a2, s6
	mv	a3, s1
	call	rowop
	li	s1, 0
	slli	a0, s6, 3
	add	a0, a0, s4
	sd	s0, 0(a0)
	j	.LBB2_20
.LBB2_19:
	addi	s1, s1, 1
.LBB2_20:
	beq	s8, s1, .LBB2_11
	beq	s6, s1, .LBB2_19
	mv	a0, s3
	mv	a1, s7
	mv	a2, s1
	mv	a3, s0
	call	bit
	andi	a0, a0, 1
	beqz	a0, .LBB2_19
	mv	a0, s3
	mv	a1, s7
	mv	a2, s1
	mv	a3, s6
	li	a4, 0
	call	rowop
	j	.LBB2_19
.LBB2_24:
	mul	a0, s7, s6
	add	a0, a0, s10
	slli	a0, a0, 3
	add	s3, s3, a0
	sub	a0, s8, s6
	beqz	a0, .LBB2_27
.LBB2_25:
	ld	a1, 0(s3)
	bnez	a1, .LBB2_28
	add	s3, s3, s9
	addi	a0, a0, -1
	bnez	a0, .LBB2_25
.LBB2_27:
	li	a0, 1
	j	.LBB2_29
.LBB2_28:
	li	a0, 0
.LBB2_29:
	sd	s6, 0(s2)
	sd	a0, 8(s2)
	li	a0, 0
	j	.LBB2_9
.Lfunc_end2:
	.size	qax_dynamic_rref, .Lfunc_end2-qax_dynamic_rref

	.section	".note.GNU-stack","",@progbits
