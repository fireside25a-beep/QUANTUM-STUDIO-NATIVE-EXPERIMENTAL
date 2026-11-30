use veripb_formula::prelude::*;

#[test]
fn create_lit() {
    let var = 0;
    let lit = Lit::from_var(var, false);

    assert_eq!(lit.get_var(), 0);
    assert!(!lit.is_negated());
}

#[test]
fn create_lit_negated() {
    let var = 0;
    let lit_not = Lit::from_var(var, true);

    assert_eq!(lit_not.get_var(), 0);
    assert!(lit_not.is_negated());
}

#[test]
fn hundred_thousand_lits() {
    for var in 0..100_000 {
        let lit = Lit::from_var(var, false);

        assert_eq!(lit.get_var(), var);
        assert!(!lit.is_negated());
    }
}

#[test]
fn negation() {
    let var = 0;
    let mut lit = Lit::from_var(var, false);

    assert_eq!(lit.get_var(), 0);
    assert!(!lit.is_negated());

    lit.negate();
    assert_eq!(lit.get_var(), 0);
    assert!(lit.is_negated());

    lit.negate();
    assert_eq!(lit.get_var(), 0);
    assert!(!lit.is_negated());
}

#[test]
fn one_var_multiple_lit() {
    let var = 0;
    let lit = Lit::from_var(var, false);
    let lit_not = Lit::from_var(var, true);

    assert_eq!(lit.get_var(), 0);
    assert!(!lit.is_negated());
    assert_eq!(lit_not.get_var(), 0);
    assert!(lit_not.is_negated());
}

#[test]
fn create_lit_from_var_set() {
    let mut var_name_manager = VarNameManager::default();
    let lit = Lit::from_var(var_name_manager.add_by_name("x1"), false);

    assert_eq!(lit.get_var(), 0);
    assert!(!lit.is_negated());
}

// This test assumes properties about the internal structure of the literal data type.
#[test]
fn check_internal_data_var_idx() {
    let lit = Lit::from_var(42, false);

    assert_eq!(lit.get_lit_data() / 2, 42);
}

// This test assumes properties about the internal structure of the literal data type.
#[test]
fn check_internal_data_negated() {
    let lit = Lit::from_var(42, true);

    assert_eq!(lit.get_lit_data() % 2, 1);
}

// This test assumes properties about the internal structure of the literal data type.
#[test]
fn check_internal_data_negate_function() {
    let mut lit = Lit::from_var(42, false);

    assert_eq!(lit.get_lit_data() % 2, 0);

    lit.negate();

    assert_eq!(lit.get_lit_data() % 2, 1);
}
