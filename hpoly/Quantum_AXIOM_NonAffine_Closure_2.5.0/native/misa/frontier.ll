; Quantum AXIOM MISA target-neutral, freestanding native kernel semantics.
; No runtime solver, libc or Python dependency in the generated target kernels.
declare double @llvm.sqrt.f64(double)
define i64 @qax_counts(i64 %nodes, i64 %limbs, ptr %edges, ptr %out) {
entry:
 %badN = icmp ult i64 %nodes, 2
 %badL = icmp eq i64 %limbs, 0
 %bad = or i1 %badN, %badL
 br i1 %bad, label %refuse, label %init
init:
 %twice = shl i64 %limbs, 1
 br label %zero
zero:
 %zi = phi i64 [0,%init], [%znext,%zero]
 %zp = getelementptr i64, ptr %out, i64 %zi
 store volatile i64 0, ptr %zp
 %znext = add i64 %zi, 1
 %zd = icmp eq i64 %znext, %twice
 br i1 %zd, label %one, label %zero
one:
 %oneP = getelementptr i64, ptr %out, i64 %limbs
 store i64 1, ptr %oneP
 br label %outer
outer:
 %i = phi i64 [2,%one], [%in,%advance]
 %done = icmp eq i64 %i,%nodes
 br i1 %done,label %ok,label %get
get:
 %e = shl i64 %i,1
 %ep = getelementptr i64,ptr %edges,i64 %e
 %ep2 = getelementptr i64,ptr %ep,i64 1
 %a = load i64,ptr %ep
 %b = load i64,ptr %ep2
 %ga = icmp ult i64 %a,%i
 %gb = icmp ult i64 %b,%i
 %valid = and i1 %ga,%gb
 br i1 %valid,label %offset,label %refuse
offset:
 %ao = mul i64 %a,%limbs
 %bo = mul i64 %b,%limbs
 %io = mul i64 %i,%limbs
 br label %inner
inner:
 %j = phi i64 [0,%offset],[%jn,%inner]
 %carry = phi i64 [0,%offset],[%cnext,%inner]
 %ai = add i64 %ao,%j
 %bi = add i64 %bo,%j
 %ii = add i64 %io,%j
 %ap = getelementptr i64,ptr %out,i64 %ai
 %bp = getelementptr i64,ptr %out,i64 %bi
 %ip = getelementptr i64,ptr %out,i64 %ii
 %av = load i64,ptr %ap
 %bv = load i64,ptr %bp
 %s0 = add i64 %av,%bv
 %c0 = icmp ult i64 %s0,%av
 %s = add i64 %s0,%carry
 %c1 = icmp ult i64 %s,%s0
 %co = or i1 %c0,%c1
 %cnext = zext i1 %co to i64
 store i64 %s,ptr %ip
 %jn = add i64 %j,1
 %jd = icmp eq i64 %jn,%limbs
 br i1 %jd,label %check,label %inner
check:
 br i1 %co,label %overflow,label %advance
advance:
 %in = add i64 %i,1
 br label %outer
ok:
 ret i64 0
refuse:
 ret i64 65
overflow:
 ret i64 66
}
define i64 @qax_frontier_step(i64 %limbs,ptr %state,ptr %hit,ptr %closing,ptr %after,ptr %out) {
entry:
 br label %loop
loop:
 %i=phi i64 [0,%entry],[%next,%emit]
 %done=icmp eq i64 %i,%limbs
 br i1 %done,label %ok,label %check
check:
 %sp=getelementptr i64,ptr %state,i64 %i
 %hp=getelementptr i64,ptr %hit,i64 %i
 %cp=getelementptr i64,ptr %closing,i64 %i
 %s=load i64,ptr %sp
 %h=load i64,ptr %hp
 %c=load i64,ptr %cp
 %u=or i64 %s,%h
 %inv=xor i64 %u,-1
 %missing=and i64 %inv,%c
 %bad=icmp ne i64 %missing,0
 br i1 %bad,label %reject,label %emit
emit:
 %ap=getelementptr i64,ptr %after,i64 %i
 %op=getelementptr i64,ptr %out,i64 %i
 %a=load i64,ptr %ap
 %v=and i64 %u,%a
 store i64 %v,ptr %op
 %next=add i64 %i,1
 br label %loop
ok:
 ret i64 0
reject:
 ret i64 1
}
define i64 @qax_xor_transition(i64 %nodes,ptr %edges,i64 %parent,i64 %bit,ptr %dst) {
entry:
 %x=icmp uge i64 %parent,2
 %y=icmp ult i64 %parent,%nodes
 %z=icmp ule i64 %bit,1
 %xy=and i1 %x,%y
 %valid=and i1 %xy,%z
 br i1 %valid,label %read,label %bad
read:
 %twice=shl i64 %parent,1
 %idx=add i64 %twice,%bit
 %p=getelementptr i64,ptr %edges,i64 %idx
 %v=load i64,ptr %p
 %ok=icmp ult i64 %v,%parent
 br i1 %ok,label %apply,label %bad
apply:
 %d=load i64,ptr %dst
 %r=xor i64 %d,%v
 store i64 %r,ptr %dst
 ret i64 0
bad:
 ret i64 65
}
; Validate all gate operands before execution.
define i64 @qax_gates(ptr %w,i64 %nw,ptr %ops,i64 %ng,i64 %reverse) {
entry:
 %nonempty=icmp ne i64 %nw,0
 %rvalid=icmp ule i64 %reverse,1
 %head=and i1 %nonempty,%rvalid
 br i1 %head,label %validate,label %bad
validate:
 %i=phi i64 [0,%entry],[%ni,%nextvalid]
 %vdone=icmp eq i64 %i,%ng
 br i1 %vdone,label %run,label %read
read:
 %off=shl i64 %i,2
 %p=getelementptr i64,ptr %ops,i64 %off
 %p1=getelementptr i64,ptr %p,i64 1
 %p2=getelementptr i64,ptr %p,i64 2
 %p3=getelementptr i64,ptr %p,i64 3
 %op=load i64,ptr %p
 %a=load i64,ptr %p1
 %b=load i64,ptr %p2
 %t=load i64,ptr %p3
 %tv=icmp ult i64 %t,%nw
 br i1 %tv,label %kind,label %bad
kind:
 switch i64 %op,label %bad [i64 1,label %xcheck i64 2,label %cxcheck i64 3,label %cccheck]
xcheck:
 %xa=icmp eq i64 %a,0
 %xb=icmp eq i64 %b,0
 %xx=and i1 %xa,%xb
 br i1 %xx,label %nextvalid,label %bad
cxcheck:
 %ca=icmp ult i64 %a,%nw
 %ct=icmp ne i64 %a,%t
 %cb=icmp eq i64 %b,0
 %cc=and i1 %ca,%ct
 %ccc=and i1 %cc,%cb
 br i1 %ccc,label %nextvalid,label %bad
cccheck:
 %aa=icmp ult i64 %a,%nw
 %bb=icmp ult i64 %b,%nw
 %at=icmp ne i64 %a,%t
 %bt=icmp ne i64 %b,%t
 %ab=icmp ne i64 %a,%b
 %v1=and i1 %aa,%bb
 %v2=and i1 %at,%bt
 %v3=and i1 %v1,%v2
 %v4=and i1 %v3,%ab
 br i1 %v4,label %nextvalid,label %bad
nextvalid:
 %ni=add i64 %i,1
 br label %validate
run:
 br label %loop
loop:
 %j=phi i64 [0,%run],[%jn,%write]
 %done=icmp eq i64 %j,%ng
 br i1 %done,label %ok,label %decode
decode:
 %last=sub i64 %ng,1
 %rev=sub i64 %last,%j
 %isrev=icmp ne i64 %reverse,0
 %idx=select i1 %isrev,i64 %rev,i64 %j
 %off2=shl i64 %idx,2
 %q=getelementptr i64,ptr %ops,i64 %off2
 %q1=getelementptr i64,ptr %q,i64 1
 %q2=getelementptr i64,ptr %q,i64 2
 %q3=getelementptr i64,ptr %q,i64 3
 %o=load i64,ptr %q
 %ca2=load i64,ptr %q1
 %cb2=load i64,ptr %q2
 %t2=load i64,ptr %q3
 %tp=getelementptr i64,ptr %w,i64 %t2
 switch i64 %o,label %bad [i64 1,label %x i64 2,label %cx i64 3,label %ccx]
x:
 br label %write
cx:
 %acp=getelementptr i64,ptr %w,i64 %ca2
 %ac=load i64,ptr %acp
 br label %write
ccx:
 %aa2=getelementptr i64,ptr %w,i64 %ca2
 %bb2=getelementptr i64,ptr %w,i64 %cb2
 %av2=load i64,ptr %aa2
 %bv2=load i64,ptr %bb2
 %ab2=and i64 %av2,%bv2
 br label %write
write:
 %mask=phi i64 [-1,%x],[%ac,%cx],[%ab2,%ccx]
 %old=load i64,ptr %tp
 %new=xor i64 %old,%mask
 store i64 %new,ptr %tp
 %jn=add i64 %j,1
 br label %loop
ok:
 ret i64 0
bad:
 ret i64 65
}
define void @qax_branch(double %amplitude,double %p0,double %p1,ptr %out) {
entry:
 %r0=call double @llvm.sqrt.f64(double %p0)
 %r1=call double @llvm.sqrt.f64(double %p1)
 %v0=fmul double %r0,%amplitude
 %v1=fmul double %r1,%amplitude
 %p=getelementptr double,ptr %out,i64 1
 store double %v0,ptr %out
 store double %v1,ptr %p
 ret void
}
