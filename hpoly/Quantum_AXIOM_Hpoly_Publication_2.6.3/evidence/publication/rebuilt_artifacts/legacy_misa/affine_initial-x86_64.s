	.text
	.file	"affine_initial.ll"
	.p2align	4, 0x90
	.type	getbit,@function
getbit:
	.cfi_startproc
	movq	%rsi, %rax
	shlq	$5, %rax
	addq	%rsi, %rax
	movq	%rdx, %rcx
	shrq	$6, %rcx
	addq	%rax, %rcx
	movq	(%rdi,%rcx,8), %rcx
	xorl	%eax, %eax
	btq	%rdx, %rcx
	setb	%al
	retq
.Lfunc_end0:
	.size	getbit, .Lfunc_end0-getbit
	.cfi_endproc

	.p2align	4, 0x90
	.type	rhs,@function
rhs:
	.cfi_startproc
	movq	%rsi, %rax
	shlq	$8, %rax
	leaq	(%rax,%rsi,8), %rax
	movq	256(%rdi,%rax), %rax
	retq
.Lfunc_end1:
	.size	rhs, .Lfunc_end1-rhs
	.cfi_endproc

	.p2align	4, 0x90
	.type	swap,@function
swap:
	.cfi_startproc
	imulq	%rcx, %rdx
	leaq	(%rdi,%rdx,8), %rax
	imulq	%rcx, %rsi
	leaq	(%rdi,%rsi,8), %rdx
	xorl	%esi, %esi
	.p2align	4, 0x90
.LBB2_1:
	movq	(%rdx,%rsi,8), %rdi
	movq	(%rax,%rsi,8), %r8
	movq	%rdi, (%rax,%rsi,8)
	movq	%r8, (%rdx,%rsi,8)
	incq	%rsi
	cmpq	%rsi, %rcx
	jne	.LBB2_1
	retq
.Lfunc_end2:
	.size	swap, .Lfunc_end2-swap
	.cfi_endproc

	.p2align	4, 0x90
	.type	xorrows,@function
xorrows:
	.cfi_startproc
	imulq	%rcx, %rdx
	leaq	(%rdi,%rdx,8), %rax
	imulq	%rcx, %rsi
	leaq	(%rdi,%rsi,8), %rdx
	xorl	%esi, %esi
	.p2align	4, 0x90
.LBB3_1:
	movq	(%rax,%rsi,8), %rdi
	xorq	%rdi, (%rdx,%rsi,8)
	incq	%rsi
	cmpq	%rsi, %rcx
	jne	.LBB3_1
	retq
.Lfunc_end3:
	.size	xorrows, .Lfunc_end3-xorrows
	.cfi_endproc

	.globl	qax_affine_rref
	.p2align	4, 0x90
	.type	qax_affine_rref,@function
qax_affine_rref:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$24, %rsp
	movq	%r9, 8(%rsp)
	movq	%rcx, 16(%rsp)
	movq	%rdx, %r14
	testq	%rsi, %rsi
	sete	%al
	movq	%rsi, (%rsp)
	cmpq	$2048, %rsi
	setae	%cl
	cmpq	$129, %rdx
	setae	%dl
	orb	%cl, %dl
	orb	%al, %dl
	jne	.LBB4_30
	movq	%r8, %r12
	movq	%rdi, %r15
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	cmpq	%r14, %rbx
	je	.LBB4_3
.LBB4_10:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	callq	rhs
	cmpq	$1, %rax
	ja	.LBB4_30
	movq	(%rsp), %r13
	cmpq	$2048, %r13
	je	.LBB4_15
	.p2align	4, 0x90
.LBB4_13:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r13, %rdx
	callq	getbit
	testq	%rax, %rax
	jne	.LBB4_30
	incq	%r13
	cmpq	$2048, %r13
	jne	.LBB4_13
.LBB4_15:
	movl	$1, %eax
	movl	%ebx, %ecx
	shlq	%cl, %rax
	movq	%rbx, %rcx
	shlq	$4, %rcx
	cmpq	$64, %rbx
	movl	$0, %edx
	cmovbq	%rax, %rdx
	cmovbq	%rbp, %rax
	movq	%rdx, (%r12,%rcx)
	movq	%rax, 8(%r12,%rcx)
	incq	%rbx
	cmpq	%r14, %rbx
	jne	.LBB4_10
