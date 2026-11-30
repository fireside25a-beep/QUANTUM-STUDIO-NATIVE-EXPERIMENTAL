	.text
	.file	"contraction.ll"
	.globl	qax_add
	.p2align	4, 0x90
	.type	qax_add,@function
qax_add:
	.cfi_startproc
	testq	%rcx, %rcx
	je	.LBB0_4
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	.p2align	4, 0x90
.LBB0_2:
	movq	(%rsi,%rax,8), %r10
	addq	(%rdx,%rax,8), %r10
	setb	%r11b
	addq	%r8, %r10
	setb	%r9b
	orb	%r11b, %r9b
	movzbl	%r9b, %r8d
	movq	%r10, (%rdi,%rax,8)
	incq	%rax
	cmpq	%rax, %rcx
	jne	.LBB0_2
	xorl	%ecx, %ecx
	testb	%r9b, %r9b
	movl	$66, %eax
	cmoveq	%rcx, %rax
	retq
.LBB0_4:
	movl	$65, %eax
	retq
.Lfunc_end0:
	.size	qax_add, .Lfunc_end0-qax_add
	.cfi_endproc

	.globl	qax_mul
	.p2align	4, 0x90
	.type	qax_mul,@function
qax_mul:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	testq	%rcx, %rcx
	je	.LBB1_16
	movq	%rdx, %r8
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB1_2:
	movq	$0, (%rdi,%rax,8)
	incq	%rax
	cmpq	%rax, %rcx
	jne	.LBB1_2
	leaq	(%r8,%rcx,8), %r10
	xorl	%r11d, %r11d
	movq	%rcx, %rbx
	jmp	.LBB1_4
	.p2align	4, 0x90
.LBB1_13:
	incq	%r11
	decq	%rbx
	addq	$8, %rdi
	addq	$-8, %r10
.LBB1_4:
	cmpq	%rcx, %r11
	je	.LBB1_14
	movq	(%rsi,%r11,8), %r9
	testq	%r9, %r9
	je	.LBB1_13
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	.p2align	4, 0x90
.LBB1_7:
	movq	%r9, %rax
	mulq	(%r8,%r14,8)
	addq	(%rdi,%r14,8), %rax
	adcq	$0, %rdx
	addq	%r15, %rax
	movq	%rdx, %r15
	adcq	$0, %r15
	movq	%rax, (%rdi,%r14,8)
	incq	%r14
	cmpq	%r14, %rbx
	jne	.LBB1_7
	testq	%r15, %r15
	jne	.LBB1_12
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB1_10:
	cmpq	%rax, %r11
	je	.LBB1_13
	cmpq	$0, (%r10,%rax,8)
	leaq	1(%rax), %rax
	je	.LBB1_10
.LBB1_12:
	movl	$66, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.LBB1_16:
	.cfi_def_cfa_offset 32
	movl	$65, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.LBB1_14:
	.cfi_def_cfa_offset 32
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end1:
	.size	qax_mul, .Lfunc_end1-qax_mul
	.cfi_endproc

	.globl	qax_project
	.p2align	4, 0x90
	.type	qax_project,@function
qax_project:
	.cfi_startproc
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.LBB2_3
	.p2align	4, 0x90
.LBB2_2:
	movl	%esi, %edx
	andl	$1, %edx
	movl	%edx, %r8d
	andl	%edi, %r8d
	shlq	%cl, %r8
	addq	%rdx, %rcx
	orq	%r8, %rax
	shrq	%rsi
	shrq	%rdi
	testq	%rsi, %rsi
	jne	.LBB2_2
.LBB2_3:
	retq
.Lfunc_end2:
	.size	qax_project, .Lfunc_end2-qax_project
	.cfi_endproc

	.globl	qax_contract
	.p2align	4, 0x90
	.type	qax_contract,@function
qax_contract:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%r9, 40(%rsp)
	movq	%r8, 32(%rsp)
	movq	%rcx, 24(%rsp)
	movq	%rdx, 48(%rsp)
	testq	%rdi, %rdi
	sete	%al
	testq	%rsi, %rsi
	sete	%cl
	orb	%al, %cl
	je	.LBB3_1
	movl	$65, %eax
.LBB3_12:
	addq	$56, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.LBB3_1:
	.cfi_def_cfa_offset 112
	movq	%rdi, %rbp
	movq	120(%rsp), %r13
	movq	112(%rsp), %rcx
	leaq	(,%rdi,8), %rax
	movq	%rax, (%rsp)
	xorl	%ebx, %ebx
	movq	%rcx, %r15
	movq	%rsi, 8(%rsp)
.LBB3_2:
	movq	%rbx, %rax
	imulq	%rbp, %rax
	leaq	(%rcx,%rax,8), %rax
	movq	%rax, 16(%rsp)
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB3_3:
	xorl	%ecx, %ecx
	testq	%rax, %rax
	sete	%cl
	movq	%rcx, (%r15,%rax,8)
	incq	%rax
	cmpq	%rax, %rbp
	jne	.LBB3_3
	xorl	%r12d, %r12d
	cmpq	48(%rsp), %r12
	je	.LBB3_10
	.p2align	4, 0x90
.LBB3_6:
	movq	24(%rsp), %rax
	movq	(%rax,%r12,8), %rsi
	movq	32(%rsp), %rax
	movq	(%rax,%r12,8), %r14
	movq	%rbx, %rdi
	callq	qax_project@PLT
	addq	%r14, %rax
	imulq	%rbp, %rax
	movq	40(%rsp), %rcx
	leaq	(%rcx,%rax,8), %rdx
	movq	%r13, %rdi
	movq	16(%rsp), %rsi
	movq	%rbp, %rcx
	callq	qax_mul@PLT
	testq	%rax, %rax
	jne	.LBB3_12
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB3_8:
	movq	(%r13,%rax,8), %rcx
	movq	%rcx, (%r15,%rax,8)
	incq	%rax
	cmpq	%rax, %rbp
	jne	.LBB3_8
	incq	%r12
	cmpq	48(%rsp), %r12
	jne	.LBB3_6
.LBB3_10:
	incq	%rbx
	addq	(%rsp), %r15
	movq	8(%rsp), %rsi
	cmpq	%rsi, %rbx
	movq	112(%rsp), %rcx
	jne	.LBB3_2
	xorl	%eax, %eax
	jmp	.LBB3_12
.Lfunc_end3:
	.size	qax_contract, .Lfunc_end3-qax_contract
	.cfi_endproc

	.globl	qax_marginal
	.p2align	4, 0x90
	.type	qax_marginal,@function
qax_marginal:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	pushq	%rax
	.cfi_def_cfa_offset 64
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rcx, %rbx
	testq	%rdi, %rdi
	sete	%al
	testq	%rsi, %rsi
	sete	%cl
	orb	%al, %cl
	je	.LBB4_1
	movl	$65, %eax
	jmp	.LBB4_5
.LBB4_1:
	movq	%rdx, %r14
	movq	%rsi, %r15
	movq	%rdi, %r12
	movq	%rsi, %r13
	imulq	%rdi, %r13
	shlq	$3, %r13
	leaq	(,%rdi,8), %rbp
	.p2align	4, 0x90
.LBB4_2:
	leaq	(%r14,%r13), %rdx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r12, %rcx
	callq	qax_add@PLT
	testq	%rax, %rax
	jne	.LBB4_5
	addq	%rbp, %r14
	addq	%rbp, %rbx
	decq	%r15
	jne	.LBB4_2
	xorl	%eax, %eax
.LBB4_5:
	addq	$8, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end4:
	.size	qax_marginal, .Lfunc_end4-qax_marginal
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
