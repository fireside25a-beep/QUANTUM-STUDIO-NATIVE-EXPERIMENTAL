	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zmmul1p0"
	.file	"contraction.ll"
	.globl	qax_add
	.p2align	1
	.type	qax_add,@function
qax_add:
	.cfi_startproc
	beqz	a3, .LBB0_4
	li	t0, 0
.LBB0_2:
	lwu	a7, 4(a1)
	lwu	a6, 0(a1)
	lwu	a5, 4(a2)
	lwu	t1, 0(a2)
	slli	a7, a7, 32
	or	a4, a7, a6
	slli	a5, a5, 32
	or	a5, a5, t1
	add	a5, a5, a4
	sltu	a6, a5, a4
	add	a4, a5, t0
	sltu	a5, a4, a5
	or	t0, a6, a5
	sw	a4, 0(a0)
	srli	a4, a4, 32
	sw	a4, 4(a0)
	addi	a3, a3, -1
	addi	a0, a0, 8
	addi	a2, a2, 8
	addi	a1, a1, 8
	bnez	a3, .LBB0_2
	negw	a0, t0
	andi	a0, a0, 66
	ret
.LBB0_4:
	li	a0, 65
	ret
.Lfunc_end0:
	.size	qax_add, .Lfunc_end0-qax_add
	.cfi_endproc

	.globl	qax_mul
	.p2align	1
	.type	qax_mul,@function
qax_mul:
	.cfi_startproc
	addi	sp, sp, -32
	.cfi_def_cfa_offset 32
	sd	s0, 24(sp)
	sd	s1, 16(sp)
	sd	s2, 8(sp)
	.cfi_offset s0, -8
	.cfi_offset s1, -16
	.cfi_offset s2, -24
	beqz	a3, .LBB1_14
	mv	a4, a0
	mv	a5, a3
.LBB1_2:
	sw	zero, 4(a4)
	sw	zero, 0(a4)
	addi	a5, a5, -1
	addi	a4, a4, 8
	bnez	a5, .LBB1_2
	li	t1, 0
	slli	a6, a3, 3
	add	a6, a6, a2
	li	a7, 1
	mv	t0, a3
	j	.LBB1_5
.LBB1_4:
	addi	t1, t1, 1
	addi	t0, t0, -1
	addi	a0, a0, 8
	addi	a6, a6, -8
	addi	a7, a7, 1
.LBB1_5:
	beq	t1, a3, .LBB1_16
	slli	a4, t1, 3
	add	a4, a4, a1
	lwu	a5, 4(a4)
	lwu	a4, 0(a4)
	slli	a5, a5, 32
	or	t2, a5, a4
	beqz	t2, .LBB1_4
	li	t3, 0
	mv	a5, a2
	mv	a4, a0
	mv	t4, t0
.LBB1_8:
	lwu	t5, 4(a5)
	lwu	t6, 0(a5)
	lwu	s2, 4(a4)
	lwu	s1, 0(a4)
	slli	t5, t5, 32
	or	s0, t5, t6
	slli	s2, s2, 32
	or	s1, s2, s1
	mulhu	t5, t2, s0
	mul	s0, t2, s0
	add	s1, s1, s0
	sltu	s0, s1, s0
	add	t5, t5, s0
	add	s0, s1, t3
	sltu	t3, s0, s1
	add	t3, t3, t5
	sw	s0, 0(a4)
	srli	s0, s0, 32
	sw	s0, 4(a4)
	addi	t4, t4, -1
	addi	a4, a4, 8
	addi	a5, a5, 8
	bnez	t4, .LBB1_8
	bnez	t3, .LBB1_13
	mv	a4, a7
	mv	a5, a6
.LBB1_11:
	addi	a4, a4, -1
	beqz	a4, .LBB1_4
	lwu	s1, 4(a5)
	lwu	s0, 0(a5)
	addi	a5, a5, 8
	slli	s1, s1, 32
	or	s0, s0, s1
	beqz	s0, .LBB1_11
.LBB1_13:
	li	a0, 66
	j	.LBB1_15
.LBB1_14:
	li	a0, 65
.LBB1_15:
	ld	s0, 24(sp)
	ld	s1, 16(sp)
	ld	s2, 8(sp)
	addi	sp, sp, 32
	ret
.LBB1_16:
	li	a0, 0
	j	.LBB1_15
.Lfunc_end1:
	.size	qax_mul, .Lfunc_end1-qax_mul
	.cfi_endproc

	.globl	qax_project
	.p2align	1
	.type	qax_project,@function
qax_project:
	.cfi_startproc
	li	a3, 0
	li	a2, 0
	beqz	a1, .LBB2_2
.LBB2_1:
	andi	a4, a1, 1
	and	a5, a0, a4
	sll	a5, a5, a3
	or	a2, a2, a5
	add	a3, a3, a4
	srli	a1, a1, 1
	srli	a0, a0, 1
	bnez	a1, .LBB2_1
.LBB2_2:
	mv	a0, a2
	ret
.Lfunc_end2:
	.size	qax_project, .Lfunc_end2-qax_project
	.cfi_endproc

	.globl	qax_contract
	.p2align	1
	.type	qax_contract,@function