.LBB4_3:
	xorl	%ebx, %ebx
	xorl	%r13d, %r13d
	jmp	.LBB4_4
.LBB4_30:
	movq	$-2, %rax
.LBB4_29:
	addq	$24, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
	.p2align	4, 0x90
.LBB4_25:
	incq	%rbx
.LBB4_26:
	incq	%r13
.LBB4_4:
	cmpq	(%rsp), %r13
	je	.LBB4_6
	movq	%rbx, %rbp
	cmpq	%r14, %rbx
	je	.LBB4_6
	.p2align	4, 0x90
	cmpq	%rbp, %r14
	je	.LBB4_26
.LBB4_17:
	movq	%r15, %rdi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	callq	getbit
	testq	%rax, %rax
	jne	.LBB4_19
	incq	%rbp
	cmpq	%rbp, %r14
	jne	.LBB4_17
	jmp	.LBB4_26
	.p2align	4, 0x90
.LBB4_19:
	movl	$33, %ecx
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rdx
	callq	swap
	movl	$2, %ecx
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rdx
	callq	swap
	movq	16(%rsp), %rax
	movq	%r13, (%rax,%rbx,8)
	xorl	%ebp, %ebp
	jmp	.LBB4_20
	.p2align	4, 0x90
.LBB4_24:
	incq	%rbp
.LBB4_20:
	cmpq	%rbp, %r14
	je	.LBB4_25
	cmpq	%rbp, %rbx
	je	.LBB4_24
	movq	%r15, %rdi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	callq	getbit
	testq	%rax, %rax
	je	.LBB4_24
	movl	$33, %ecx
	movq	%r15, %rdi
	movq	%rbp, %rsi
	movq	%rbx, %rdx
	callq	xorrows
	movl	$2, %ecx
	movq	%r12, %rdi
	movq	%rbp, %rsi
	movq	%rbx, %rdx
	callq	xorrows
	jmp	.LBB4_24
.LBB4_6:
	movq	%rbx, %rax
	shlq	$4, %rax
	leaq	(%r12,%rax), %r13
	addq	$8, %r13
	movq	%rbx, %r12
	cmpq	%r12, %r14
	je	.LBB4_28
	.p2align	4, 0x90
.LBB4_8:
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	rhs
	testq	%rax, %rax
	jne	.LBB4_27
	incq	%r12
	addq	$16, %r13
	cmpq	%r12, %r14
	jne	.LBB4_8
.LBB4_28:
	movq	%rbx, %rax
	jmp	.LBB4_29
.LBB4_27:
	movups	-8(%r13), %xmm0
	movq	8(%rsp), %rax
	movups	%xmm0, (%rax)
	movq	$-1, %rax
	jmp	.LBB4_29
.Lfunc_end4:
	.size	qax_affine_rref, .Lfunc_end4-qax_affine_rref

	.p2align	4, 0x90
	.type	emit,@function
emit:
	.cfi_startproc
	movq	(%rsi), %rax
	cmpq	$16383, %rax
	ja	.LBB5_2
	movq	%rax, %r10
	shlq	$5, %r10
	movq	%rdx, 64(%r10,%rdi)
	movq	%rcx, 72(%r10,%rdi)
	movq	%r8, 80(%r10,%rdi)
	movq	%r9, 88(%r10,%rdi)
	incq	%rax
	movq	%rax, (%rsi)
	movb	$1, %al
	retq
.LBB5_2:
	xorl	%eax, %eax
	retq
.Lfunc_end5:
	.size	emit, .Lfunc_end5-emit
	.cfi_endproc

	.globl	qax_affine_packet
	.p2align	4, 0x90
	.type	qax_affine_packet,@function
qax_affine_packet:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$40, %rsp
	movq	%r9, 24(%rsp)
	movq	%r8, %rbp
	movq	%rcx, 32(%rsp)
	movq	%rdx, %r14
	movq	%rsi, %r15
	movq	%rdi, 16(%rsp)
	movq	$0, 8(%rsp)
	xorl	%ebx, %ebx
	leaq	8(%rsp), %r12
	xorl	%r13d, %r13d
	cmpq	%rbx, %r14
	jne	.LBB6_11
	jmp	.LBB6_2
	.p2align	4, 0x90
