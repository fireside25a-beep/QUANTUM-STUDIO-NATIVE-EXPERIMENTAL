declare i64 @llvm.cttz.i64(i64,i1)
; Native portable GF(2) affine synthesis, packed 2047-position rows.
; Row ABI: 32 little-endian words of coefficients followed by rhs (0 or 1).
; All memory is allocated by caller. m<=128. No system or runtime imports.
define internal i64 @getbit(ptr %rows,i64 %r,i64 %c) alwaysinline {
 %a = mul i64 %r,33
 %w = lshr i64 %c,6
 %o = add i64 %a,%w
 %p = getelementptr i64,ptr %rows,i64 %o
 %x = load i64, ptr %p,align 8
 %s = and i64 %c,63
 %z = lshr i64 %x,%s
 %v = and i64 %z,1
 ret i64 %v
}
define internal i64 @rhs(ptr %rows,i64 %r) alwaysinline {
 %a=mul i64 %r,33
 %b=add i64 %a,32
 %p=getelementptr i64,ptr %rows,i64 %b
 %x=load i64,ptr %p,align 8
 ret i64 %x
}
define internal void @swap(ptr %a, i64 %r,i64 %s,i64 %stride) {
entry:
 %r0=mul i64 %r,%stride
 %s0=mul i64 %s,%stride
 br label %loop
loop:
 %i=phi i64 [0,%entry],[%j,%loop]
 %r1=add i64 %r0,%i
 %s1=add i64 %s0,%i
 %p=getelementptr i64,ptr %a,i64 %r1
 %q=getelementptr i64,ptr %a,i64 %s1
 %x=load i64,ptr %p,align 8
 %y=load i64,ptr %q,align 8
 store i64 %x,ptr %q,align 8
 store i64 %y,ptr %p,align 8
 %j=add i64 %i,1
 %e=icmp eq i64 %j,%stride
 br i1 %e,label %end,label %loop
end:
 ret void
}
define internal void @xorrows(ptr %a,i64 %r,i64 %s,i64 %stride) {
entry:
 %r0=mul i64 %r,%stride
 %s0=mul i64 %s,%stride
 br label %loop
loop:
 %i=phi i64 [0,%entry],[%j,%loop]
 %r1=add i64 %r0,%i
 %s1=add i64 %s0,%i
 %p=getelementptr i64,ptr %a,i64 %r1
 %q=getelementptr i64,ptr %a,i64 %s1
 %x=load i64,ptr %p,align 8
 %y=load i64,ptr %q,align 8
 %z=xor i64 %x,%y
 store i64 %z,ptr %p,align 8
 %j=add i64 %i,1
 %e=icmp eq i64 %j,%stride
 br i1 %e,label %end,label %loop
end:
 ret void
}
; Return rank >=0; -1 inconsistency with contradiction mask in cert[0..1];
; -2 malformed. Inputs are overwritten only after validation.
define i64 @qax_affine_rref(ptr %rows,i64 %n,i64 %m,ptr %pivots,ptr %comb,ptr %cert) nounwind {
entry:
 %n0=icmp uge i64 %n,1
 %n1=icmp ule i64 %n,2047
 %m0=icmp ule i64 %m,128
 %ok0=and i1 %n0,%n1
 %ok=and i1 %ok0,%m0
 br i1 %ok,label %validate,label %bad
validate:
 %r=phi i64 [0,%entry],[%rn,%vnext]
 %vdone=icmp eq i64 %r,%m
 br i1 %vdone,label %col,label %vrhs
vrhs:
 %rhs=call i64 @rhs(ptr %rows,i64 %r)
 %validrhs=icmp ule i64 %rhs,1
 br i1 %validrhs,label %vpad,label %bad
vpad:
 %wi=lshr i64 %n,6
 %sh=and i64 %n,63
 %mask0=shl i64 -1,%sh
 br label %vwords
vwords:
 %w=phi i64 [%wi,%vpad],[%wn,%vpnext]
 %wend=icmp eq i64 %w,32
 br i1 %wend,label %vnext,label %vpbit
vpbit:
 %rowoff=mul i64 %r,33
 %wordoff=add i64 %rowoff,%w
 %wordptr=getelementptr i64,ptr %rows,i64 %wordoff
 %word=load i64,ptr %wordptr,align 8
 %first=icmp eq i64 %w,%wi
 %padmask=select i1 %first,i64 %mask0,i64 -1
 %invalid=and i64 %word,%padmask
 %bz=icmp eq i64 %invalid,0
 br i1 %bz,label %vpnext,label %bad
vpnext:
 %wn=add i64 %w,1
 br label %vwords
vnext:
 %ci=mul i64 %r,2
 %p0=getelementptr i64,ptr %comb,i64 %ci
 %p1=getelementptr i64,ptr %p0,i64 1
 %s=and i64 %r,63
 %mask=shl i64 1,%s
 %lo=icmp ult i64 %r,64
 %x=select i1 %lo,i64 %mask,i64 0
 %y=select i1 %lo,i64 0,i64 %mask
 store i64 %x,ptr %p0,align 8
 store i64 %y,ptr %p1,align 8
 %rn=add i64 %r,1
 br label %validate
col:
 %k=phi i64 [0,%validate],[%kn,%advance]
 %j=phi i64 [0,%validate],[%jn,%advance]
 %je=icmp eq i64 %j,%n
 %ke=icmp eq i64 %k,%m
 %end=or i1 %je,%ke
 br i1 %end,label %contr,label %search
search:
 %i=phi i64 [%k,%col],[%in,%searchnext]
 %ie=icmp eq i64 %i,%m
 br i1 %ie,label %missing,label %test
test:
 %b2=call i64 @getbit(ptr %rows,i64 %i,i64 %j)
 %hit=icmp ne i64 %b2,0
 br i1 %hit,label %pivot,label %searchnext
searchnext:
 %in=add i64 %i,1
 br label %search
missing:
 br label %advance
pivot:
 call void @swap(ptr %rows,i64 %k,i64 %i,i64 33)
 call void @swap(ptr %comb,i64 %k,i64 %i,i64 2)
 %pp=getelementptr i64,ptr %pivots,i64 %k
 store i64 %j,ptr %pp,align 8
 br label %elim
elim:
 %e=phi i64 [0,%pivot],[%en,%elimnext]
 %ee=icmp eq i64 %e,%m
 br i1 %ee,label %pdone,label %exclude
exclude:
 %self=icmp eq i64 %e,%k
 br i1 %self,label %elimnext,label %ebit
ebit:
 %v=call i64 @getbit(ptr %rows,i64 %e,i64 %j)
 %nz=icmp ne i64 %v,0
 br i1 %nz,label %exor,label %elimnext
exor:
 call void @xorrows(ptr %rows,i64 %e,i64 %k,i64 33)
 call void @xorrows(ptr %comb,i64 %e,i64 %k,i64 2)
 br label %elimnext
elimnext:
 %en=add i64 %e,1
 br label %elim
pdone:
 %kp=add i64 %k,1
 br label %advance
advance:
 %kn=phi i64 [%k,%missing],[%kp,%pdone]
 %jn=add i64 %j,1
 br label %col
contr:
 %t=phi i64 [%k,%col],[%tn,%contrnext]
 %te=icmp eq i64 %t,%m
 br i1 %te,label %success,label %ctest
ctest:
 %cr=call i64 @rhs(ptr %rows,i64 %t)
 %cz=icmp eq i64 %cr,0
 br i1 %cz,label %contrnext,label %unsat
contrnext:
 %tn=add i64 %t,1
 br label %contr
unsat:
 %idx=mul i64 %t,2
 %q=getelementptr i64,ptr %comb,i64 %idx
 %q1=getelementptr i64,ptr %q,i64 1
 %a=load i64,ptr %q,align 8
 %b3=load i64,ptr %q1,align 8
 store i64 %a,ptr %cert,align 8
 %cert1=getelementptr i64,ptr %cert,i64 1
 store i64 %b3,ptr %cert1,align 8
 ret i64 -1
success:
 ret i64 %k
bad:
 ret i64 -2
}
; Record constructor with explicit bound: count at most 16384.
define internal i1 @emit(ptr %packet,ptr %count,i64 %op,i64 %a,i64 %b,i64 %c) {
entry:
 %i=load i64,ptr %count,align 8
 %ok=icmp ult i64 %i,16384
 br i1 %ok,label %put,label %full
put:
 %j=mul i64 %i,4
 %k=add i64 %j,8
 %p=getelementptr i64,ptr %packet,i64 %k
 store i64 %op,ptr %p,align 8
 %p1=getelementptr i64,ptr %p,i64 1
 %p2=getelementptr i64,ptr %p,i64 2
 %p3=getelementptr i64,ptr %p,i64 3
 store i64 %a,ptr %p1,align 8
 store i64 %b,ptr %p2,align 8
 store i64 %c,ptr %p3,align 8
 %next=add i64 %i,1
 store i64 %next,ptr %count,align 8
 ret i1 true
full:
 ret i1 false
}
; Caller provides validated original rows and RREF plus ascending pivot array.
; Emit H free variables, X affine offsets, CNOT free -> pivot, then coherent
; parity readout into a single ancilla. Its measured output is deterministic.
define i64 @qax_affine_packet(ptr %orig,ptr %rows,i64 %n,i64 %m,i64 %rank,ptr %pivots,ptr %packet) nounwind {
entry:
 %cnt=alloca i64, align 8
 store i64 0,ptr %cnt,align 8
 br label %free
free:
 %c=phi i64 [0,%entry],[%cn,%fnext]
 %p=phi i64 [0,%entry],[%pn,%fnext]
 %end=icmp eq i64 %c,%n
 br i1 %end,label %row,label %pivotexist
pivotexist:
 %has=icmp ult i64 %p,%rank
 br i1 %has,label %pivotcheck,label %had
pivotcheck:
 %pp=getelementptr i64,ptr %pivots,i64 %p
 %pv=load i64,ptr %pp,align 8
 %isp=icmp eq i64 %pv,%c
 br i1 %isp,label %skip,label %had
skip:
 %ps=add i64 %p,1
 br label %fnext
had:
 %h=call i1 @emit(ptr %packet,ptr %cnt,i64 1,i64 %c,i64 0,i64 0)
 br i1 %h,label %fnext,label %fail
fnext:
 %pn=phi i64 [%ps,%skip],[%p,%had]
 %cn=add i64 %c,1
 br label %free
row:
 %r=phi i64 [0,%free],[%rn,%rownext]
 %rend=icmp eq i64 %r,%rank
 br i1 %rend,label %checkrow,label %offset
offset:
 %pr=getelementptr i64,ptr %pivots,i64 %r
 %pi=load i64,ptr %pr,align 8
 %b=call i64 @rhs(ptr %rows,i64 %r)
 %one=icmp ne i64 %b,0
 br i1 %one,label %xgate,label %controls
xgate:
 %x=call i1 @emit(ptr %packet,ptr %cnt,i64 5,i64 %pi,i64 0,i64 0)
 br i1 %x,label %controls,label %fail
controls:
 %jword=phi i64 [0,%offset],[0,%xgate],[%jw_next,%wordnext]
 %wend1=icmp eq i64 %jword,32
 br i1 %wend1,label %rownext,label %loadword
loadword:
 %roff=mul i64 %r,33
 %woff=add i64 %roff,%jword
 %wp=getelementptr i64,ptr %rows,i64 %woff
 %valword=load i64,ptr %wp,align 8
 br label %bits
bits:
 %remain=phi i64 [%valword,%loadword],[%rest,%bitnext]
 %empty=icmp eq i64 %remain,0
 br i1 %empty,label %wordnext,label %bit
bit:
 %ct=call i64 @llvm.cttz.i64(i64 %remain,i1 true)
 %base=shl i64 %jword,6
 %j=add i64 %base,%ct
 %eq=icmp eq i64 %j,%pi
 br i1 %eq,label %bitnext,label %cx
cx:
 %cxok=call i1 @emit(ptr %packet,ptr %cnt,i64 4,i64 %j,i64 %pi,i64 0)
 br i1 %cxok,label %bitnext,label %fail
bitnext:
 %minus=add i64 %remain,-1
 %rest=and i64 %remain,%minus
 br label %bits
wordnext:
 %jw_next=add i64 %jword,1
 br label %controls
rownext:
 %rn=add i64 %r,1
 br label %row
checkrow:
 %i=phi i64 [0,%row],[%in,%checknext]
 %ie=icmp eq i64 %i,%m
 br i1 %ie,label %finish,label %cc
cc:
 %tw=phi i64 [0,%checkrow],[%tw_next,%ctwordnext]
 %te=icmp eq i64 %tw,32
 br i1 %te,label %measure,label %ctload
ctload:
 %rowbase=mul i64 %i,33
 %wo=add i64 %rowbase,%tw
 %ww=getelementptr i64,ptr %orig,i64 %wo
 %val=load i64,ptr %ww,align 8
 br label %ctbits
ctbits:
 %rem=phi i64 [%val,%ctload],[%left,%ctnext]
 %none=icmp eq i64 %rem,0
 br i1 %none,label %ctwordnext,label %ctgate
ctgate:
 %pos=call i64 @llvm.cttz.i64(i64 %rem,i1 true)
 %base0=shl i64 %tw,6
 %t=add i64 %base0,%pos
 %ck=call i1 @emit(ptr %packet,ptr %cnt,i64 4,i64 %t,i64 %n,i64 0)
 br i1 %ck,label %ctnext,label %fail
ctnext:
 %prev=add i64 %rem,-1
 %left=and i64 %rem,%prev
 br label %ctbits
ctwordnext:
 %tw_next=add i64 %tw,1
 br label %cc
measure:
 %rb=call i64 @rhs(ptr %orig,i64 %i)
 %mo=call i1 @emit(ptr %packet,ptr %cnt,i64 8,i64 %n,i64 0,i64 %rb)
 br i1 %mo,label %resetcheck,label %fail
resetcheck:
 %ro=icmp ne i64 %rb,0
 br i1 %ro,label %reset,label %checknext
reset:
 %rx=call i1 @emit(ptr %packet,ptr %cnt,i64 5,i64 %n,i64 0,i64 0)
 br i1 %rx,label %checknext,label %fail
checknext:
 %in=add i64 %i,1
 br label %checkrow
finish:
 %count=load i64,ptr %cnt,align 8
 %bs=mul i64 %count,32
 %size=add i64 %bs,64
 %width=add i64 %n,1
 store i64 55183137658945,ptr %packet,align 8
 %h1=getelementptr i64,ptr %packet,i64 1
 %h2=getelementptr i64,ptr %packet,i64 2
 %h3=getelementptr i64,ptr %packet,i64 3
 %h4=getelementptr i64,ptr %packet,i64 4
 %h5=getelementptr i64,ptr %packet,i64 5
 %h6=getelementptr i64,ptr %packet,i64 6
 %h7=getelementptr i64,ptr %packet,i64 7
 store i64 2,ptr %h1,align 8
 store i64 %width,ptr %h2,align 8
 store i64 %count,ptr %h3,align 8
 store i64 %size,ptr %h4,align 8
 store i64 1,ptr %h5,align 8
 store i64 0,ptr %h7,align 8
 br label %hash
hash:
 %o=phi i64 [64,%finish],[%on,%hstep]
 %hh=phi i64 [-3750763034362895579,%finish],[%hn,%hstep]
 %he=icmp eq i64 %o,%size
 br i1 %he,label %done,label %hstep
hstep:
 %ptr=getelementptr i8,ptr %packet,i64 %o
 %byte=load i8,ptr %ptr,align 1
 %ex=zext i8 %byte to i64
 %xor=xor i64 %hh,%ex
 %hn=mul i64 %xor,1099511628211
 %on=add i64 %o,1
 br label %hash
done:
 store i64 %hh,ptr %h6,align 8
 ret i64 %size
fail:
 ret i64 0
}
