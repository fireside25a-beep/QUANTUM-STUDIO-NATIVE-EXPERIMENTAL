// Boolean computational-basis adapter, not a physical quantum gate.
module axiom_clause_flag (
    input logic x0, x1, x2,
    input logic positive0, positive1, positive2,
    input logic flag_in,
    output logic violation,
    output logic flag_after_compute,
    output logic flag_after_uncompute
);
always_comb begin
    violation = !(x0 == positive0) && !(x1 == positive1) && !(x2 == positive2);
    flag_after_compute = flag_in ^ violation;
    flag_after_uncompute = flag_after_compute ^ violation;
end
endmodule
