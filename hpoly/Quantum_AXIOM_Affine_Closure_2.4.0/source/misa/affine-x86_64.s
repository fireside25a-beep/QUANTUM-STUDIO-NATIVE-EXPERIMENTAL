	.text
	.file	"affine.ll"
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
	movq	(%rsp), %rax
	shrq	$6, %rax
	leaq	(%rdi,%rax,8), %r13
	movl	$32, %ebp
	subq	%rax, %rbp
	xorl	%ebx, %ebx
	cmpq	%r14, %rbx
	je	.LBB4_3
.LBB4_10:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	callq	rhs
	cmpq	$1, %rax
	ja	.LBB4_30
	movq	$-1, %rax
	movq	(%rsp), %rcx
	shlq	%cl, %rax
	xorl	%ecx, %ecx
	cmpq	%rcx, %rbp
	je	.LBB4_15
	.p2align	4, 0x90
.LBB4_13:
	movq	%rcx, %rdx
	negq	%rdx
	movl	$0, %edx
	sbbq	%rdx, %rdx
	orq	%rax, %rdx
	testq	%rdx, (%r13,%rcx,8)
	jne	.LBB4_30
	incq	%rcx
	cmpq	%rcx, %rbp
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
	movl	$0, %esi
	cmovbq	%rsi, %rax
	movq	%rdx, (%r12,%rcx)
	movq	%rax, 8(%r12,%rcx)
	incq	%rbx
	addq	$264, %r13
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
	subq	$72, %rsp
	movq	%r9, 48(%rsp)
	movq	%r8, %rbp
	movq	%rcx, 56(%rsp)
	movq	%rdx, 8(%rsp)
	movq	%rsi, 40(%rsp)
	movq	%rdi, 24(%rsp)
	movq	$0, 16(%rsp)
	xorl	%r15d, %r15d
	leaq	16(%rsp), %r12
	xorl	%ebx, %ebx
	cmpq	%r15, 8(%rsp)
	jne	.LBB6_12
	jmp	.LBB6_2
	.p2align	4, 0x90
.LBB6_14:
	incq	%rbx
	incq	%r15
	cmpq	%r15, 8(%rsp)
	je	.LBB6_2
.LBB6_12:
	cmpq	%rbp, %rbx
	jae	.LBB6_15
	movq	48(%rsp), %rax
	cmpq	(%rax,%rbx,8), %r15
	je	.LBB6_14
.LBB6_15:
	movl	$1, %edx
	movq	128(%rsp), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_37
	incq	%r15
	cmpq	%r15, 8(%rsp)
	jne	.LBB6_12
.LBB6_2:
	xorl	%esi, %esi
	leaq	16(%rsp), %r15
	cmpq	%rbp, %rsi
	je	.LBB6_4
.LBB6_17:
	movq	48(%rsp), %rax
	movq	(%rax,%rsi,8), %r12
	movq	40(%rsp), %rdi
	movq	%rsi, 32(%rsp)
	callq	rhs
	testq	%rax, %rax
	je	.LBB6_19
	movl	$5, %edx
	movq	128(%rsp), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_37
.LBB6_19:
	movq	32(%rsp), %rsi
	movq	%rsi, %rax
	shlq	$5, %rax
	movq	%rax, 64(%rsp)
	xorl	%r14d, %r14d
	jmp	.LBB6_20
	.p2align	4, 0x90
.LBB6_26:
	incq	%r14
	movq	32(%rsp), %rsi
.LBB6_20:
	cmpq	$32, %r14
	je	.LBB6_27
	leaq	(%rsi,%r14), %rax
	addq	64(%rsp), %rax
	movq	40(%rsp), %rcx
	movq	(%rcx,%rax,8), %r13
	movq	%r14, %rbx
	shlq	$6, %rbx
	jmp	.LBB6_22
	.p2align	4, 0x90
.LBB6_25:
	leaq	-1(%r13), %rax
	andq	%rax, %r13
.LBB6_22:
	testq	%r13, %r13
	je	.LBB6_26
	rep		bsfq	%r13, %rcx
	addq	%rbx, %rcx
	cmpq	%r12, %rcx
	je	.LBB6_25
	movl	$4, %edx
	movq	128(%rsp), %rdi
	movq	%r15, %rsi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	jne	.LBB6_25
	jmp	.LBB6_37
.LBB6_27:
	incq	%rsi
	cmpq	%rbp, %rsi
	jne	.LBB6_17
.LBB6_4:
	xorl	%r15d, %r15d
	leaq	16(%rsp), %r13
	cmpq	56(%rsp), %r15
	je	.LBB6_33
.LBB6_6:
	movq	%r15, %rbx
	shlq	$5, %rbx
	xorl	%r12d, %r12d
	cmpq	$32, %r12
	je	.LBB6_29
.LBB6_8:
	leaq	(%r15,%r12), %rax
	addq	%rbx, %rax
	movq	24(%rsp), %rcx
	movq	(%rcx,%rax,8), %r14
	movq	%r12, %rbp
	shlq	$6, %rbp
	testq	%r14, %r14
	je	.LBB6_28
	.p2align	4, 0x90
.LBB6_10:
	rep		bsfq	%r14, %rcx
	addq	%rbp, %rcx
	movl	$4, %edx
	movq	128(%rsp), %rdi
	movq	%r13, %rsi
	movq	8(%rsp), %r8
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_37
	leaq	-1(%r14), %rax
	andq	%rax, %r14
	testq	%r14, %r14
	jne	.LBB6_10
.LBB6_28:
	incq	%r12
	cmpq	$32, %r12
	jne	.LBB6_8
.LBB6_29:
	movq	24(%rsp), %rdi
	movq	%r15, %rsi
	callq	rhs
	movq	%rax, %r12
	movl	$8, %edx
	movq	128(%rsp), %rdi
	movq	%r13, %rsi
	movq	8(%rsp), %rcx
	xorl	%r8d, %r8d
	movq	%rax, %r9
	callq	emit
	testb	$1, %al
	je	.LBB6_37
	testq	%r12, %r12
	je	.LBB6_32
	movl	$5, %edx
	movq	128(%rsp), %rdi
	movq	%r13, %rsi
	movq	8(%rsp), %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	emit
	testb	$1, %al
	je	.LBB6_37
.LBB6_32:
	incq	%r15
	cmpq	56(%rsp), %r15
	jne	.LBB6_6
.LBB6_33:
	movq	16(%rsp), %rcx
	movq	8(%rsp), %rsi
	incq	%rsi
	movabsq	$55183137658945, %rax
	movq	128(%rsp), %rdx
	movq	%rax, (%rdx)
	movq	$2, 8(%rdx)
	movq	%rsi, 16(%rdx)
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
	je	.LBB6_36
.LBB6_35:
	movq	128(%rsp), %r8
	movzbl	64(%r8,%rsi), %r8d
	xorq	%r8, %rdx
	imulq	%rdi, %rdx
	incq	%rsi
	cmpq	%rsi, %rcx
	jne	.LBB6_35
.LBB6_36:
	movq	128(%rsp), %rcx
	movq	%rdx, 48(%rcx)
	jmp	.LBB6_38
.LBB6_37:
	xorl	%eax, %eax
.LBB6_38:
	addq	$72, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end6:
	.size	qax_affine_packet, .Lfunc_end6-qax_affine_packet

	.section	".note.GNU-stack","",@progbits
