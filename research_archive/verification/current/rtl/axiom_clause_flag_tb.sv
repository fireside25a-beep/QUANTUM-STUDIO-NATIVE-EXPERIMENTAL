module axiom_clause_flag_tb;
logic x0,x1,x2, positive0,positive1,positive2,flag_in;
logic violation,flag_after_compute,flag_after_uncompute;
axiom_clause_flag dut(.*);
initial begin
  for(int i=0; i<128; i++) begin
    {flag_in,positive2,positive1,positive0,x2,x1,x0}=i[6:0];
    #1;
    assert(violation==((x0!=positive0)&&(x1!=positive1)&&(x2!=positive2)))
      else $fatal(1,"violation mismatch");
    assert(flag_after_compute==(flag_in^violation)) else $fatal(1,"flag mismatch");
    assert(flag_after_uncompute==flag_in) else $fatal(1,"uncompute mismatch");
  end
  $display("128 two-state test patterns passed"); $finish;
end
endmodule
