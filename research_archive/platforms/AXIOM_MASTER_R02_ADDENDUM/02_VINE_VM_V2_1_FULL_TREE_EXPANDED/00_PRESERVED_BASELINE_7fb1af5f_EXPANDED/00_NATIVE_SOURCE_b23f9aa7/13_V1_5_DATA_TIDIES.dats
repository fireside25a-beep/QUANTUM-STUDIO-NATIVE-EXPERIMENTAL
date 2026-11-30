# DATS-M1 framework version 1.5 data-tidy contract
#
# These rules operate on source vectors, not on machine semantics:
# 1. Every rail record has a stable named field order.
# 2. Boolean rails are canonicalized to 0 or 1 before counting.
# 3. Records are ordered by case_id, then world, then lattice.
# 4. Duplicate case/lattice records are rejected.
# 5. Missing required rails are rejected; they are never defaulted to neutral.
# 6. The canonical serialization uses LF line endings and UTF-8 text.
# 7. A tidy dataset preserves the exact one-hot and witness meanings.
#
# Version marker: DATS-M1-FRAMEWORK-1.5
