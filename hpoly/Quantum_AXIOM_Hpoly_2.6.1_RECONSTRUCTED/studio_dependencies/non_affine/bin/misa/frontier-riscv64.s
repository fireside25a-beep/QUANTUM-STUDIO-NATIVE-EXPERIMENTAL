	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zmmul1p0"
	.file	"frontier.ll"
	.globl	qax_counts
	.p2align	1
	.type	qax_counts,@function
qax_counts:
	.cfi_startproc
	addi	sp, sp, -16
	.cfi_def_cfa_offset 16
	sd	s0, 8(sp)
	sd	s1, 0(sp)
	.cfi_offset s0, -8
	.cfi_offset s1, -16
	li	a4, 2
	bltu	a0, a4, .LBB0_12
	beqz	a1, .LBB0_12
	slli	a4, a1, 1
	mv	a5, a3
.LBB0_3:
	sw	zero, 4(a5)
	sw	zero, 0(a5)
	addi	a4, a4, -1
	addi	a5, a5, 8
	bnez	a4, .LBB0_3
	slli	a6, a1, 3
	add	a4, a3, a6
	sw	zero, 4(a4)
	li	a5, 1
	sw	a5, 0(a4)
	slli	a7, a1, 4
	add	a7, a7, a3
	li	t0, 2
	beq	t0, a0, .LBB0_11
.LBB0_5:
	slli	a5, t0, 4
	add	a5, a5, a2
	lwu	a4, 4(a5)
	lwu	t1, 0(a5)
	slli	a4, a4, 32
	or	a4, a4, t1
	bgeu	a4, t0, .LBB0_12
	lwu	t1, 12(a5)
	lwu	a5, 8(a5)
	slli	t1, t1, 32
	or	a5, t1, a5
	bgeu	a5, t0, .LBB0_12
	li	t1, 0
	mul	t2, a6, a5
	add	t2, t2, a3
	mul	a5, a6, a4
	add	a5, a5, a3
	mv	a4, a7
	mv	t3, a1
.LBB0_8:
	lwu	t4, 4(a5)
	lwu	t5, 0(a5)
	lwu	t6, 4(t2)
	lwu	s1, 0(t2)
	slli	t4, t4, 32
	or	s0, t4, t5
	slli	t6, t6, 32
	or	s1, t6, s1
	add	s1, s1, s0
	sltu	t4, s1, s0
	add	s0, s1, t1
	sltu	s1, s0, s1
	or	t1, t4, s1
	sw	s0, 0(a4)
	srli	s0, s0, 32
	sw	s0, 4(a4)
	addi	t3, t3, -1
	addi	a4, a4, 8
	addi	t2, t2, 8
	addi	a5, a5, 8
	bnez	t3, .LBB0_8
	bnez	t1, .LBB0_13
	addi	t0, t0, 1
	add	a7, a7, a6
	bne	t0, a0, .LBB0_5
.LBB0_11:
	li	a0, 0
	ld	s0, 8(sp)
	ld	s1, 0(sp)
	addi	sp, sp, 16
	ret
.LBB0_12:
	li	a0, 65
	ld	s0, 8(sp)
	ld	s1, 0(sp)
	addi	sp, sp, 16
	ret
.LBB0_13:
	li	a0, 66
	ld	s0, 8(sp)
	ld	s1, 0(sp)
	addi	sp, sp, 16
	ret
.Lfunc_end0:
	.size	qax_counts, .Lfunc_end0-qax_counts
	.cfi_endproc

	.globl	qax_frontier_step
	.p2align	1
	.type	qax_frontier_step,@function
qax_frontier_step:
	.cfi_startproc
	beqz	a0, .LBB1_3
.LBB1_1:
	lwu	a6, 0(a1)
	lwu	a7, 4(a1)
	lwu	t0, 4(a3)
	lwu	t1, 0(a3)
	lwu	t2, 4(a2)
	lwu	t3, 0(a2)
	slli	t0, t0, 32
	or	t0, t0, t1
	or	a7, a7, t2
	slli	a7, a7, 32
	or	a6, a6, t3
	or	a6, a7, a6
	not	a7, a6
	and	a7, a7, t0
	bnez	a7, .LBB1_4
	lwu	a7, 4(a4)
	lwu	t0, 0(a4)
	slli	a7, a7, 32
	or	a7, a7, t0
	and	a6, a6, a7
	sw	a6, 0(a5)
	srli	a6, a6, 32
	sw	a6, 4(a5)
	addi	a5, a5, 8
	addi	a4, a4, 8
	addi	a3, a3, 8
	addi	a2, a2, 8
	addi	a1, a1, 8
	addi	a0, a0, -1
	bnez	a0, .LBB1_1
.LBB1_3:
	ret
.LBB1_4:
	li	a0, 1
	ret
.Lfunc_end1:
	.size	qax_frontier_step, .Lfunc_end1-qax_frontier_step
	.cfi_endproc

	.globl	qax_xor_transition
	.p2align	1
	.type	qax_xor_transition,@function
qax_xor_transition:
	.cfi_startproc
	li	a5, 2
	bltu	a2, a5, .LBB2_5
	bgeu	a2, a0, .LBB2_5
	li	a0, 1
	bltu	a0, a3, .LBB2_5
	slli	a0, a2, 1
	add	a0, a0, a3
	slli	a0, a0, 3
	add	a0, a0, a1
	lwu	a1, 4(a0)
	lwu	a0, 0(a0)
	slli	a1, a1, 32
	or	a0, a0, a1
	bgeu	a0, a2, .LBB2_5
	lwu	a1, 4(a4)
	lwu	a2, 0(a4)
	slli	a1, a1, 32
	or	a1, a1, a2
	xor	a0, a0, a1
	sw	a0, 0(a4)
	srli	a0, a0, 32
	sw	a0, 4(a4)
	li	a0, 0
	ret
