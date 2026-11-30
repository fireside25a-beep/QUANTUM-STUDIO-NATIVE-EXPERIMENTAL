; Platform-independent machine IR. Freestanding object, no libc/OS imports.
; Four little-endian 64-bit descriptor words: kind, width, policy, features.
; Return backend 0 for refusal, 1 QFabric exact, 2 tableau, 3 QVU Q30,
; 4 FFT IQFT, 5 family-qualified hidden shift, 6 cellular repair, 7 gate IQFT.
define i64 @qax_misa_route(i64 %kind, i64 %n, i64 %policy, i64 %features) nounwind {
entry:
  %nonzero = icmp uge i64 %n, 1
  br i1 %nonzero, label %dispatch, label %refuse
dispatch:
  switch i64 %kind, label %refuse [i64 1, label %gates
    i64 2, label %iqft
    i64 3, label %hidden
    i64 4, label %cell]
gates:
  %fok = icmp ule i64 %features, 1
  br i1 %fok, label %gpolicy, label %refuse
gpolicy:
  switch i64 %policy, label %refuse [i64 0, label %exact
    i64 1, label %tableau
    i64 2, label %dense]
exact:
  %e = icmp ule i64 %n, 8
  %er = select i1 %e, i64 1, i64 0
  ret i64 %er
tableau:
  %tn = icmp ule i64 %n, 3072
  %tf = icmp eq i64 %features, 0
  %t = and i1 %tn, %tf
  %tr = select i1 %t, i64 2, i64 0
  ret i64 %tr
dense:
  %d = icmp ule i64 %n, 20
  %dr = select i1 %d, i64 3, i64 0
  ret i64 %dr
iqft:
  %in = icmp ule i64 %n, 20
  %ip = icmp eq i64 %policy, 2
  %if = icmp eq i64 %features, 0
  %ia = and i1 %in, %ip
  %ib = and i1 %ia, %if
  br i1 %ib, label %iqftselect, label %refuse
iqftselect:
  %large = icmp uge i64 %n, 20
  %ir = select i1 %large, i64 4, i64 7
  ret i64 %ir
hidden:
  %hmin = icmp uge i64 %n, 4
  %hmax = icmp ule i64 %n, 56
  %hlo = and i64 %n, 1
  %he = icmp eq i64 %hlo, 0
  %hp = icmp eq i64 %policy, 3
  %hf = icmp eq i64 %features, 2
  %h1 = and i1 %hmin, %hmax
  %h2 = and i1 %he, %hp
  %h3 = and i1 %h1, %h2
  %h4 = and i1 %h3, %hf
  %hr = select i1 %h4, i64 5, i64 0
  ret i64 %hr
cell:
  %cn = icmp eq i64 %n, 3072
  %cp = icmp eq i64 %policy, 1
  %cf = icmp eq i64 %features, 0
  %c1 = and i1 %cn, %cp
  %c2 = and i1 %c1, %cf
  %cr = select i1 %c2, i64 6, i64 0
  ret i64 %cr
refuse:
  ret i64 0
}
; Involutive GF(2) cellular update, callable in freestanding machine mode.
define i64 @qax_cell_xor(i64 %state, i64 %neighbor, i64 %mask) nounwind {
  %a = and i64 %neighbor, %mask
  %b = xor i64 %state, %a
  ret i64 %b
}
; Decode actual syndrome using the caller-provided geometry (2048 entries).
; No solution -> UINT64_MAX. Ties use the lowest physical site.
define i64 @qax_misa_decode(ptr %table, i64 %pair) nounwind {
entry:
  br label %loop
loop:
  %i = phi i64 [0, %entry], [%next, %advance]
  %p = getelementptr i64, ptr %table, i64 %i
  %val = load i64, ptr %p, align 8
  %eq = icmp eq i64 %val, %pair
  br i1 %eq, label %found, label %advance
advance:
  %next = add i64 %i, 1
  %end = icmp eq i64 %next, 2048
  br i1 %end, label %missing, label %loop
found:
  ret i64 %i
missing:
  ret i64 -1
}
; QFCP payload CRC16/CCITT-FALSE. Caller supplies safe byte range.
define i64 @qax_crc16(ptr %buf, i64 %len) nounwind {
entry:
  %empty = icmp eq i64 %len, 0
  br i1 %empty, label %done_empty, label %bytes
done_empty:
  ret i64 65535
bytes:
  %i = phi i64 [0,%entry],[%inext,%after]
  %crc = phi i32 [65535,%entry],[%cnext,%after]
  %p = getelementptr i8, ptr %buf, i64 %i
  %b = load i8, ptr %p, align 1
  %bx = zext i8 %b to i32
  %shift = shl i32 %bx,8
  %c0 = xor i32 %crc,%shift
  br label %bits
bits:
  %j = phi i32 [0,%bytes],[%jn,%bits]
  %v = phi i32 [%c0,%bytes],[%vn,%bits]
  %high = and i32 %v,32768
  %set = icmp ne i32 %high,0
  %poly = select i1 %set,i32 4129,i32 0
  %vs = shl i32 %v,1
  %vx = xor i32 %vs,%poly
  %vn = and i32 %vx,65535
  %jn = add i32 %j,1
  %be = icmp eq i32 %jn,8
  br i1 %be,label %after,label %bits
after:
  %cnext = phi i32 [%vn,%bits]
  %inext = add i64 %i,1
  %done = icmp eq i64 %inext,%len
  br i1 %done,label %return,label %bytes
return:
  %z = zext i32 %cnext to i64
  ret i64 %z
}
