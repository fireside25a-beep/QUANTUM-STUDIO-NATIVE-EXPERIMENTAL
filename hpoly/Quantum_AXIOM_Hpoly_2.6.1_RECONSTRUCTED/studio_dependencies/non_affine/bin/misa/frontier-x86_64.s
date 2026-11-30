	.text
	.file	"frontier.ll"
	.globl	qax_counts
	.p2align	4, 0x90
	.type	qax_counts,@function
qax_counts:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r12
	.cfi_def_cfa_offset 40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	cmpq	$2, %rdi
	setb	%al
	testq	%rsi, %rsi
	sete	%r8b
	orb	%al, %r8b
	je	.LBB0_1
.LBB0_13:
	movl	$65, %eax
	jmp	.LBB0_12
.LBB0_1:
	leaq	(%rsi,%rsi), %rax
	xorl	%r8d, %r8d
	.p2align	4, 0x90
.LBB0_2:
	movq	$0, (%rcx,%r8,8)
	incq	%r8
	cmpq	%r8, %rax
	jne	.LBB0_2
	movq	$1, (%rcx,%rsi,8)
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rcx, %rax
	leaq	(,%rsi,8), %r8
	movl	$2, %r9d
	cmpq	%rdi, %r9
	je	.LBB0_11
	.p2align	4, 0x90
.LBB0_5:
	movq	%r9, %r11
	shlq	$4, %r11
	movq	(%rdx,%r11), %r10
	cmpq	%r9, %r10
	jae	.LBB0_13
	movq	8(%rdx,%r11), %r11
	cmpq	%r9, %r11
	jae	.LBB0_13
	imulq	%r8, %r11
	addq	%rcx, %r11
	imulq	%r8, %r10
	addq	%rcx, %r10
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	.p2align	4, 0x90
.LBB0_8:
	movq	(%r10,%rbx,8), %r15
	addq	(%r11,%rbx,8), %r15
	setb	%r12b
	addq	%r14, %r15
	setb	%bpl
	orb	%r12b, %bpl
	movzbl	%bpl, %r14d
	movq	%r15, (%rax,%rbx,8)
	incq	%rbx
	cmpq	%rbx, %rsi
	jne	.LBB0_8
	testb	%bpl, %bpl
	jne	.LBB0_14
	incq	%r9
	addq	%r8, %rax
	cmpq	%rdi, %r9
	jne	.LBB0_5
.LBB0_11:
	xorl	%eax, %eax
	jmp	.LBB0_12
.LBB0_14:
	movl	$66, %eax
.LBB0_12:
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	qax_counts, .Lfunc_end0-qax_counts
	.cfi_endproc

	.globl	qax_frontier_step
	.p2align	4, 0x90
	.type	qax_frontier_step,@function
qax_frontier_step:
	.cfi_startproc
	xorl	%eax, %eax
	cmpq	%rax, %rdi
	je	.LBB1_4
	.p2align	4, 0x90
.LBB1_2:
	movq	(%rsi,%rax,8), %r10
	orq	(%rdx,%rax,8), %r10
	movq	%r10, %r11
	notq	%r11
	testq	%r11, (%rcx,%rax,8)
	jne	.LBB1_5
	andq	(%r8,%rax,8), %r10
	movq	%r10, (%r9,%rax,8)
	incq	%rax
	cmpq	%rax, %rdi
	jne	.LBB1_2
.LBB1_4:
	xorl	%eax, %eax
	retq
.LBB1_5:
	movl	$1, %eax
	retq
.Lfunc_end1:
	.size	qax_frontier_step, .Lfunc_end1-qax_frontier_step
	.cfi_endproc

	.globl	qax_xor_transition
	.p2align	4, 0x90
	.type	qax_xor_transition,@function
qax_xor_transition:
	.cfi_startproc
	cmpq	$2, %rdx
	setb	%al
	cmpq	%rdi, %rdx
	setae	%dil
	cmpq	$2, %rcx
	setae	%r9b
	orb	%al, %dil
	orb	%r9b, %dil
	jne	.LBB2_3
	leaq	(%rcx,%rdx,2), %rax
	movq	(%rsi,%rax,8), %rax
	cmpq	%rdx, %rax
	jae	.LBB2_3
	xorq	%rax, (%r8)
	xorl	%eax, %eax
	retq
