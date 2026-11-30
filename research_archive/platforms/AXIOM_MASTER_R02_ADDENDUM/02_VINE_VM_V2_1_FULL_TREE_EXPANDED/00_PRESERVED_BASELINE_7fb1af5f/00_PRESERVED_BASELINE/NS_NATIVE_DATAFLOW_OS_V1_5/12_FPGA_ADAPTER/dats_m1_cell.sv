// DATS-M1 physical adapter.
// SystemVerilog is used only as a carrier-level realization of DATS semantics.
// It does not define DATS objects, identity, or algebra.

module dats_m1_cell (
    input  logic a_state_negative,
    input  logic a_state_neutral,
    input  logic a_state_positive,
    input  logic b_state_negative,
    input  logic b_state_neutral,
    input  logic b_state_positive,
    input  logic a_relation_negative,
    input  logic a_relation_neutral,
    input  logic a_relation_positive,
    input  logic b_relation_negative,
    input  logic b_relation_neutral,
    input  logic b_relation_positive,
    input  logic a_witness_confirmed,
    input  logic a_witness_incomplete,
    input  logic a_witness_conflicting,
    input  logic a_witness_unresolved,
    input  logic b_witness_confirmed,
    input  logic b_witness_incomplete,
    input  logic b_witness_conflicting,
    input  logic b_witness_unresolved,
    output logic out_state_negative,
    output logic out_state_neutral,
    output logic out_state_positive,
    output logic out_relation_negative,
    output logic out_relation_neutral,
    output logic out_relation_positive,
    output logic out_witness_confirmed,
    output logic out_witness_incomplete,
    output logic out_witness_conflicting,
    output logic out_witness_unresolved,
    output logic transition_valid,
    output logic transition_conflict,
    output logic transition_unresolved
);

    logic a_state_valid;
    logic b_state_valid;
    logic a_relation_valid;
    logic b_relation_valid;
    logic a_witness_valid;
    logic b_witness_valid;
    logic [1:0] a_state_count, b_state_count;
    logic [1:0] a_relation_count, b_relation_count;
    logic [2:0] a_witness_count, b_witness_count;

    always_comb begin
        a_state_count = {1'b0,a_state_negative}+{1'b0,a_state_neutral}+{1'b0,a_state_positive};
        b_state_count = {1'b0,b_state_negative}+{1'b0,b_state_neutral}+{1'b0,b_state_positive};
        a_relation_count = {1'b0,a_relation_negative}+{1'b0,a_relation_neutral}+{1'b0,a_relation_positive};
        b_relation_count = {1'b0,b_relation_negative}+{1'b0,b_relation_neutral}+{1'b0,b_relation_positive};
        a_witness_count = {2'b0,a_witness_confirmed}+{2'b0,a_witness_incomplete}+
                          {2'b0,a_witness_conflicting}+{2'b0,a_witness_unresolved};
        b_witness_count = {2'b0,b_witness_confirmed}+{2'b0,b_witness_incomplete}+
                          {2'b0,b_witness_conflicting}+{2'b0,b_witness_unresolved};
        a_state_valid = a_state_count == 2'd1;
        b_state_valid = b_state_count == 2'd1;
        a_relation_valid = a_relation_count == 2'd1;
        b_relation_valid = b_relation_count == 2'd1;
        a_witness_valid = a_witness_count == 3'd1;
        b_witness_valid = b_witness_count == 3'd1;

        out_state_negative = 1'b0;
        out_state_neutral = 1'b0;
        out_state_positive = 1'b0;
        out_relation_negative = 1'b0;
        out_relation_neutral = 1'b0;
        out_relation_positive = 1'b0;
        out_witness_confirmed = 1'b0;
        out_witness_incomplete = 1'b0;
        out_witness_conflicting = 1'b0;
        out_witness_unresolved = 1'b0;
        transition_valid = 1'b0;
        transition_conflict = 1'b0;
        transition_unresolved = 1'b0;

        if (!a_state_valid || !b_state_valid ||
            !a_relation_valid || !b_relation_valid ||
            !a_witness_valid || !b_witness_valid) begin
            transition_unresolved = 1'b1;
            out_witness_unresolved = 1'b1;
        end else begin
            // Value join: positive dominates neutral, neutral dominates negative.
            if (a_state_positive || b_state_positive)
                out_state_positive = 1'b1;
            else if (a_state_neutral || b_state_neutral)
                out_state_neutral = 1'b1;
            else
                out_state_negative = 1'b1;

            // Relation composition: opposed directed rails are a conflict.
            if ((a_relation_negative && b_relation_positive) ||
                (a_relation_positive && b_relation_negative)) begin
                transition_conflict = 1'b1;
                out_witness_conflicting = 1'b1;
            end else begin
                if (a_relation_positive || b_relation_positive)
                    out_relation_positive = 1'b1;
                else if (a_relation_neutral || b_relation_neutral)
                    out_relation_neutral = 1'b1;
                else
                    out_relation_negative = 1'b1;

                if (a_witness_unresolved || b_witness_unresolved)
                    out_witness_unresolved = 1'b1;
                else if (a_witness_conflicting || b_witness_conflicting)
                    out_witness_conflicting = 1'b1;
                else if (a_witness_incomplete || b_witness_incomplete)
                    out_witness_incomplete = 1'b1;
                else
                    out_witness_confirmed = 1'b1;

                transition_valid = 1'b1;
            end
        end
    end
endmodule
