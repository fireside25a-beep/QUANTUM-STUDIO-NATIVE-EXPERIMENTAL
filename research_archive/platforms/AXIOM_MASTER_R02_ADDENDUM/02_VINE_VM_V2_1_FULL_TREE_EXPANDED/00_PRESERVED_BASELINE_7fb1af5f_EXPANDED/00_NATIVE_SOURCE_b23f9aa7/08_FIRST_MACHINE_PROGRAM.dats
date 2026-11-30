program DATS-M1-P0
  region origin
    CREATE < · | · | + > N0 empty-target
    LOOK   < · | · | + > N0 declared-observation
    CHECK  < · | · | + > N0 conservation-and-history
    SEAL   < · | · | + > N0 confirmed-transition
    SHOW   < · | · | + > N0 projection-witness-preserving
  end

expected
  result one committed DATS-CELL
  state neutral
  relation neutral
  witness confirmed
  history predecessor origin successor committed

program conflict-test
  region same-target
    CREATE < − | · | + > N0 empty-target
    CREATE < + | · | + > N0 empty-target
  end

expected
  result no silent winner
  integrity conflicting
