module dats_m1_cell_tb;
    logic an, az, ap, bn, bz, bp;
    logic arn, arz, arp, brn, brz, brp;
    logic ac, ai, af, au, bc, bi, bf, bu;
    logic on, oz, op, orn, orz, orp, oc, oi, of, ou;
    logic valid, conflict, unresolved;

    dats_m1_cell dut (
        .a_state_negative(an), .a_state_neutral(az), .a_state_positive(ap),
        .b_state_negative(bn), .b_state_neutral(bz), .b_state_positive(bp),
        .a_relation_negative(arn), .a_relation_neutral(arz), .a_relation_positive(arp),
        .b_relation_negative(brn), .b_relation_neutral(brz), .b_relation_positive(brp),
        .a_witness_confirmed(ac), .a_witness_incomplete(ai),
        .a_witness_conflicting(af), .a_witness_unresolved(au),
        .b_witness_confirmed(bc), .b_witness_incomplete(bi),
        .b_witness_conflicting(bf), .b_witness_unresolved(bu),
        .out_state_negative(on), .out_state_neutral(oz), .out_state_positive(op),
        .out_relation_negative(orn), .out_relation_neutral(orz), .out_relation_positive(orp),
        .out_witness_confirmed(oc), .out_witness_incomplete(oi),
        .out_witness_conflicting(of), .out_witness_unresolved(ou),
        .transition_valid(valid), .transition_conflict(conflict),
        .transition_unresolved(unresolved)
    );

    task automatic clear_inputs;
        begin
            an=0; az=0; ap=0; bn=0; bz=0; bp=0;
            arn=0; arz=0; arp=0; brn=0; brz=0; brp=0;
            ac=0; ai=0; af=0; au=0; bc=0; bi=0; bf=0; bu=0;
        end
    endtask

    initial begin
        $dumpfile("dats_m1_cell.vcd");
        $dumpvars(0, dats_m1_cell_tb);
        clear_inputs();

        // Positive state join, neutral relation, confirmed witness.
        ap=1; bz=1; arz=1; brz=1; ac=1; bc=1; #1;
        assert (op && !on && !oz && orz && !orn && !orp && oc && valid && !conflict && !unresolved)
            else $fatal(1, "positive join failed");

        // Opposed relation rails preserve conflict and do not commit.
        clear_inputs();
        an=1; bp=1; arn=1; brp=1; ac=1; bc=1; #1;
        assert (conflict && of && !valid && !unresolved)
            else $fatal(1, "opposed relation conflict failed");

        // Invalid one-of-three input is unresolved, never neutral.
        clear_inputs();
        an=1; az=1; arz=1; brz=1; ac=1; bc=1; #1;
        assert (unresolved && ou && !valid && !oz)
            else $fatal(1, "invalid signal rejection failed");

        clear_inputs();
        an=1; az=1; ap=1; bz=1; arz=1; brz=1; ac=1; bc=1; #1;
        assert (unresolved && ou && !valid && !oz)
            else $fatal(1, "three-rail exact-one rejection failed");

        // Incomplete witness propagates without becoming confirmed.
        clear_inputs();
        az=1; bz=1; arz=1; brz=1; ai=1; bc=1; #1;
        assert (valid && oi && !oc)
            else $fatal(1, "incomplete witness propagation failed");

        $display("DATS-M1 adapter tests passed (5 cases); waveform=dats_m1_cell.vcd");
        $finish;
    end
endmodule