.LBB2_5:
	li	a0, 65
	ret
.Lfunc_end2:
	.size	qax_xor_transition, .Lfunc_end2-qax_xor_transition
	.cfi_endproc

	.globl	qax_gates
	.p2align	1
	.type	qax_gates,@function
qax_gates:
	.cfi_startproc
	addi	sp, sp, -16
	.cfi_def_cfa_offset 16
	sd	s0, 8(sp)
	.cfi_offset s0, -8
	beqz	a1, .LBB3_18
	li	a6, 1
	bltu	a6, a4, .LBB3_18
	addi	a5, a2, 16
	li	a7, 3
	li	t0, 2
	mv	t1, a3
	j	.LBB3_4
.LBB3_3:
	addi	a5, a5, 32
	addi	t1, t1, -1
.LBB3_4:
	beqz	t1, .LBB3_19
	lwu	t2, 12(a5)
	lwu	t3, 8(a5)
	slli	t2, t2, 32
	or	t2, t2, t3
	bgeu	t2, a1, .LBB3_18
	lwu	t3, -12(a5)
	lwu	t4, -16(a5)
	slli	t3, t3, 32
	or	t5, t3, t4
	lwu	t3, -4(a5)
	lwu	t4, -8(a5)
	lwu	t6, 4(a5)
	lwu	s0, 0(a5)
	slli	t3, t3, 32
	or	t4, t3, t4
	slli	t6, t6, 32
	or	t3, t6, s0
	beq	t5, a7, .LBB3_13
	beq	t5, t0, .LBB3_10
	bne	t5, a6, .LBB3_18
	or	s0, t4, t3
	beqz	s0, .LBB3_3
	j	.LBB3_18
.LBB3_10:
	bgeu	t4, a1, .LBB3_18
	beq	t4, t2, .LBB3_18
	beqz	t3, .LBB3_3
	j	.LBB3_18
.LBB3_13:
	bgeu	t4, a1, .LBB3_18
	bgeu	t3, a1, .LBB3_18
	beq	t4, t2, .LBB3_18
	beq	t3, t2, .LBB3_18
	bne	t4, t3, .LBB3_3
.LBB3_18:
	li	a0, 65
	ld	s0, 8(sp)
	addi	sp, sp, 16
	ret
.LBB3_19:
	li	t2, 0
	addi	t5, a3, -1
	li	t1, -1
	li	a6, 3
	li	a7, 2
	li	t0, 1
	j	.LBB3_22
.LBB3_20:
	slli	a1, a1, 3
	add	a1, a1, a0
	lwu	a3, 4(a1)
	lwu	a1, 0(a1)
	slli	a3, a3, 32
	or	a5, a3, a1
.LBB3_21:
	slli	t4, t4, 3
	slli	t3, t3, 35
	or	a1, t3, t4
	add	a1, a1, a0
	lwu	a3, 4(a1)
	lwu	s0, 0(a1)
	slli	a3, a3, 32
	or	a3, a3, s0
	xor	a3, a3, a5
	sw	a3, 0(a1)
	srli	a3, a3, 32
	sw	a3, 4(a1)
	addi	t2, t2, 1
	addi	t5, t5, -1
.LBB3_22:
	beq	t5, t1, .LBB3_30
	mv	a1, t5
	bnez	a4, .LBB3_25
	mv	a1, t2
.LBB3_25:
	slli	a1, a1, 5
	add	a5, a2, a1
	lwu	a1, 4(a5)
	lwu	t6, 0(a5)
	slli	a3, a1, 32
	lwu	s0, 8(a5)
	lwu	a1, 12(a5)
	lwu	t3, 28(a5)
	lwu	t4, 24(a5)
	or	a3, a3, t6
	slli	a1, a1, 32
	or	a1, a1, s0
	beq	a3, a6, .LBB3_29
	beq	a3, a7, .LBB3_20
	bne	a3, t0, .LBB3_18
	li	a5, -1
	j	.LBB3_21
.LBB3_29:
	lwu	a3, 20(a5)
	lwu	a5, 16(a5)
	slli	a3, a3, 32
	or	a3, a3, a5
	slli	a1, a1, 3
	add	a1, a1, a0
	slli	a3, a3, 3
	add	a3, a3, a0
	lwu	a5, 4(a1)
	lwu	a1, 0(a1)
	lwu	s0, 4(a3)
	lwu	a3, 0(a3)
	slli	a5, a5, 32
	or	a1, a1, a5
	slli	s0, s0, 32
	or	a3, a3, s0
	and	a5, a1, a3
	j	.LBB3_21
.LBB3_30:
	li	a0, 0
	ld	s0, 8(sp)
	addi	sp, sp, 16
	ret
.Lfunc_end3:
	.size	qax_gates, .Lfunc_end3-qax_gates
	.cfi_endproc

	.globl	qax_branch
	.p2align	1
	.type	qax_branch,@function
qax_branch:
	.cfi_startproc
	fsqrt.d	fa5, fa1
	fsqrt.d	fa4, fa2
	fmul.d	fa5, fa5, fa0
	fmul.d	fa4, fa4, fa0
	fsd	fa5, 0(a0)
	fsd	fa4, 8(a0)
	ret
.Lfunc_end4:
	.size	qax_branch, .Lfunc_end4-qax_branch
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
