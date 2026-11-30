	.text
	.file	"backdoor.ll"
	.p2align	4, 0x90
	.type	bit,@function
bit:
	.cfi_startproc
	imulq	%rdx, %rsi
	movq	%rcx, %rax
	shrq	$6, %rax
	addq	%rsi, %rax
	movq	(%rdi,%rax,8), %rax
	shrq	%cl, %rax
	retq
.Lfunc_end0:
	.size	bit, .Lfunc_end0-bit
	.cfi_endproc

	.p2align	4, 0x90
	.type	rowop,@function
rowop:
	.cfi_startproc
	imulq	%rsi, %rdx
	imulq	%rsi, %rcx
	leaq	(%rdi,%rcx,8), %rax
	leaq	(%rdi,%rdx,8), %rcx
	xorl	%edx, %edx
	jmp	.LBB1_1
	.p2align	4, 0x90
.LBB1_3:
	xorq	%r9, %rdi
	movq	%rdi, (%rcx,%rdx,8)
	incq	%rdx
	cmpq	%rdx, %rsi
	je	.LBB1_5
.LBB1_1:
	movq	(%rcx,%rdx,8), %rdi
	movq	(%rax,%rdx,8), %r9
	testb	$1, %r8b
	je	.LBB1_3
	movq	%r9, (%rcx,%rdx,8)
	movq	%rdi, (%rax,%rdx,8)
	incq	%rdx
	cmpq	%rdx, %rsi
	jne	.LBB1_1
.LBB1_5:
	retq
.Lfunc_end1:
	.size	rowop, .Lfunc_end1-rowop
	.cfi_endproc

	.globl	qax_dynamic_rref
	.p2align	4, 0x90
	.type	qax_dynamic_rref,@function
qax_dynamic_rref:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$40, %rsp
	movq	%r8, 24(%rsp)
	cmpq	$-64, %rsi
	ja	.LBB2_28
	movq	%rcx, %r15
	leaq	63(%rsi), %r10
	shrq	$6, %r10
	leaq	1(%r10), %rax
	cmpq	%rax, %rcx
	jne	.LBB2_28
	movq	%rdx, %r14
	movq	%rdi, %r12
	leaq	(%rdi,%r10,8), %rax
	leaq	(,%r15,8), %rdi
	jmp	.LBB2_3
	.p2align	4, 0x90
.LBB2_14:
	addq	%rdi, %rax
.LBB2_3:
	subq	$1, %rdx
	jb	.LBB2_4
	cmpq	$1, (%rax)
	ja	.LBB2_28
	movq	%rsi, %rcx
	andq	$63, %rcx
	je	.LBB2_14
	movq	-8(%rax), %r8
	shrq	%cl, %r8
	testq	%r8, %r8
	je	.LBB2_14
.LBB2_28:
	movl	$65, %eax
.LBB2_29:
	addq	$40, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.LBB2_4:
	movq	%r10, (%rsp)
	movq	%rdi, 8(%rsp)
	movq	%r9, 16(%rsp)
	xorl	%ebx, %ebx
	xorl	%r13d, %r13d
	movq	%rsi, 32(%rsp)
	jmp	.LBB2_5
	.p2align	4, 0x90
.LBB2_24:
	incq	%rbx
.LBB2_25:
	incq	%r13
	movq	32(%rsp), %rsi
.LBB2_5:
	cmpq	%rsi, %r13
	je	.LBB2_7
	movq	%rbx, %rbp
	cmpq	%r14, %rbx
	je	.LBB2_7
	.p2align	4, 0x90
	cmpq	%rbp, %r14
	je	.LBB2_25
.LBB2_16:
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbp, %rdx
	movq	%r13, %rcx
	callq	bit
	testb	$1, %al
	jne	.LBB2_18
	incq	%rbp
	cmpq	%rbp, %r14
	jne	.LBB2_16
	jmp	.LBB2_25
	.p2align	4, 0x90
.LBB2_18:
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbp, %rcx
	movl	$1, %r8d
	callq	rowop
	movq	24(%rsp), %rax
	movq	%r13, (%rax,%rbx,8)
	xorl	%ebp, %ebp
	jmp	.LBB2_19
	.p2align	4, 0x90
.LBB2_23:
	incq	%rbp
.LBB2_19:
	cmpq	%rbp, %r14
	je	.LBB2_24
	cmpq	%rbp, %rbx
	je	.LBB2_23
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbp, %rdx
	movq	%r13, %rcx
	callq	bit
	testb	$1, %al
	je	.LBB2_23
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbp, %rdx
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	callq	rowop
	jmp	.LBB2_23
.LBB2_7:
	imulq	%rbx, %r15
	movq	(%rsp), %rax
	addq	%r15, %rax
	leaq	(%r12,%rax,8), %rcx
	xorl	%eax, %eax
	movq	8(%rsp), %rdx
	cmpq	%r14, %rbx
	je	.LBB2_9
	.p2align	4, 0x90
.LBB2_26:
	cmpq	$0, (%rcx)
	jne	.LBB2_10
	addq	%rdx, %rcx
	decq	%r14
	cmpq	%r14, %rbx
	jne	.LBB2_26
.LBB2_9:
	movl	$1, %eax
.LBB2_10:
	movq	16(%rsp), %rcx
	movq	%rbx, (%rcx)
	movq	%rax, 8(%rcx)
	xorl	%eax, %eax
	jmp	.LBB2_29
.Lfunc_end2:
	.size	qax_dynamic_rref, .Lfunc_end2-qax_dynamic_rref

	.section	".note.GNU-stack","",@progbits