qax_contract:
	.cfi_startproc
	addi	sp, sp, -128
	.cfi_def_cfa_offset 128
	sd	ra, 120(sp)
	sd	s0, 112(sp)
	sd	s1, 104(sp)
	sd	s2, 96(sp)
	sd	s3, 88(sp)
	sd	s4, 80(sp)
	sd	s5, 72(sp)
	sd	s6, 64(sp)
	sd	s7, 56(sp)
	sd	s8, 48(sp)
	sd	s9, 40(sp)
	sd	s10, 32(sp)
	sd	s11, 24(sp)
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	.cfi_offset s1, -24
	.cfi_offset s2, -32
	.cfi_offset s3, -40
	.cfi_offset s4, -48
	.cfi_offset s5, -56
	.cfi_offset s6, -64
	.cfi_offset s7, -72
	.cfi_offset s8, -80
	.cfi_offset s9, -88
	.cfi_offset s10, -96
	.cfi_offset s11, -104
	beqz	a0, .LBB3_12
	beqz	a1, .LBB3_12
	mv	s0, a7
	mv	s2, a6
	mv	s3, a5
	mv	s4, a4
	mv	s5, a3
	mv	s7, a2
	mv	s1, a0
	li	s8, 0
	slli	a0, a0, 3
	sd	a0, 8(sp)
	mv	s11, a6
	sd	a1, 16(sp)
.LBB3_3:
	li	a0, 0
	mul	a1, s8, s1
	slli	a1, a1, 3
	add	s9, s2, a1
	mv	a1, s11
.LBB3_4:
	seqz	a2, a0
	sw	zero, 4(a1)
	sw	a2, 0(a1)
	addi	a0, a0, 1
	addi	a1, a1, 8
	bne	s1, a0, .LBB3_4
	li	s10, 0
	beq	zero, s7, .LBB3_10
.LBB3_6:
	slli	a0, s10, 3
	add	a1, s5, a0
	add	a0, a0, s4
	lwu	a2, 4(a1)
	lwu	a1, 0(a1)
	lwu	a3, 4(a0)
	lwu	a0, 0(a0)
	slli	a2, a2, 32
	or	a1, a1, a2
	slli	a3, a3, 32
	or	s6, a3, a0
	mv	a0, s8
	call	qax_project
	add	a0, a0, s6
	mul	a0, a0, s1
	slli	a0, a0, 3
	add	a2, s3, a0
	mv	a0, s0
	mv	a1, s9
	mv	a3, s1
	call	qax_mul
	bnez	a0, .LBB3_13
	mv	a0, s0
	mv	a1, s11
	mv	a2, s1
.LBB3_8:
	lwu	a3, 4(a0)
	lwu	a4, 0(a0)
	sw	a3, 4(a1)
	sw	a4, 0(a1)
	addi	a2, a2, -1
	addi	a1, a1, 8
	addi	a0, a0, 8
	bnez	a2, .LBB3_8
	addi	s10, s10, 1
	bne	s10, s7, .LBB3_6
.LBB3_10:
	addi	s8, s8, 1
	ld	a0, 8(sp)
	add	s11, s11, a0
	ld	a1, 16(sp)
	bne	s8, a1, .LBB3_3
	li	a0, 0
	j	.LBB3_13
.LBB3_12:
	li	a0, 65
.LBB3_13:
	ld	ra, 120(sp)
	ld	s0, 112(sp)
	ld	s1, 104(sp)
	ld	s2, 96(sp)
	ld	s3, 88(sp)
	ld	s4, 80(sp)
	ld	s5, 72(sp)
	ld	s6, 64(sp)
	ld	s7, 56(sp)
	ld	s8, 48(sp)
	ld	s9, 40(sp)
	ld	s10, 32(sp)
	ld	s11, 24(sp)
	addi	sp, sp, 128
	ret
.Lfunc_end3:
	.size	qax_contract, .Lfunc_end3-qax_contract
	.cfi_endproc

	.globl	qax_marginal
	.p2align	1
	.type	qax_marginal,@function
qax_marginal:
	.cfi_startproc
	addi	sp, sp, -64
	.cfi_def_cfa_offset 64
	sd	ra, 56(sp)
	sd	s0, 48(sp)
	sd	s1, 40(sp)
	sd	s2, 32(sp)
	sd	s3, 24(sp)
	sd	s4, 16(sp)
	sd	s5, 8(sp)
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	.cfi_offset s1, -24
	.cfi_offset s2, -32
	.cfi_offset s3, -40
	.cfi_offset s4, -48
	.cfi_offset s5, -56
	beqz	a0, .LBB4_6
	mv	s0, a1
	beqz	a1, .LBB4_6
	mv	s2, a3
	mv	s1, a2
	mv	s3, a0
	mul	s4, s0, a0
	slli	s4, s4, 3
	slli	s5, a0, 3
.LBB4_3:
	add	a2, s1, s4
	mv	a0, s2
	mv	a1, s1
	mv	a3, s3
	call	qax_add
	bnez	a0, .LBB4_7
	addi	s0, s0, -1
	add	s1, s1, s5
	add	s2, s2, s5
	bnez	s0, .LBB4_3
	li	a0, 0
	j	.LBB4_7
.LBB4_6:
	li	a0, 65
.LBB4_7:
	ld	ra, 56(sp)
	ld	s0, 48(sp)
	ld	s1, 40(sp)
	ld	s2, 32(sp)
	ld	s3, 24(sp)
	ld	s4, 16(sp)
	ld	s5, 8(sp)
	addi	sp, sp, 64
	ret
.Lfunc_end4:
	.size	qax_marginal, .Lfunc_end4-qax_marginal
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