.LBB2_3:
	movl	$65, %eax
	retq
.Lfunc_end2:
	.size	qax_xor_transition, .Lfunc_end2-qax_xor_transition
	.cfi_endproc

	.globl	qax_gates
	.p2align	4, 0x90
	.type	qax_gates,@function
qax_gates:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
	testq	%rsi, %rsi
	sete	%al
	cmpq	$2, %r8
	setae	%r9b
	orb	%al, %r9b
	jne	.LBB3_11
	leaq	24(%rdx), %rax
	movq	%rcx, %r9
	jmp	.LBB3_2
	.p2align	4, 0x90
.LBB3_17:
	addq	$32, %rax
.LBB3_2:
	subq	$1, %r9
	jb	.LBB3_18
	movq	(%rax), %rbx
	cmpq	%rsi, %rbx
	jae	.LBB3_11
	movq	-24(%rax), %r14
	movq	-16(%rax), %r11
	movq	-8(%rax), %r10
	cmpq	$3, %r14
	je	.LBB3_12
	cmpq	$2, %r14
	je	.LBB3_8
	cmpq	$1, %r14
	jne	.LBB3_11
	orq	%r10, %r11
	je	.LBB3_17
	jmp	.LBB3_11
	.p2align	4, 0x90
.LBB3_8:
	cmpq	%rsi, %r11
	jae	.LBB3_11
	cmpq	%rbx, %r11
	je	.LBB3_11
	testq	%r10, %r10
	je	.LBB3_17
	jmp	.LBB3_11
	.p2align	4, 0x90
.LBB3_12:
	cmpq	%rsi, %r11
	jae	.LBB3_11
	cmpq	%rsi, %r10
	jae	.LBB3_11
	cmpq	%rbx, %r11
	je	.LBB3_11
	cmpq	%rbx, %r10
	je	.LBB3_11
	cmpq	%r10, %r11
	jne	.LBB3_17
.LBB3_11:
	movl	$65, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	retq
.LBB3_18:
	.cfi_def_cfa_offset 24
	decq	%rcx
	xorl	%eax, %eax
	jmp	.LBB3_19
	.p2align	4, 0x90
.LBB3_24:
	movq	(%rdi,%r9,8), %r9
.LBB3_26:
	xorq	%r9, (%rdi,%rsi,8)
	incq	%rax
	decq	%rcx
.LBB3_19:
	cmpq	$-1, %rcx
	je	.LBB3_27
	testq	%r8, %r8
	movq	%rax, %r11
	cmovneq	%rcx, %r11
	shlq	$5, %r11
	movq	(%rdx,%r11), %r10
	movq	8(%rdx,%r11), %r9
	movq	24(%rdx,%r11), %rsi
	cmpq	$3, %r10
	je	.LBB3_25
	cmpq	$2, %r10
	je	.LBB3_24
	cmpq	$1, %r10
	jne	.LBB3_11
	movq	$-1, %r9
	jmp	.LBB3_26
	.p2align	4, 0x90
.LBB3_25:
	movq	16(%rdx,%r11), %r10
	movq	(%rdi,%r9,8), %r9
	andq	(%rdi,%r10,8), %r9
	jmp	.LBB3_26
.LBB3_27:
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end3:
	.size	qax_gates, .Lfunc_end3-qax_gates
	.cfi_endproc

	.globl	qax_branch
	.p2align	4, 0x90
	.type	qax_branch,@function
qax_branch:
	.cfi_startproc
	sqrtsd	%xmm1, %xmm1
	sqrtsd	%xmm2, %xmm2
	mulsd	%xmm0, %xmm1
	mulsd	%xmm0, %xmm2
	movsd	%xmm1, (%rdi)
	movsd	%xmm2, 8(%rdi)
	retq
.Lfunc_end4:
	.size	qax_branch, .Lfunc_end4-qax_branch
	.cfi_endproc

	.section	".note.GNU-stack","",@progbits
