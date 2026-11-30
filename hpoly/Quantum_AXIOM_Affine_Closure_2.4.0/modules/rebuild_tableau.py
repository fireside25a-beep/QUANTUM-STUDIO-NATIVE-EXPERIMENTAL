"""Recreate the native tableau executable using the included original ANF compiler."""
from common import *
import tempfile
def main():
 raw=b''.join((ROOT/'source/tableau'/name).read_bytes() for name in ('01_entry.anf','02_tableau.anf','03_storage.anf'))
 out,t=run_expect([BIN/'anf-compiler'],raw)
 ref=(BIN/'quantum-tableau-optin').read_bytes()
 assert out==ref
 write_json(E/'tableau_rebuild.json',dict(byte_identical=True,sha256=sha(out),bytes=len(out),source_sha256=sha(raw),compiler_sha256=sha((BIN/'anf-compiler').read_bytes())))
 print('Tableau rebuild verified:',sha(out))
if __name__=='__main__':main()
