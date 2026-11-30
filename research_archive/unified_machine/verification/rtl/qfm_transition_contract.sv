// Combinational contract for the explicit exact-to-tableau boundary.
// This is a verification companion, not a synthesized or physical QPU.
module qfm_transition_contract(
 input logic exact_profile, measured_once, width_five, operands_zero,
 input logic sequence_valid, worker_alive, snapshot_committed,
 input logic worker_failed, parent_reject,
 output logic permit_transition, publish_ack, must_reap, reject
);
 always_comb begin
  permit_transition = exact_profile && measured_once && width_five &&
      operands_zero && sequence_valid && worker_alive && !worker_failed && !parent_reject;
  publish_ack = permit_transition && snapshot_committed;
  must_reap = worker_alive && (parent_reject || worker_failed);
  reject = parent_reject || worker_failed || !permit_transition;
 end
endmodule
