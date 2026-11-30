	.text
	.file	"misa.ll"
	.globl	qax_misa_route
	.p2align	4, 0x90
	.type	qax_misa_route,@function
qax_misa_route:
	testq	%rsi, %rsi
	je	.LBB0_14
	decq	%rdi
	cmpq	$3, %rdi
	ja	.LBB0_14
	leaq	.LJTI0_0(%rip), %rax
	movslq	(%rax,%rdi,4), %rdi
	addq	%rax, %rdi
	jmpq	*%rdi
.LBB0_3:
	cmpq	$1, %rcx
	ja	.LBB0_14
	cmpq	$2, %rdx
	je	.LBB0_9
	cmpq	$1, %rdx
	je	.LBB0_8
	testq	%rdx, %rdx
	jne	.LBB0_14
	xorl	%eax, %eax
	cmpq	$9, %rsi
	setb	%al
	retq
.LBB0_12:
	movl	%esi, %eax
	andl	$1, %eax
	xorq	$3, %rdx
	orq	%rax, %rdx
	xorq	$2, %rcx
	xorl	%eax, %eax
	orq	%rdx, %rcx
	sete	%al
	xorl	%ecx, %ecx
	cmpq	$57, %rsi
	leaq	(%rax,%rax,4), %rax
	cmovaeq	%rcx, %rax
	cmpq	$4, %rsi
	cmovbq	%rcx, %rax
	retq
.LBB0_13:
	xorq	$3072, %rsi
	xorq	$1, %rdx
	orq	%rsi, %rdx
	xorl	%esi, %esi
	orq	%rcx, %rdx
	movl	$6, %eax
	cmovneq	%rsi, %rax
	retq
.LBB0_10:
	cmpq	$21, %rsi
	setae	%al
	xorq	$2, %rdx
	orq	%rcx, %rdx
	setne	%cl
	orb	%al, %cl
	jne	.LBB0_14
	xorl	%eax, %eax
	cmpq	$20, %rsi
	setb	%al
	leaq	(%rax,%rax,2), %rax
	addq	$4, %rax
	retq
.LBB0_14:
	xorl	%eax, %eax
	retq
.LBB0_8:
	cmpq	$3073, %rsi
	setb	%al
	testq	%rcx, %rcx
	sete	%cl
	andb	%al, %cl
	movzbl	%cl, %eax
	addl	%eax, %eax
	retq
.LBB0_9:
	xorl	%eax, %eax
	cmpq	$21, %rsi
	setb	%al
	leaq	(%rax,%rax,2), %rax
	retq
.Lfunc_end0:
	.size	qax_misa_route, .Lfunc_end0-qax_misa_route
	.section	.rodata,"a",@progbits
	.p2align	2, 0x0
.LJTI0_0:
	.long	.LBB0_3-.LJTI0_0
	.long	.LBB0_10-.LJTI0_0
	.long	.LBB0_12-.LJTI0_0
	.long	.LBB0_13-.LJTI0_0

	.text
	.globl	qax_cell_xor
	.p2align	4, 0x90
	.type	qax_cell_xor,@function
qax_cell_xor:
	movq	%rsi, %rax
	andq	%rdx, %rax
	xorq	%rdi, %rax
	retq
.Lfunc_end1:
	.size	qax_cell_xor, .Lfunc_end1-qax_cell_xor

	.globl	qax_misa_decode
	.p2align	4, 0x90
	.type	qax_misa_decode,@function
qax_misa_decode:
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB2_1:
	cmpq	%rsi, (%rdi,%rax,8)
	je	.LBB2_4
	incq	%rax
	cmpq	$2048, %rax
	jne	.LBB2_1
	movq	$-1, %rax
.LBB2_4:
	retq
.Lfunc_end2:
	.size	qax_misa_decode, .Lfunc_end2-qax_misa_decode

	.globl	qax_crc16
	.p2align	4, 0x90
	.type	qax_crc16,@function
qax_crc16:
	testq	%rsi, %rsi
	je	.LBB3_6
	movl	$65535, %eax
	xorl	%ecx, %ecx
	movl	$4129, %edx
	.p2align	4, 0x90
.LBB3_2:
	movzbl	(%rdi,%rcx), %r8d
	shll	$8, %r8d
	xorl	%r8d, %eax
	movl	$8, %r8d
	.p2align	4, 0x90
.LBB3_3:
	testw	%ax, %ax
	movl	$0, %r9d
	cmovsl	%edx, %r9d
	addl	%eax, %eax
	xorl	%r9d, %eax
	movzwl	%ax, %eax
	decl	%r8d
	jne	.LBB3_3
	incq	%rcx
	cmpq	%rsi, %rcx
	jne	.LBB3_2
	movl	%eax, %eax
	retq
.LBB3_6:
	movl	$65535, %eax
	retq
.Lfunc_end3:
	.size	qax_crc16, .Lfunc_end3-qax_crc16

	.section	".note.GNU-stack","",@progbits
