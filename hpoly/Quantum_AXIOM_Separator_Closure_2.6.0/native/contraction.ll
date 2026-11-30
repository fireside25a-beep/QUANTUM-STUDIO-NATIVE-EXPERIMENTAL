; Quantum AXIOM exact separator contraction. Freestanding MISA LLVM IR.
; Inputs are disjoint caller-owned word buffers. All integers are unsigned,
; little-endian multiword. 65 invalid input, 66 exact overflow, 0 success.
define i64 @qax_add(ptr %out, ptr %a, ptr %b, i64 %n) {
entry:
 %empty=icmp eq i64 %n,0
 br i1 %empty,label %bad,label %loop
loop:
 %j=phi i64 [0,%entry],[%next,%loop]
 %c=phi i64 [0,%entry],[%c2,%loop]
 %ap=getelementptr i64,ptr %a,i64 %j
 %bp=getelementptr i64,ptr %b,i64 %j
 %op=getelementptr i64,ptr %out,i64 %j
 %av=load i64,ptr %ap
 %bv=load i64,ptr %bp
 %s0=add i64 %av,%bv
 %s=add i64 %s0,%c
 %o0=icmp ult i64 %s0,%av
 %o1=icmp ult i64 %s,%s0
 %o=or i1 %o0,%o1
 %c2=zext i1 %o to i64
 store i64 %s,ptr %op
 %next=add i64 %j,1
 %done=icmp eq i64 %next,%n
 br i1 %done,label %ret,label %loop
ret:
 %r=select i1 %o,i64 66,i64 0
 ret i64 %r
bad:
 ret i64 65
}
define i64 @qax_mul(ptr %out, ptr %a, ptr %b, i64 %n) {
entry:
 %empty=icmp eq i64 %n,0
 br i1 %empty,label %bad,label %clear
clear:
 %z=phi i64 [0,%entry],[%zn,%clear]
 %zp=getelementptr i64,ptr %out,i64 %z
 store volatile i64 0,ptr %zp
 %zn=add i64 %z,1
 %zd=icmp eq i64 %zn,%n
 br i1 %zd,label %outer,label %clear
outer:
 %i=phi i64 [0,%clear],[%in,%advance]
 %done=icmp eq i64 %i,%n
 br i1 %done,label %ok,label %read_a
read_a:
 %ap=getelementptr i64,ptr %a,i64 %i
 %av=load i64,ptr %ap
 %zero=icmp eq i64 %av,0
 br i1 %zero,label %advance,label %prepare
prepare:
 %ai=zext i64 %av to i128
 %limit=sub i64 %n,%i
 br label %inner
inner:
 %j=phi i64 [0,%prepare],[%jn,%inner]
 %carry=phi i64 [0,%prepare],[%ch,%inner]
 %bp=getelementptr i64,ptr %b,i64 %j
 %bv=load i64,ptr %bp
 %bi=zext i64 %bv to i128
 %ix=add i64 %i,%j
 %op=getelementptr i64,ptr %out,i64 %ix
 %ov=load i64,ptr %op
 %ow=zext i64 %ov to i128
 %cw=zext i64 %carry to i128
 %prod=mul i128 %ai,%bi
 %p1=add i128 %prod,%ow
 %p2=add i128 %p1,%cw
 %lo=trunc i128 %p2 to i64
 %hi=lshr i128 %p2,64
 %ch=trunc i128 %hi to i64
 store i64 %lo,ptr %op
 %jn=add i64 %j,1
 %jd=icmp eq i64 %jn,%limit
 br i1 %jd,label %carrycheck,label %inner
carrycheck:
 %carrybad=icmp ne i64 %ch,0
 br i1 %carrybad,label %overflow,label %tail
tail:
 %k=phi i64 [%limit,%carrycheck],[%kn,%tailcheck]
 %end=icmp eq i64 %k,%n
 br i1 %end,label %advance,label %tailcheck
tailcheck:
 %tp=getelementptr i64,ptr %b,i64 %k
 %tv=load i64,ptr %tp
 %tb=icmp ne i64 %tv,0
 %kn=add i64 %k,1
 br i1 %tb,label %overflow,label %tail
advance:
 %in=add i64 %i,1
 br label %outer
ok:
 ret i64 0
bad:
 ret i64 65
overflow:
 ret i64 66
}
; Project the assigned bits selected by a scope mask, maintaining their order.
define i64 @qax_project(i64 %assignment,i64 %mask) {
entry:
 br label %loop
loop:
 %a=phi i64 [%assignment,%entry],[%an,%step]
 %m=phi i64 [%mask,%entry],[%mn,%step]
 %j=phi i64 [0,%entry],[%jn,%step]
 %r=phi i64 [0,%entry],[%rn,%step]
 %done=icmp eq i64 %m,0
 br i1 %done,label %finish,label %step
step:
 %selected=and i64 %m,1
 %bit=and i64 %a,1
 %v=and i64 %selected,%bit
 %term=shl i64 %v,%j
 %rn=or i64 %r,%term
 %jn=add i64 %j,%selected
 %mn=lshr i64 %m,1
 %an=lshr i64 %a,1
 br label %loop
finish:
 ret i64 %r
}
; Multiply the selected entries from every incoming factor for each union row.
; offsets count factor rows, not words; masks use union-scope bit positions.
define i64 @qax_contract(i64 %limbs,i64 %rows,i64 %nf,ptr %masks,ptr %offsets,ptr %data,ptr %out,ptr %tmp) {
entry:
 %lbad=icmp eq i64 %limbs,0
 %rbad=icmp eq i64 %rows,0
 %bad=or i1 %lbad,%rbad
 br i1 %bad,label %invalid,label %row
row:
 %r=phi i64 [0,%entry],[%rn,%rowdone]
 %base=mul i64 %r,%limbs
 %rp=getelementptr i64,ptr %out,i64 %base
 br label %one
one:
 %i=phi i64 [0,%row],[%in,%one]
 %p=getelementptr i64,ptr %rp,i64 %i
 %first=icmp eq i64 %i,0
 %val=zext i1 %first to i64
 store i64 %val,ptr %p
 %in=add i64 %i,1
 %id=icmp eq i64 %in,%limbs
 br i1 %id,label %fac,label %one
fac:
 %f=phi i64 [0,%one],[%fn,%copydone]
 %fd=icmp eq i64 %f,%nf
 br i1 %fd,label %rowdone,label %select
select:
 %mp=getelementptr i64,ptr %masks,i64 %f
 %of=getelementptr i64,ptr %offsets,i64 %f
 %m=load i64,ptr %mp
 %o=load i64,ptr %of
 %index=call i64 @qax_project(i64 %r,i64 %m)
 %tableidx=add i64 %o,%index
 %wordidx=mul i64 %tableidx,%limbs
 %b=getelementptr i64,ptr %data,i64 %wordidx
 %rc=call i64 @qax_mul(ptr %tmp,ptr %rp,ptr %b,i64 %limbs)
 %good=icmp eq i64 %rc,0
 br i1 %good,label %copy,label %error
copy:
 %j=phi i64 [0,%select],[%jn,%copy]
 %tp=getelementptr i64,ptr %tmp,i64 %j
 %dst=getelementptr i64,ptr %rp,i64 %j
 %tv=load i64,ptr %tp
 store i64 %tv,ptr %dst
 %jn=add i64 %j,1
 %jd=icmp eq i64 %jn,%limbs
 br i1 %jd,label %copydone,label %copy
copydone:
 %fn=add i64 %f,1
 br label %fac
rowdone:
 %rn=add i64 %r,1
 %rd=icmp eq i64 %rn,%rows
 br i1 %rd,label %ok,label %row
ok:
 ret i64 0
error:
 ret i64 %rc
invalid:
 ret i64 65
}
; Eliminated variable occupies the most significant union bit.
define i64 @qax_marginal(i64 %limbs,i64 %half,ptr %product,ptr %out) {
entry:
 %lbad=icmp eq i64 %limbs,0
 %hbad=icmp eq i64 %half,0
 %bad=or i1 %lbad,%hbad
 br i1 %bad,label %invalid,label %loop
loop:
 %i=phi i64 [0,%entry],[%in,%advance]
 %idx=mul i64 %i,%limbs
 %b0=add i64 %i,%half
 %idx1=mul i64 %b0,%limbs
 %a=getelementptr i64,ptr %product,i64 %idx
 %b=getelementptr i64,ptr %product,i64 %idx1
 %o=getelementptr i64,ptr %out,i64 %idx
 %rc=call i64 @qax_add(ptr %o,ptr %a,ptr %b,i64 %limbs)
 %ok=icmp eq i64 %rc,0
 br i1 %ok,label %advance,label %error
advance:
 %in=add i64 %i,1
 %done=icmp eq i64 %in,%half
 br i1 %done,label %finish,label %loop
finish:
 ret i64 0
error:
 ret i64 %rc
invalid:
 ret i64 65
}
