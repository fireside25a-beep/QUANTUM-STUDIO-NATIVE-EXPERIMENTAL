module qfm_transition_contract_tb;
 logic exact_profile, measured_once, width_five, operands_zero, sequence_valid,
 worker_alive, snapshot_committed, worker_failed, parent_reject;
 logic permit_transition,publish_ack,must_reap,reject;
 qfm_transition_contract dut(.*);
 initial begin
  for (int i=0;i<512;i++) begin
   {parent_reject,worker_failed,snapshot_committed,worker_alive,sequence_valid,
    operands_zero,width_five,measured_once,exact_profile}=i[8:0];
   #1;
   assert (publish_ack == (permit_transition && snapshot_committed)) else $fatal;
   assert (!publish_ack || (!worker_failed && !parent_reject)) else $fatal;
   assert (!must_reap || worker_alive) else $fatal;
   assert (!(permit_transition && reject)) else $fatal;
  end
  $finish;
 end
endmodule
