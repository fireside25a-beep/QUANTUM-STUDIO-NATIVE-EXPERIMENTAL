; Packed GF(2) RREF. Native LLVM route is optional, not primary.
define internal i1 @bit(ptr %rows, i64 %stride, i64 %r, i64 %c) alwaysinline {
 %off = mul i64 %r, %stride
 %w = lshr i64 %c, 6
 %i = add i64 %off, %w
 %p = getelementptr i64, ptr %rows, i64 %i
 %x = load i64, ptr %p, align 8
 %sh = and i64 %c, 63
 %v = lshr i64 %x, %sh
 %b = trunc i64 %v to i1
 ret i1 %b
}
define internal void @rowop(ptr %rows,i64 %stride,i64 %a,i64 %b,i1 %swap) {
entry:
 %ao=mul i64 %a,%stride
 %bo=mul i64 %b,%stride
 br label %loop
loop:
 %i=phi i64 [0,%entry],[%j,%next]
 %ai=add i64 %ao,%i
 %bi=add i64 %bo,%i
 %ap=getelementptr i64,ptr %rows,i64 %ai
 %bp=getelementptr i64,ptr %rows,i64 %bi
 %x=load i64,ptr %ap,align 8
 %y=load i64,ptr %bp,align 8
 br i1 %swap,label %doswap,label %doxor
doswap:
 store i64 %y,ptr %ap,align 8
 store i64 %x,ptr %bp,align 8
 br label %next
doxor:
 %z=xor i64 %x,%y
 store i64 %z,ptr %ap,align 8
 br label %next
next:
 %j=add i64 %i,1
 %done=icmp eq i64 %j,%stride
 br i1 %done,label %end,label %loop
end:
 ret void
}
define i64 @qax_dynamic_rref(ptr %rows,i64 %n,i64 %m,i64 %stride,ptr %pivots,ptr %meta) nounwind {
entry:
 %ov=icmp ugt i64 %n,18446744073709551552
 %nc=add i64 %n,63
 %limbs=lshr i64 %nc,6
 %want=add i64 %limbs,1
 %strideok=icmp eq i64 %stride,%want
 br i1 %ov,label %bad,label %checkstride
checkstride:
 br i1 %strideok,label %validate,label %bad
validate:
 %r=phi i64 [0,%checkstride],[%rn,%vnext]
 %vdone=icmp eq i64 %r,%m
 br i1 %vdone,label %col,label %vrhs
vrhs:
 %r0=mul i64 %r,%stride
 %ri=add i64 %r0,%limbs
 %rp=getelementptr i64,ptr %rows,i64 %ri
 %rv=load i64,ptr %rp,align 8
 %rhsok=icmp ule i64 %rv,1
 br i1 %rhsok,label %padding,label %bad
padding:
 %nb=and i64 %n,63
 %haspartial=icmp ne i64 %nb,0
 br i1 %haspartial,label %padtest,label %vnext
padtest:
 %last=sub i64 %limbs,1
 %pi=add i64 %r0,%last
 %pp=getelementptr i64,ptr %rows,i64 %pi
 %pv=load i64,ptr %pp,align 8
 %upper=lshr i64 %pv,%nb
 %padok=icmp eq i64 %upper,0
 br i1 %padok,label %vnext,label %bad
vnext:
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
 %hit=call i1 @bit(ptr %rows,i64 %stride,i64 %i,i64 %j)
 br i1 %hit,label %pivot,label %searchnext
searchnext:
 %in=add i64 %i,1
 br label %search
missing:
 br label %advance
pivot:
 call void @rowop(ptr %rows,i64 %stride,i64 %k,i64 %i,i1 true)
 %piv=getelementptr i64,ptr %pivots,i64 %k
 store i64 %j,ptr %piv,align 8
 br label %elim
elim:
 %e=phi i64 [0,%pivot],[%en,%elimnext]
 %ee=icmp eq i64 %e,%m
 br i1 %ee,label %pdone,label %exclude
exclude:
 %self=icmp eq i64 %e,%k
 br i1 %self,label %elimnext,label %ebit
ebit:
 %nz=call i1 @bit(ptr %rows,i64 %stride,i64 %e,i64 %j)
 br i1 %nz,label %exor,label %elimnext
exor:
 call void @rowop(ptr %rows,i64 %stride,i64 %e,i64 %k,i1 false)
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
 %co=mul i64 %t,%stride
 %ci=add i64 %co,%limbs
 %cp=getelementptr i64,ptr %rows,i64 %ci
 %cr=load i64,ptr %cp,align 8
 %cz=icmp eq i64 %cr,0
 br i1 %cz,label %contrnext,label %unsat
contrnext:
 %tn=add i64 %t,1
 br label %contr
unsat:
 br label %finish
success:
 br label %finish
finish:
 %consistent=phi i64 [0,%unsat],[1,%success]
 store i64 %k,ptr %meta,align 8
 %mp=getelementptr i64,ptr %meta,i64 1
 store i64 %consistent,ptr %mp,align 8
 ret i64 0
bad:
 ret i64 65
}
