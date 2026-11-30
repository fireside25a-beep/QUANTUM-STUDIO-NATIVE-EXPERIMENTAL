	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zmmul1p0"
	.file	"misa.ll"
	.globl	qax_misa_route
	.p2align	1
	.type	qax_misa_route,@function
qax_misa_route:
	beqz	a1, .LBB0_18
	li	a4, 2
	blt	a4, a0, .LBB0_10
	li	a4, 1
	beq	a0, a4, .LBB0_13
	li	a4, 2
	bne	a0, a4, .LBB0_18
	li	a0, 20
	bltu	a0, a1, .LBB0_18
	li	a0, 2
	bne	a2, a0, .LBB0_18
	bnez	a3, .LBB0_18
	li	a2, 19
	li	a0, 4
	bltu	a2, a1, .LBB0_9
	li	a0, 7
.LBB0_9:
	ret
.LBB0_10:
	li	a4, 3
	beq	a0, a4, .LBB0_19
	li	a4, 4
	bne	a0, a4, .LBB0_18
	li	a0, 3
	slli	a0, a0, 10
	xor	a0, a0, a1
	xori	a1, a2, 1
	or	a1, a1, a3
	or	a0, a0, a1
	snez	a0, a0
	addi	a0, a0, -1
	andi	a0, a0, 6
	ret
.LBB0_13:
	bltu	a4, a3, .LBB0_18
	li	a0, 2
	beq	a2, a0, .LBB0_21
	li	a0, 1
	beq	a2, a0, .LBB0_20
	bnez	a2, .LBB0_18
	sltiu	a0, a1, 9
	ret
.LBB0_18:
	li	a0, 0
	ret
.LBB0_19:
	sltiu	a0, a1, 4
	not	a0, a0
	sltiu	a4, a1, 57
	andi	a1, a1, 1
	xori	a2, a2, 3
	addi	a3, a3, -2
	seqz	a3, a3
	and	a0, a0, a4
	or	a1, a1, a2
	seqz	a1, a1
	and	a0, a0, a1
	and	a0, a0, a3
	negw	a0, a0
	andi	a0, a0, 5
	ret
.LBB0_20:
	lui	a0, 1
	addiw	a0, a0, -1023
	sltu	a0, a1, a0
	seqz	a1, a3
	and	a0, a0, a1
	slli	a0, a0, 1
	ret
.LBB0_21:
	sltiu	a0, a1, 21
	negw	a0, a0
	andi	a0, a0, 3
	ret
.Lfunc_end0:
	.size	qax_misa_route, .Lfunc_end0-qax_misa_route

	.globl	qax_cell_xor
	.p2align	1
	.type	qax_cell_xor,@function
qax_cell_xor:
	and	a1, a1, a2
	xor	a0, a0, a1
	ret
.Lfunc_end1:
	.size	qax_cell_xor, .Lfunc_end1-qax_cell_xor

	.globl	qax_misa_decode
	.p2align	1
	.type	qax_misa_decode,@function
qax_misa_decode:
	li	a2, 0
	li	a3, -2048
.LBB2_1:
	ld	a4, 0(a0)
	beq	a4, a1, .LBB2_4
	addi	a2, a2, -1
	addi	a0, a0, 8
	bne	a2, a3, .LBB2_1
	li	a0, -1
	ret
.LBB2_4:
	neg	a0, a2
	ret
.Lfunc_end2:
	.size	qax_misa_decode, .Lfunc_end2-qax_misa_decode

	.globl	qax_crc16
	.p2align	1
	.type	qax_crc16,@function
qax_crc16:
	beqz	a1, .LBB3_6
	li	a6, 0
	lui	a4, 16
	addiw	a7, a4, -1
	lui	a2, 1
	addiw	a5, a2, 33
	mv	a4, a7
.LBB3_2:
	add	a3, a0, a6
	lbu	a3, 0(a3)
	slli	a3, a3, 8
	xor	a4, a4, a3
	li	a3, 8
.LBB3_3:
	slli	a2, a4, 48
	srli	a2, a2, 63
	neg	a2, a2
	and	a2, a2, a5
	slli	a4, a4, 1
	xor	a2, a2, a4
	addiw	a3, a3, -1
	and	a4, a2, a7
	bnez	a3, .LBB3_3
	addi	a6, a6, 1
	bne	a6, a1, .LBB3_2
	mv	a0, a4
	ret
.LBB3_6:
	lui	a0, 16
	addiw	a0, a0, -1
	ret
.Lfunc_end3:
	.size	qax_crc16, .Lfunc_end3-qax_crc16

	.section	".note.GNU-stack","",@progbits
