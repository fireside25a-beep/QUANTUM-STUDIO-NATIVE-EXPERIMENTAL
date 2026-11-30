"""Development-only ANF64 source emitter. Not used by native build or runtime.
The committed .anf files are the canonical compiler implementation.
"""
from pathlib import Path
root=Path(__file__).resolve().parents[3]
p=root/'native/axqir';p.mkdir(parents=True,exist_ok=True)
parts={};out=[]
def a(s):
    for line in s.strip().splitlines():
        if line.startswith('db '):out.extend('db '+v for v in line[3:].split())
        else:out.append(line)
def save(n):
    global out
    (p/n).write_text('\n'.join(out)+'\n');out=[]
def setmem(name,r):a(f'addr 6 {name}\nstore 6 {r}')
def getmem(name,r):a(f'addr 3 {name}\nload {r} 3')
def eq(r,v,label):a(f'imm 3 {v}\ncmp {r} 3\njz {label}')
def limit(r,v):a(f'imm 3 {v}\ncmp {r} 3\nja refuse')
def zero(r):a(f'test {r} {r}\njnz refuse')
a('''# Native AXQIR compatibility compiler, implemented in ANF64.
# stdin semantic IR; stdout complete G11 machine seed or dense QVU1 packet.
# No output until parsing and semantic admission complete.
code
label start
addr 12 input
imm 14 0
label read_loop
imm 0 0
imm 7 0
mov 6 12
add 6 14
imm 2 131073
sub 2 14
syscall
imm 3 -4
cmp 0 3
jz read_loop
test 0 0
jl refuse
jz read_done
add 14 0
imm 3 131072
cmp 14 3
ja refuse
jmp read_loop
label read_done
mov 13 12
add 13 14
call required_token
call lookup
imm 3 100
cmp 0 3
jnz refuse
call unsigned_number
imm 3 1
cmp 0 3
jnz refuse
call required_token
call lookup
imm 3 101
cmp 0 3
jz header_machine
imm 3 102
cmp 0 3
jnz refuse
imm 0 2
jmp header_target
label header_machine
imm 0 1
label header_target''')
setmem('target',0)
a('call unsigned_number');setmem('width',0)
a('call unsigned_number');setmem('aux',0)
a('call unsigned_number');setmem('seedtag',0)
getmem('target',0);eq(0,1,'machine_header')
getmem('width',0);a('test 0 0\njz refuse');limit(0,20)
getmem('aux',0);a('test 0 0\njz refuse');limit(0,32)
a('jmp parse_start\nlabel machine_header')
getmem('width',0);a('imm 3 32\ncmp 0 3\njnz refuse')
getmem('aux',0);a('test 0 0\njz refuse');limit(0,1024)
getmem('seedtag',0);zero(0)
a('''label parse_start
imm 14 0
label parse_record
call required_token
call lookup
imm 3 103
cmp 0 3
jz parse_end
imm 3 255
cmp 0 3
jz refuse
mov 8 0
imm 3 4096
cmp 14 3
jae refuse
call unsigned_number
mov 9 0
call unsigned_number
mov 10 0
call signed_number
mov 11 0
addr 15 records
mov 0 14
shl 0 5
add 15 0
store 15 8
imm 3 8
add 15 3
store 15 9
add 15 3
store 15 10
add 15 3
store 15 11
inc 14
jmp parse_record
label parse_end
test 14 14
jz refuse''')
setmem('count',14)
a('call next_token\ntest 0 0\njnz refuse')
getmem('target',0);eq(0,1,'machine_count');a('jmp validate_start\nlabel machine_count');limit(14,1024)
a('''label validate_start
imm 14 0
addr 15 records
label validate_loop
load 8 15
mov 6 15
imm 3 8
add 6 3
load 9 6
add 6 3
load 10 6
add 6 3
load 11 6''')
getmem('target',0);eq(0,1,'validate_machine');a('jmp validate_dense')
a('''label admitted
inc 14
imm 3 32
add 15 3''')
getmem('count',0);a('cmp 14 0\njb validate_loop')
getmem('target',0);eq(0,1,'lower_machine');a('jmp lower_dense')
save('parse.anf')
a('''# Tokenization and checked integers. R12/R13 cursor/end remain bounded.
label required_token
call next_token
test 0 0
jz refuse
ret
label next_token
imm 1 0
addr 7 token
label skip_space
cmp 12 13
jae token_empty
load8 0 12''')
for ch in (9,10,13,32):eq(0,ch,'skip_one')
eq(0,35,'skip_comment');a('jmp token_loop\nlabel skip_one\ninc 12\njmp skip_space\nlabel skip_comment\ninc 12\ncmp 12 13\njae token_empty\nload8 0 12');eq(0,10,'skip_one');a('jmp skip_comment')
a('''label token_loop
cmp 12 13
jae token_end
load8 0 12''')
for ch in (9,10,13,32):eq(0,ch,'token_end')
a('''imm 3 33
cmp 0 3
jb refuse
imm 3 126
cmp 0 3
ja refuse
imm 3 63
cmp 1 3
jae refuse
store8 7 0
inc 7
inc 1
inc 12
jmp token_loop
label token_end
imm 0 0
store8 7 0
mov 0 1
ret
label token_empty
imm 0 0
store8 7 0
ret
# Exact keyword comparison, never a collision-prone hash dispatch.
label lookup
addr 7 names
label lookup_entry
load8 0 7
test 0 0
jz refuse
addr 6 token
mov 2 7
label compare_name
load8 0 6
load8 1 2
cmp 0 1
jnz lookup_next
test 0 0
jz lookup_match
inc 6
inc 2
jmp compare_name
label lookup_next
imm 3 32
add 7 3
jmp lookup_entry
label lookup_match
imm 3 16
add 7 3
addr 6 target
load 0 6
imm 3 2
cmp 0 3
jnz lookup_value
imm 3 8
add 7 3
label lookup_value
load 0 7
ret
label unsigned_number
call required_token
addr 6 token
load8 0 6
imm 3 45
cmp 0 3
jz refuse
imm 7 0
jmp digits_begin
label signed_number
call required_token
addr 6 token
imm 7 2
load8 0 6
imm 3 45
cmp 0 3
jnz digits_begin
imm 7 1
inc 6
label digits_begin
imm 0 0
load8 1 6
test 1 1
jz refuse
label digit_loop
load8 1 6
test 1 1
jz number_done
imm 3 48
cmp 1 3
jb refuse
sub 1 3
imm 3 9
cmp 1 3
ja refuse
imm 3 1844674407370955161
cmp 0 3
ja refuse
jb digit_accumulate
imm 3 5
cmp 1 3
ja refuse
label digit_accumulate
imm 3 10
mul 0 3
add 0 1
inc 6
jmp digit_loop
label number_done
test 7 7
jz number_return
imm 3 2
cmp 7 3
jz signed_positive
imm 3 65535
cmp 0 3
ja refuse
neg 0
jmp number_return
label signed_positive
imm 3 9223372036854775807
cmp 0 3
ja refuse
label number_return
ret
label refuse
imm 0 1
imm 7 2
addr 6 error_text
imm 2 29
syscall
imm 0 60
imm 7 65
syscall
label write_output
# R6 bytes, R2 length. Retry short writes and EINTR.
mov 12 6
mov 13 2
label write_loop
imm 0 1
imm 7 1
mov 6 12
mov 2 13
syscall
imm 3 -4
cmp 0 3
jz write_loop
test 0 0
jle refuse
add 12 0
sub 13 0
jnz write_loop
imm 0 60
imm 7 0
syscall
# FNV1a64 over R6/R2, result R0. Artifact identity, not authentication.
label hash_bytes
imm 0 14695981039346656037
imm 3 1099511628211
label hash_loop
test 2 2
jz hash_done
load8 1 6
xor 0 1
mul 0 3
inc 6
dec 2
jmp hash_loop
label hash_done
ret''')
save('support.anf')
a('label validate_machine')
for op in (0,8,17):eq(8,op,'zero_operands')
eq(8,16,'machine_call')
limit(8,9);limit(9,31);zero(11);eq(8,4,'machine_cx');zero(10);a('jmp admitted\nlabel machine_cx');limit(10,31);a('cmp 9 10\njz refuse\njmp admitted\nlabel machine_call\ntest 9 9\njz refuse');limit(9,255);a('test 11 11\njz refuse');getmem('count',0);a('cmp 10 0\njae refuse\nmov 1 10\nadd 1 11\njb refuse\ncmp 1 0\nja refuse\njmp admitted')
a('label validate_dense');eq(8,16,'zero_operands')
a('imm 3 1\ncmp 8 3\njb refuse');limit(8,15)
getmem('width',0);a('cmp 9 0\njae refuse')
for op in (9,10):eq(8,op,'dense_two')
eq(8,11,'dense_measure')
for op in (13,14):eq(8,op,'dense_if')
eq(8,15,'dense_rz');zero(10);zero(11);a('jmp admitted\nlabel dense_two');zero(11);getmem('width',0);a('cmp 10 0\njae refuse\ncmp 9 10\njz refuse\njmp admitted\nlabel dense_measure');zero(11);a('jmp dense_cbit\nlabel dense_if\nimm 3 1\ncmp 11 3\njb refuse');limit(11,8);a('label dense_cbit');getmem('aux',0);a('cmp 10 0\njae refuse\njmp admitted\nlabel dense_rz');zero(10);a('imm 3 -65535\ncmp 11 3\njl refuse\nimm 3 65535\ncmp 11 3\njg refuse\njmp admitted\nlabel zero_operands');zero(9);zero(10);zero(11);a('jmp admitted')
a('''label lower_machine
addr 7 output
imm 0 13846482089236545
store 7 0
imm 3 8
add 7 3
imm 0 1
store 7 0
add 7 3
imm 0 32
store 7 0
add 7 3''')
getmem('count',0);a('store 7 0\nimm 3 8\nadd 7 3');getmem('aux',0);a('store 7 0')
a('''# Canonical |0> tableau, destabilizer X_i then stabilizer Z_i.
addr 7 output
imm 3 1088
add 7 3
imm 1 1
imm 2 32
label initial_rows
store 7 1
mov 6 7
imm 3 776
add 6 3
store 6 1
shl 1 1
imm 3 24
add 7 3
dec 2
jnz initial_rows
addr 6 records
addr 7 output
imm 3 4160
add 7 3''')
getmem('count',2);a('shl 2 5\nlabel copy_records\nload8 0 6\nstore8 7 0\ninc 6\ninc 7\ndec 2\njnz copy_records\naddr 6 output\nimm 3 64\nadd 6 3');getmem('count',2);a('shl 2 5\nimm 3 4096\nadd 2 3\ncall hash_bytes\naddr 7 output\nimm 3 40\nadd 7 3\nstore 7 0');getmem('count',2);a('shl 2 5\nimm 3 4160\nadd 2 3\naddr 6 output\njmp write_output')
save('machine.anf')
a('''label lower_dense
addr 7 output
imm 0 827676241
store 7 0
imm 3 4
add 7 3
imm 0 1
store 7 0
add 7 3''')
for name in ('width','aux','count'):
    getmem(name,0);a('store 7 0\nimm 3 4\nadd 7 3')
