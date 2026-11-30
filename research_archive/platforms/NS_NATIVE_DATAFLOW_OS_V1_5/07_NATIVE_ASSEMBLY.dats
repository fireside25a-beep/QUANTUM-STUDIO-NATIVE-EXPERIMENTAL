assembly DATS-ASSEMBLY-1
  source-unit consists-of action-crystals
  source-unit terminates-with witness

syntax
  crystal := < state | relation | witness >
  action  := action-name crystal-neighbourhood proof
  region  := begin actions end

instruction CREATE  FORM
instruction CONNECT LINK
instruction LOOK    OBSERVE
instruction COMBINE JOIN
instruction MOVE    PROPAGATE
instruction DIVIDE  SPLIT
instruction UNIFY   MERGE
instruction ORDER   SURR-COMPARE
instruction CHECK   VERIFY
instruction SAVE    SNAPSHOT
instruction SHOW    RENDER
instruction FAIL    REJECT
instruction AGAIN   RECURSE
instruction SEAL    COMMIT

assembly-rule
  source glyphs form DATS objects directly
  no numeric address field exists
  no positional instruction width exists
  no implicit fall-through exists
  every reference is an incidence relation
