#!/bin/sh
set -eu
r=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
python - "$r" <<'PY'
from pathlib import Path
import sys
root=Path(sys.argv[1]);core=(root/'native/hidden_shift_bent/packet_executor.anf').read_text()
for i,label in enumerate(['read_done','first_h','first_x','primal_cz','primal_t','primal_ccz','second_x','middle_h','dual_cz','dual_t','dual_ccz','last_h','output_certificate'],1):
    core=core.replace('label '+label+'\n','label '+label+'\naddr 6 stage\nimm 0 '+str(i)+'\nstore 6 0\n')
other=(root/'native/hidden_shift_bent/parse_helpers.anf').read_text()
other=other.replace('label refuse\n','''label refuse
addr 6 dbg
addr 7 stage
load 0 7
store 6 0
imm 3 8
add 6 3
addr 7 op_index
load 0 7
store 6 0
add 6 3
addr 7 op_count
load 0 7
store 6 0
add 6 3
store 6 8
add 6 3
store 6 9
add 6 3
store 6 10
add 6 3
store 6 11
imm 0 1
imm 7 2
addr 6 dbg
imm 2 56
syscall
''')
(root/'build/r4_4/packet_debug.anf').write_text(core+(root/'native/hidden_shift_bent/packet_executor_helpers.anf').read_text()+other+(root/'native/hidden_shift_bent/error_message.anf').read_text()+(root/'native/hidden_shift_bent/packet_executor_storage.anf').read_text()+'label stage\nspace 8\nlabel dbg\nspace 56\n')
PY
"$r/engine/native/selfhost/anf_stage3.x86_64" < "$r/build/r4_4/packet_debug.anf" > "$r/build/r4_4/packet_debug.x86_64"
chmod +x "$r/build/r4_4/packet_debug.x86_64"
"$r/build/r4_4/packet_debug.x86_64" < "$r/build/r4_4/actual_56q.axqp" > /dev/null 2> "$r/build/r4_4/packet_debug.err" || :
od -An -tu8 -w8 -N56 "$r/build/r4_4/packet_debug.err"