a('imm 0 1\nstore 7 0\nimm 3 4\nadd 7 3');getmem('seedtag',0);a('store 7 0')
a('''addr 15 records
addr 7 output
imm 3 48
add 7 3
imm 14 0
label dense_emit_loop
load 8 15
mov 6 15
imm 3 8
add 6 3
load 9 6
add 6 3
load 10 6
add 6 3
load 11 6
store8 7 8
inc 7
store8 7 9
inc 7''')
for op in (9,10):eq(8,op,'emit_pair')
a('inc 7')
for op in (11,13,14):eq(8,op,'emit_cbit')
a('jmp emit_tail\nlabel emit_pair\nstore8 7 10\ninc 7\njmp emit_tail\nlabel emit_cbit\nstore8 7 10\nlabel emit_tail\ninc 7\nstore 7 11\nimm 3 4\nadd 7 3\nimm 0 0\nstore 7 0\nimm 3 8\nadd 7 3\nimm 3 32\nadd 15 3\ninc 14')
getmem('count',0);a('cmp 14 0\njb dense_emit_loop\naddr 6 output\nimm 3 48\nadd 6 3');getmem('count',2);a('shl 2 4\ncall hash_bytes\naddr 7 output\nimm 3 32\nadd 7 3\nstore 7 0');getmem('count',2);a('shl 2 4\nimm 3 48\nadd 2 3\naddr 6 output\njmp write_output')
save('dense.anf')
a('label error_text');a('db '+' '.join(map(str,b'AXQIR: refused invalid input\n')))
a('label names')
ops=[('AXQIR',100,100),('MACHINE',101,101),('DENSE',102,102),('END',103,103),('HALT',0,255),('H',1,1),('S',2,5),('SDG',3,6),('CX',4,9),('X',5,2),('Y',6,3),('Z',7,4),('ENTROPY',8,255),('EPHASE',9,255),('CALL',16,255),('RETURN',17,255),('T',255,7),('TDG',255,8),('CZ',255,10),('MEASURE',255,11),('RESET',255,12),('IF1',255,13),('IF0',255,14),('RZ8',255,15),('BARRIER',255,16)]
for n,m,d in ops:a('db '+' '.join(map(str,n.encode()+bytes(16-len(n))))+f'\ndq {m}\ndq {d}')
a('db 0\nbss')
for n,s in [('target',8),('width',8),('aux',8),('seedtag',8),('count',8),('token',64),('input',131073),('records',131072),('output',135232)]:a(f'label {n}\nspace {s}')
save('data.anf')
print('Wrote canonical native ANF64 compiler source:',[(x.name,len(x.read_text().splitlines())) for x in p.glob('*.anf')])