.LBB6_13:
	incq	%r13
	incq	%rbx
	cmpq	%rbx, %r14
	je	.LBB6_2
.LBB6_11:
	cmpq	%rbp, %r13
	jae	.LBB6_14
	movq	24(%rsp), %rax
	cmpq	(%rax,%r13,8), %rbx
	je	.LBB6_13
.LBB6_14:
	movl	$1, %edx
	movq	96(%rsp), %rdi
	movq	%r12, %rsi
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_33
	incq	%rbx
	cmpq	%rbx, %r14
	jne	.LBB6_11
.LBB6_2:
	xorl	%r12d, %r12d
	jmp	.LBB6_3
	.p2align	4, 0x90
.LBB6_24:
	incq	%r12
.LBB6_3:
	cmpq	%rbp, %r12
	je	.LBB6_4
	movq	24(%rsp), %rax
	movq	(%rax,%r12,8), %r13
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	rhs
	testq	%rax, %rax
	je	.LBB6_18
	movl	$5, %edx
	movq	96(%rsp), %rdi
	leaq	8(%rsp), %rsi
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_33
.LBB6_18:
	xorl	%ebx, %ebx
	jmp	.LBB6_19
	.p2align	4, 0x90
.LBB6_23:
	incq	%rbx
.LBB6_19:
	cmpq	%rbx, %r14
	je	.LBB6_24
	cmpq	%rbx, %r13
	je	.LBB6_23
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	callq	getbit
	testq	%rax, %rax
	je	.LBB6_23
	movl	$4, %edx
	movq	96(%rsp), %rdi
	leaq	8(%rsp), %rsi
	movq	%rbx, %rcx
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	jne	.LBB6_23
.LBB6_33:
	xorl	%eax, %eax
.LBB6_34:
	addq	$40, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.LBB6_4:
	xorl	%r15d, %r15d
	leaq	8(%rsp), %r13
	cmpq	32(%rsp), %r15
	je	.LBB6_29
.LBB6_6:
	xorl	%ebx, %ebx
	jmp	.LBB6_7
	.p2align	4, 0x90
.LBB6_10:
	incq	%rbx
.LBB6_7:
	cmpq	%rbx, %r14
	je	.LBB6_25
	movq	16(%rsp), %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	callq	getbit
	testq	%rax, %rax
	je	.LBB6_10
	movl	$4, %edx
	movq	96(%rsp), %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	jne	.LBB6_10
	jmp	.LBB6_33
.LBB6_25:
	movq	16(%rsp), %rdi
	movq	%r15, %rsi
	callq	rhs
	movq	%rax, %rbx
	movl	$8, %edx
	movq	96(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	movq	%rax, %r9
	callq	emit
	testb	$1, %al
	je	.LBB6_33
	testq	%rbx, %rbx
	je	.LBB6_28
	movl	$5, %edx
	movq	96(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_33
.LBB6_28:
	incq	%r15
	cmpq	32(%rsp), %r15
	jne	.LBB6_6
.LBB6_29:
	movq	8(%rsp), %rcx
	incq	%r14
	movabsq	$55183137658945, %rax
	movq	96(%rsp), %rdx
	movq	%rax, (%rdx)
	movq	$2, 8(%rdx)
	movq	%r14, 16(%rdx)
	movq	%rcx, 24(%rdx)
	shlq	$5, %rcx
	leaq	64(%rcx), %rax
	movq	%rax, 32(%rdx)
	movq	$1, 40(%rdx)
	movq	$0, 56(%rdx)
	movabsq	$-3750763034362895579, %rdx
	xorl	%esi, %esi
	movabsq	$1099511628211, %rdi
	cmpq	%rsi, %rcx
	je	.LBB6_32
.LBB6_31:
	movq	96(%rsp), %r8
	movzbl	64(%r8,%rsi), %r8d
	xorq	%r8, %rdx
	imulq	%rdi, %rdx
	incq	%rsi
	cmpq	%rsi, %rcx
	jne	.LBB6_31
.LBB6_32:
	movq	96(%rsp), %rcx
	movq	%rdx, 48(%rcx)
	jmp	.LBB6_34
.Lfunc_end6:
	.size	qax_affine_packet, .Lfunc_end6-qax_affine_packet

	.section	".note.GNU-stack","",@progbits
