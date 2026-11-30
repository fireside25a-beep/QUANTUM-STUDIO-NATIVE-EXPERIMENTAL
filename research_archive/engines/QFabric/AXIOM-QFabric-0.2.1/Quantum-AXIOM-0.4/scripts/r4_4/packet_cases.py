#!/usr/bin/env python3
"""Test-only packet corruption and FNV updates. Does NOT execute or simulate quantum logic.
Production emission, parsing, theorem execution and answers are ANF64 ELF only.
"""
import struct
import sys
from pathlib import Path

src = Path(sys.argv[1])
out = Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
data = src.read_bytes()
magic,version,n,count,total,query,hashed,reserved=struct.unpack_from('<8Q',data)
assert magic == 56282598955073 and version == 3 and len(data)==total
assert total==64+32*count+8 and query==1

def finish(name,buf):
    hash_value=14695981039346656037
    for b in buf[64:]:
        hash_value=((hash_value ^ b)*1099511628211) & ((1<<64)-1)
    struct.pack_into('<Q',buf,48,hash_value)
    (out/name).write_bytes(buf)

def op(i):return struct.unpack_from('<4Q',data,64+32*i)
def pick(code, reverse=False):
    indices=[i for i in range(count) if op(i)[0]==code]
    assert indices,code
    return indices[-1] if reverse else indices[0]

buf=bytearray(data)
target_offset=64+32*count
old_target=struct.unpack_from('<Q',buf,target_offset)[0]
struct.pack_into('<Q',buf,target_offset, old_target ^ 1)
finish('query_other.axqp',buf)

cases=[('first_h_changed.axqp',pick(1),0,5),('tdg_to_t.axqp',pick(9),0,8),('t_to_s.axqp',pick(8),0,2),('final_h_to_x.axqp',pick(1,True),0,5)]
for name,k,word,value in cases:
    buf=bytearray(data)
    struct.pack_into('<Q',buf,64+32*k+8*word,value)
    finish(name,buf)

k=pick(12,True)
buf=bytearray(data)
struct.pack_into('<Q',buf,64+32*k+24,op(k)[1])
finish('ccz_duplicate_operand.axqp',buf)

# A valid-checksum, reordered pair of H gates destroys canonical registration.
buf=bytearray(data)
a,b=64,96
buf[a:a+32],buf[b:b+32]=bytes(buf[b:b+32]),bytes(buf[a:a+32])
finish('reordered_h.axqp',buf)

# Mis-encoded dual CZ relation, with all checksum bytes otherwise valid.
k=pick(10,True)
buf=bytearray(data)
q0=op(k)[1]
struct.pack_into('<Q',buf,64+32*k+16,q0)
finish('dual_cz_operand.axqp',buf)

# A trailing valid gate fails the qualified-family grammar even with updated count.
buf=bytearray(data)
gate=struct.pack('<4Q',1,0,0,0)
buf[target_offset:target_offset]=gate
struct.pack_into('<Q',buf,24,count+1)
struct.pack_into('<Q',buf,32,total+32)
finish('trailing_gate.axqp',buf)

# Correct checksum, semantically invalid width / disallowed header flags.
buf=bytearray(data)
struct.pack_into('<Q',buf,56,1)
finish('reserved_header.axqp',buf)
buf=bytearray(data)
struct.pack_into('<Q',buf,16,55)
finish('odd_width.axqp',buf)

# One independently meaningful alternative target query; expected coefficient 0.
print(f'generated 11 packet cases for n={n} records={count} original_target={old_target}')
