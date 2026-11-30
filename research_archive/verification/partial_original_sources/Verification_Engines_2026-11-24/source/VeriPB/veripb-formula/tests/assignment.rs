use veripb_formula::prelude::*;

const SIZE: usize = 42;
const BIG_SIZE: usize = 420;
const VAR: VarIdx = 12;

#[test]
fn empty() {
    let assign: Assignment<BooleanVar> = Assignment::default();

    assert_eq!(assign.len(), 0);
}

#[test]
fn init_with_size() {
    let assign: Assignment<BooleanVar> = Assignment::with_size(SIZE);

    assert_eq!(assign.len(), SIZE);
}

#[test]
fn increase_size() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(SIZE);
    assign.resize(BIG_SIZE);

    assert_eq!(assign.len(), BIG_SIZE);
}

#[test]
fn reduce_size() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(BIG_SIZE);
    assign.resize(SIZE);

    assert_eq!(assign.len(), SIZE);
}

#[test]
fn set_get_by_var() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(SIZE);
    assert_eq!(assign.get_value(VAR), BoolValue::Unassigned);

    assign.set_value(VAR, BoolValue::Assigned(false));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(false));

    assign.set_value(VAR, BoolValue::Assigned(true));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(true));
}

#[test]
fn set_get_by_lit() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(BIG_SIZE);
    let lit = Lit::from_var(VAR, false);
    assert_eq!(assign.get_lit_value(lit), BoolValue::Unassigned);

    assign.set_lit_value(lit, BoolValue::Assigned(false));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(false));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(false));

    assign.set_lit_value(lit, BoolValue::Assigned(true));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(true));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(true));
}

#[test]
fn set_get_by_negated_lit() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(BIG_SIZE);
    let lit = Lit::from_var(VAR, true);
    assert_eq!(assign.get_lit_value(lit), BoolValue::Unassigned);

    assign.set_lit_value(lit, BoolValue::Assigned(false));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(false));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(true));

    assign.set_lit_value(lit, BoolValue::Assigned(true));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(true));
    assert_eq!(assign.get_value(VAR), BoolValue::Assigned(false));
}

#[test]
fn set_by_var_get_by_lit() {
    let mut assign: Assignment<BooleanVar> = Assignment::with_size(BIG_SIZE);
    let lit = Lit::from_var(VAR, true);

    assign.set_value(VAR, BoolValue::Assigned(false));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(true));

    assign.set_value(VAR, BoolValue::Assigned(true));
    assert_eq!(assign.get_lit_value(lit), BoolValue::Assigned(false));
}
