\m5_TLV_version 1d: tl-x.org
\m5
use(m5-1.0)
var(VIZ, 1)

\SV
   m5_makerchip_module

\TLV
   |dats
      @0
         // DATS-M1 finite carrier benchmark. Ten deterministic cases run
         // on cycles 3..12. Pass/fail remain in this scope and stage so
         // SandPiper never needs a cross-pipeline root reference.
         $c0 = *cyc_cnt == 32'd3;
         $c1 = *cyc_cnt == 32'd4;
         $c2 = *cyc_cnt == 32'd5;
         $c3 = *cyc_cnt == 32'd6;
         $c4 = *cyc_cnt == 32'd7;
         $c5 = *cyc_cnt == 32'd8;
         $c6 = *cyc_cnt == 32'd9;
         $c7 = *cyc_cnt == 32'd10;
         $c8 = *cyc_cnt == 32'd11;
         $c9 = *cyc_cnt == 32'd12;
         $test_active = $c0 || $c1 || $c2 || $c3 || $c4 ||
                        $c5 || $c6 || $c7 || $c8 || $c9;
         $test_idx[3:0] = *cyc_cnt[3:0] - 4'd3;

         // World A and World B: state rails.
         $a_state_negative = $c1 || $c4 || $c5 || $c7 || $c8;
         $a_state_neutral  = $c2 || $c3 || $c6 || $c9;
         $a_state_positive = $c0 || $c2;
         $b_state_negative = $c5 || $c7;
         $b_state_neutral  = $c0 || $c2 || $c3 || $c4 || $c6 || $c8;
         $b_state_positive = $c1 || $c9;

         // Relation rails. Case 1 is deliberately opposed. Case 7 is
         // deliberately invalid (two rails asserted on A).
         $a_relation_negative = $c1 || $c5 || $c7;
         $a_relation_neutral  = $c0 || $c2 || $c3 || $c4 || $c6 ||
                                $c7 || $c8 || $c9;
         $a_relation_positive = 1'b0;
         $b_relation_negative = $c5;
         $b_relation_neutral  = $c0 || $c2 || $c3 || $c4 || $c6 ||
                                $c7 || $c8;
         $b_relation_positive = $c1 || $c9;

         // Witness rails. Case 3 carries incomplete, case 6 unresolved,
         // and case 8 conflicting. All are semantic rails, not confidence.
         $a_witness_confirmed   = $c0 || $c1 || $c2 || $c4 || $c5 ||
                                  $c7 || $c9;
         $a_witness_incomplete  = $c3;
         $a_witness_conflicting = $c8;
         $a_witness_unresolved  = $c6;
         $b_witness_confirmed   = $test_active;
         $b_witness_incomplete  = 1'b0;
         $b_witness_conflicting = 1'b0;
         $b_witness_unresolved  = 1'b0;

         // Exact-one checks use explicit widened sums. XOR is not a
         // one-hot test because 3'b111 has odd parity and would pass XOR.
         $a_state_count[1:0] = {1'b0, $a_state_negative} +
                               {1'b0, $a_state_neutral} +
                               {1'b0, $a_state_positive};
         $b_state_count[1:0] = {1'b0, $b_state_negative} +
                               {1'b0, $b_state_neutral} +
                               {1'b0, $b_state_positive};
         $a_relation_count[1:0] = {1'b0, $a_relation_negative} +
                                  {1'b0, $a_relation_neutral} +
                                  {1'b0, $a_relation_positive};
         $b_relation_count[1:0] = {1'b0, $b_relation_negative} +
                                  {1'b0, $b_relation_neutral} +
                                  {1'b0, $b_relation_positive};
         $a_witness_count[2:0] = {2'b0, $a_witness_confirmed} +
                                 {2'b0, $a_witness_incomplete} +
                                 {2'b0, $a_witness_conflicting} +
                                 {2'b0, $a_witness_unresolved};
         $b_witness_count[2:0] = {2'b0, $b_witness_confirmed} +
                                 {2'b0, $b_witness_incomplete} +
                                 {2'b0, $b_witness_conflicting} +
                                 {2'b0, $b_witness_unresolved};

         $a_state_valid    = $a_state_count == 2'd1;
         $b_state_valid    = $b_state_count == 2'd1;
         $a_relation_valid = $a_relation_count == 2'd1;
         $b_relation_valid = $b_relation_count == 2'd1;
         $a_witness_valid  = $a_witness_count == 3'd1;
         $b_witness_valid  = $b_witness_count == 3'd1;
         $inputs_valid = $a_state_valid && $b_state_valid &&
                         $a_relation_valid && $b_relation_valid &&
                         $a_witness_valid && $b_witness_valid;

         $relation_opposed =
            ($a_relation_negative && $b_relation_positive) ||
            ($a_relation_positive && $b_relation_negative);
         $transition_unresolved = !$inputs_valid;
         $transition_conflict = $inputs_valid && $relation_opposed;
         $transition_valid = $inputs_valid && !$relation_opposed;

         // State join: positive dominates neutral, neutral dominates negative.
         $out_state_positive = $transition_valid &&
                               ($a_state_positive || $b_state_positive);
         $out_state_neutral = $transition_valid && !$out_state_positive &&
                              ($a_state_neutral || $b_state_neutral);
         $out_state_negative = $transition_valid && !$out_state_positive &&
                               !$out_state_neutral;

         // Relation composition is emitted only for a valid transition.
         $out_relation_positive = $transition_valid &&
                                  ($a_relation_positive || $b_relation_positive);
         $out_relation_neutral = $transition_valid && !$out_relation_positive &&
                                 ($a_relation_neutral || $b_relation_neutral);
         $out_relation_negative = $transition_valid && !$out_relation_positive &&
                                  !$out_relation_neutral;

         // Witness precedence: unresolved, conflict, incomplete, confirmed.
         $out_witness_unresolved = $transition_unresolved ||
                                   ($transition_valid &&
                                    ($a_witness_unresolved || $b_witness_unresolved));
         $out_witness_conflicting = $transition_conflict ||
                                    ($transition_valid && !$out_witness_unresolved &&
                                     ($a_witness_conflicting || $b_witness_conflicting));
         $out_witness_incomplete = $transition_valid &&
                                   !$out_witness_unresolved &&
                                   !$out_witness_conflicting &&
                                   ($a_witness_incomplete || $b_witness_incomplete);
         $out_witness_confirmed = $transition_valid &&
                                  !$out_witness_unresolved &&
                                  !$out_witness_conflicting &&
                                  !$out_witness_incomplete;

         // A-H architecture acceptance lamps.
         $check_a_input_class = !$test_active ||
                                ($inputs_valid || $c2 || $c7);
         $check_b_state_onehot = !$transition_valid ||
            ($out_state_negative + $out_state_neutral + $out_state_positive == 1'b1);
         $check_c_relation_onehot = !$transition_valid ||
            ($out_relation_negative + $out_relation_neutral + $out_relation_positive == 1'b1);
         $check_d_witness_onehot =
            ($out_witness_confirmed + $out_witness_incomplete +
             $out_witness_conflicting + $out_witness_unresolved == 1'b1);
         $check_e_exclusive_status =
            !($transition_valid && ($transition_conflict || $transition_unresolved)) &&
            !($transition_conflict && $transition_unresolved);
         $check_f_invalid_visible = !($c2 || $c7) ||
                                    ($transition_unresolved && $out_witness_unresolved);
         $check_g_conflict_visible = !$c1 ||
                                     ($transition_conflict && $out_witness_conflicting);
         $check_h_no_neutral_coercion = !$transition_unresolved ||
                                        !$out_state_neutral;
         $architecture_ok = $check_a_input_class && $check_b_state_onehot &&
                            $check_c_relation_onehot && $check_d_witness_onehot &&
                            $check_e_exclusive_status && $check_f_invalid_visible &&
                            $check_g_conflict_visible && $check_h_no_neutral_coercion;

         // Expected result for every active regression case.
         $case_ok =
            ($c0 && $transition_valid && $out_state_positive &&
                    $out_relation_neutral && $out_witness_confirmed) ||
            ($c1 && $transition_conflict && $out_witness_conflicting) ||
            ($c2 && $transition_unresolved && $out_witness_unresolved) ||
            ($c3 && $transition_valid && $out_state_neutral &&
                    $out_witness_incomplete) ||
            ($c4 && $transition_valid && $out_state_neutral &&
                    $out_witness_confirmed) ||
            ($c5 && $transition_valid && $out_state_negative &&
                    $out_relation_negative) ||
            ($c6 && $transition_valid && $out_witness_unresolved) ||
            ($c7 && $transition_unresolved && $out_witness_unresolved) ||
            ($c8 && $transition_valid && $out_witness_conflicting) ||
            ($c9 && $transition_valid && $out_state_positive &&
                    $out_relation_positive && $out_witness_confirmed);
         $regression_failed = $test_active && !$case_ok;

         // Makerchip completion is intentionally driven here, in |dats@0.
         // No root-qualified cross-pipeline references are used.
         *passed = *cyc_cnt > 32'd40;
         *failed = $regression_failed || !$architecture_ok;

         \viz_js
            box: {left: -20, top: -20, width: 720, height: 360,
                  fill: "#07111f", stroke: "#23527c", strokeWidth: 2},
            init() {
               const title = new fabric.Text("DATS-M1 NATIVE MACHINE", {
                  left: 360, top: 18, originX: "center", fontSize: 24,
                  fontFamily: "Courier New", fontWeight: "bold", fill: "#7ee7ff"
               })
               const subtitle = new fabric.Text("Boot  >  Memory  >  Protection  >  Wave  >  Crystal Desk", {
                  left: 360, top: 52, originX: "center", fontSize: 13,
                  fontFamily: "Courier New", fill: "#a9b9c9"
               })
               const node = (x, y, w, h, label, color) => {
                  const rect = new fabric.Rect({left:0, top:0, width:w, height:h,
                     rx:10, ry:10, fill:"#10263b", stroke:color, strokeWidth:2})
                  const text = new fabric.Text(label, {left:w/2, top:h/2,
                     originX:"center", originY:"center", fontSize:14,
                     fontFamily:"Courier New", fontWeight:"bold", fill:color})
                  return new fabric.Group([rect, text], {left:x, top:y})
               }
               const link = (x1,y1,x2,y2) => new fabric.Line([x1,y1,x2,y2],
                  {stroke:"#315b78", strokeWidth:4})
               const pulse = new fabric.Circle({left:98, top:118, radius:7,
                  fill:"#ffffff", shadow:"0 0 12px #7ee7ff"})
               const status = new fabric.Text("", {left:360, top:242,
                  originX:"center", fontSize:16, fontFamily:"Courier New", fill:"#ffffff"})
               const rails = new fabric.Text("", {left:360, top:270,
                  originX:"center", fontSize:14, fontFamily:"Courier New", fill:"#9fd4ff"})
               const lamps = []
               for (let i = 0; i < 8; i++) {
                  lamps.push(new fabric.Circle({left:246+i*34, top:309, radius:10,
                     fill:"#263746", stroke:"#6e8294", strokeWidth:1}))
                  lamps.push(new fabric.Text(String.fromCharCode(65+i), {
                     left:256+i*34, top:319, originX:"center", originY:"center",
                     fontSize:10, fontFamily:"Courier New", fill:"#ffffff"}))
               }
               return {
                  title, subtitle,
                  l1:link(112,125,220,125), l2:link(320,125,400,125),
                  l3:link(500,125,608,125),
                  boot:node(30,95,82,60,"BOOT","#59d8ff"),
                  worldA:node(220,82,100,86,"WORLD A","#ffbd69"),
                  core:node(400,82,100,86,"M1 CORE","#7ee787"),
                  worldB:node(608,95,82,60,"WORLD B","#d2a8ff"),
                  pulse, status, rails, ...Object.fromEntries(lamps.map((o,i)=>["lamp"+i,o]))
               }
            },
            render() {
               const o = this.getObjects()
               const idx = '$test_idx'.asInt()
               const active = '$test_active'.asBool()
               const good = '$architecture_ok'.asBool() && !'$regression_failed'.asBool()
               const phase = active ? Math.max(0, Math.min(9, idx)) : 0
               o.pulse.set({left: 98 + phase * 55, fill: good ? "#7ee787" : "#ff5f56"})
               const state = '$out_state_positive'.asBool() ? "+" :
                             ('$out_state_neutral'.asBool() ? "0" :
                             ('$out_state_negative'.asBool() ? "-" : "none"))
               const relation = '$out_relation_positive'.asBool() ? "+" :
                                ('$out_relation_neutral'.asBool() ? "0" :
                                ('$out_relation_negative'.asBool() ? "-" : "none"))
               const witness = '$out_witness_unresolved'.asBool() ? "UNRESOLVED" :
                               ('$out_witness_conflicting'.asBool() ? "CONFLICT" :
                               ('$out_witness_incomplete'.asBool() ? "INCOMPLETE" : "CONFIRMED"))
               o.status.set({text: active ? `CASE ${idx}: ${good ? "PASS" : "FAIL"}` : "INITIALIZING"})
               o.rails.set({text:`STATE ${state}    RELATION ${relation}    WITNESS ${witness}`})
               o.lamp0.set({fill: '$check_a_input_class'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp2.set({fill: '$check_b_state_onehot'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp4.set({fill: '$check_c_relation_onehot'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp6.set({fill: '$check_d_witness_onehot'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp8.set({fill: '$check_e_exclusive_status'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp10.set({fill: '$check_f_invalid_visible'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp12.set({fill: '$check_g_conflict_visible'.asBool() ? "#2ea043" : "#da3633"})
               o.lamp14.set({fill: '$check_h_no_neutral_coercion'.asBool() ? "#2ea043" : "#da3633"})
               return [o.pulse, o.status, o.rails]
            }

\SV
   endmodule
