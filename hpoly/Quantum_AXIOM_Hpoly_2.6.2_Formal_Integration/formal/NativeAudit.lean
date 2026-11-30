import AdditionalBounds
namespace AXIOM.Hpoly.Audit
open AXIOM.Hpoly
set_option maxRecDepth 100000
set_option maxHeartbeats 0
def truthFormula (m : Nat) : Formula :=
  ⟨3,((List.range 8).filter (fun v => !m.testBit v)).map
    (fun v => ⟨(List.finRange 3).map (fun i => ⟨i,!v.testBit i.val⟩),by simp⟩)⟩
def hornCode {n : Nat} (rs : List (Horn.Rule3 n)) : Nat :=
  match Horn.solve (rs.map Subtype.val) with
  | .sat _ => 1 | .unsat => 0 | .exhausted => 2
theorem truth_000_count : count (evalMask (truthFormula 0)) (List.range 8) = 0 := by decide
theorem truth_001_count : count (evalMask (truthFormula 1)) (List.range 8) = 1 := by decide
theorem truth_002_count : count (evalMask (truthFormula 2)) (List.range 8) = 1 := by decide
theorem truth_003_count : count (evalMask (truthFormula 3)) (List.range 8) = 2 := by decide
theorem truth_004_count : count (evalMask (truthFormula 4)) (List.range 8) = 1 := by decide
theorem truth_005_count : count (evalMask (truthFormula 5)) (List.range 8) = 2 := by decide
theorem truth_006_count : count (evalMask (truthFormula 6)) (List.range 8) = 2 := by decide
theorem truth_007_count : count (evalMask (truthFormula 7)) (List.range 8) = 3 := by decide
theorem truth_008_count : count (evalMask (truthFormula 8)) (List.range 8) = 1 := by decide
theorem truth_009_count : count (evalMask (truthFormula 9)) (List.range 8) = 2 := by decide
theorem truth_010_count : count (evalMask (truthFormula 10)) (List.range 8) = 2 := by decide
theorem truth_011_count : count (evalMask (truthFormula 11)) (List.range 8) = 3 := by decide
theorem truth_012_count : count (evalMask (truthFormula 12)) (List.range 8) = 2 := by decide
theorem truth_013_count : count (evalMask (truthFormula 13)) (List.range 8) = 3 := by decide
theorem truth_014_count : count (evalMask (truthFormula 14)) (List.range 8) = 3 := by decide
theorem truth_015_count : count (evalMask (truthFormula 15)) (List.range 8) = 4 := by decide
theorem truth_016_count : count (evalMask (truthFormula 16)) (List.range 8) = 1 := by decide
theorem truth_017_count : count (evalMask (truthFormula 17)) (List.range 8) = 2 := by decide
theorem truth_018_count : count (evalMask (truthFormula 18)) (List.range 8) = 2 := by decide
theorem truth_019_count : count (evalMask (truthFormula 19)) (List.range 8) = 3 := by decide
theorem truth_020_count : count (evalMask (truthFormula 20)) (List.range 8) = 2 := by decide
theorem truth_021_count : count (evalMask (truthFormula 21)) (List.range 8) = 3 := by decide
theorem truth_022_count : count (evalMask (truthFormula 22)) (List.range 8) = 3 := by decide
theorem truth_023_count : count (evalMask (truthFormula 23)) (List.range 8) = 4 := by decide
theorem truth_023_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_024_count : count (evalMask (truthFormula 24)) (List.range 8) = 2 := by decide
theorem truth_025_count : count (evalMask (truthFormula 25)) (List.range 8) = 3 := by decide
theorem truth_026_count : count (evalMask (truthFormula 26)) (List.range 8) = 3 := by decide
theorem truth_027_count : count (evalMask (truthFormula 27)) (List.range 8) = 4 := by decide
theorem truth_028_count : count (evalMask (truthFormula 28)) (List.range 8) = 3 := by decide
theorem truth_029_count : count (evalMask (truthFormula 29)) (List.range 8) = 4 := by decide
theorem truth_030_count : count (evalMask (truthFormula 30)) (List.range 8) = 4 := by decide
theorem truth_031_count : count (evalMask (truthFormula 31)) (List.range 8) = 5 := by decide
theorem truth_031_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_032_count : count (evalMask (truthFormula 32)) (List.range 8) = 1 := by decide
theorem truth_033_count : count (evalMask (truthFormula 33)) (List.range 8) = 2 := by decide
theorem truth_034_count : count (evalMask (truthFormula 34)) (List.range 8) = 2 := by decide
theorem truth_035_count : count (evalMask (truthFormula 35)) (List.range 8) = 3 := by decide
theorem truth_036_count : count (evalMask (truthFormula 36)) (List.range 8) = 2 := by decide
theorem truth_037_count : count (evalMask (truthFormula 37)) (List.range 8) = 3 := by decide
theorem truth_038_count : count (evalMask (truthFormula 38)) (List.range 8) = 3 := by decide
theorem truth_039_count : count (evalMask (truthFormula 39)) (List.range 8) = 4 := by decide
theorem truth_040_count : count (evalMask (truthFormula 40)) (List.range 8) = 2 := by decide
theorem truth_041_count : count (evalMask (truthFormula 41)) (List.range 8) = 3 := by decide
theorem truth_042_count : count (evalMask (truthFormula 42)) (List.range 8) = 3 := by decide
theorem truth_043_count : count (evalMask (truthFormula 43)) (List.range 8) = 4 := by decide
theorem truth_044_count : count (evalMask (truthFormula 44)) (List.range 8) = 3 := by decide
theorem truth_045_count : count (evalMask (truthFormula 45)) (List.range 8) = 4 := by decide
theorem truth_046_count : count (evalMask (truthFormula 46)) (List.range 8) = 4 := by decide
theorem truth_047_count : count (evalMask (truthFormula 47)) (List.range 8) = 5 := by decide
theorem truth_048_count : count (evalMask (truthFormula 48)) (List.range 8) = 2 := by decide
theorem truth_049_count : count (evalMask (truthFormula 49)) (List.range 8) = 3 := by decide
theorem truth_050_count : count (evalMask (truthFormula 50)) (List.range 8) = 3 := by decide
theorem truth_051_count : count (evalMask (truthFormula 51)) (List.range 8) = 4 := by decide
theorem truth_052_count : count (evalMask (truthFormula 52)) (List.range 8) = 3 := by decide
theorem truth_053_count : count (evalMask (truthFormula 53)) (List.range 8) = 4 := by decide
theorem truth_054_count : count (evalMask (truthFormula 54)) (List.range 8) = 4 := by decide
theorem truth_055_count : count (evalMask (truthFormula 55)) (List.range 8) = 5 := by decide
theorem truth_055_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_056_count : count (evalMask (truthFormula 56)) (List.range 8) = 3 := by decide
theorem truth_057_count : count (evalMask (truthFormula 57)) (List.range 8) = 4 := by decide
theorem truth_058_count : count (evalMask (truthFormula 58)) (List.range 8) = 4 := by decide
theorem truth_059_count : count (evalMask (truthFormula 59)) (List.range 8) = 5 := by decide
theorem truth_060_count : count (evalMask (truthFormula 60)) (List.range 8) = 4 := by decide
theorem truth_061_count : count (evalMask (truthFormula 61)) (List.range 8) = 5 := by decide
theorem truth_062_count : count (evalMask (truthFormula 62)) (List.range 8) = 5 := by decide
theorem truth_063_count : count (evalMask (truthFormula 63)) (List.range 8) = 6 := by decide
theorem truth_063_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_064_count : count (evalMask (truthFormula 64)) (List.range 8) = 1 := by decide
theorem truth_065_count : count (evalMask (truthFormula 65)) (List.range 8) = 2 := by decide
theorem truth_066_count : count (evalMask (truthFormula 66)) (List.range 8) = 2 := by decide
theorem truth_067_count : count (evalMask (truthFormula 67)) (List.range 8) = 3 := by decide
theorem truth_068_count : count (evalMask (truthFormula 68)) (List.range 8) = 2 := by decide
theorem truth_069_count : count (evalMask (truthFormula 69)) (List.range 8) = 3 := by decide
theorem truth_070_count : count (evalMask (truthFormula 70)) (List.range 8) = 3 := by decide
theorem truth_071_count : count (evalMask (truthFormula 71)) (List.range 8) = 4 := by decide
theorem truth_072_count : count (evalMask (truthFormula 72)) (List.range 8) = 2 := by decide
theorem truth_073_count : count (evalMask (truthFormula 73)) (List.range 8) = 3 := by decide
theorem truth_074_count : count (evalMask (truthFormula 74)) (List.range 8) = 3 := by decide
theorem truth_075_count : count (evalMask (truthFormula 75)) (List.range 8) = 4 := by decide
theorem truth_076_count : count (evalMask (truthFormula 76)) (List.range 8) = 3 := by decide
theorem truth_077_count : count (evalMask (truthFormula 77)) (List.range 8) = 4 := by decide
theorem truth_078_count : count (evalMask (truthFormula 78)) (List.range 8) = 4 := by decide
theorem truth_079_count : count (evalMask (truthFormula 79)) (List.range 8) = 5 := by decide
theorem truth_080_count : count (evalMask (truthFormula 80)) (List.range 8) = 2 := by decide
theorem truth_081_count : count (evalMask (truthFormula 81)) (List.range 8) = 3 := by decide
theorem truth_082_count : count (evalMask (truthFormula 82)) (List.range 8) = 3 := by decide
theorem truth_083_count : count (evalMask (truthFormula 83)) (List.range 8) = 4 := by decide
theorem truth_084_count : count (evalMask (truthFormula 84)) (List.range 8) = 3 := by decide
theorem truth_085_count : count (evalMask (truthFormula 85)) (List.range 8) = 4 := by decide
theorem truth_086_count : count (evalMask (truthFormula 86)) (List.range 8) = 4 := by decide
theorem truth_087_count : count (evalMask (truthFormula 87)) (List.range 8) = 5 := by decide
theorem truth_087_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_088_count : count (evalMask (truthFormula 88)) (List.range 8) = 3 := by decide
theorem truth_089_count : count (evalMask (truthFormula 89)) (List.range 8) = 4 := by decide
theorem truth_090_count : count (evalMask (truthFormula 90)) (List.range 8) = 4 := by decide
theorem truth_091_count : count (evalMask (truthFormula 91)) (List.range 8) = 5 := by decide
theorem truth_092_count : count (evalMask (truthFormula 92)) (List.range 8) = 4 := by decide
theorem truth_093_count : count (evalMask (truthFormula 93)) (List.range 8) = 5 := by decide
theorem truth_094_count : count (evalMask (truthFormula 94)) (List.range 8) = 5 := by decide
theorem truth_095_count : count (evalMask (truthFormula 95)) (List.range 8) = 6 := by decide
theorem truth_095_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_096_count : count (evalMask (truthFormula 96)) (List.range 8) = 2 := by decide
theorem truth_097_count : count (evalMask (truthFormula 97)) (List.range 8) = 3 := by decide
theorem truth_098_count : count (evalMask (truthFormula 98)) (List.range 8) = 3 := by decide
theorem truth_099_count : count (evalMask (truthFormula 99)) (List.range 8) = 4 := by decide
theorem truth_100_count : count (evalMask (truthFormula 100)) (List.range 8) = 3 := by decide
theorem truth_101_count : count (evalMask (truthFormula 101)) (List.range 8) = 4 := by decide
theorem truth_102_count : count (evalMask (truthFormula 102)) (List.range 8) = 4 := by decide
theorem truth_103_count : count (evalMask (truthFormula 103)) (List.range 8) = 5 := by decide
theorem truth_104_count : count (evalMask (truthFormula 104)) (List.range 8) = 3 := by decide
theorem truth_105_count : count (evalMask (truthFormula 105)) (List.range 8) = 4 := by decide
theorem truth_106_count : count (evalMask (truthFormula 106)) (List.range 8) = 4 := by decide
theorem truth_107_count : count (evalMask (truthFormula 107)) (List.range 8) = 5 := by decide
theorem truth_108_count : count (evalMask (truthFormula 108)) (List.range 8) = 4 := by decide
theorem truth_109_count : count (evalMask (truthFormula 109)) (List.range 8) = 5 := by decide
theorem truth_110_count : count (evalMask (truthFormula 110)) (List.range 8) = 5 := by decide
theorem truth_111_count : count (evalMask (truthFormula 111)) (List.range 8) = 6 := by decide
theorem truth_112_count : count (evalMask (truthFormula 112)) (List.range 8) = 3 := by decide
theorem truth_113_count : count (evalMask (truthFormula 113)) (List.range 8) = 4 := by decide
theorem truth_114_count : count (evalMask (truthFormula 114)) (List.range 8) = 4 := by decide
theorem truth_115_count : count (evalMask (truthFormula 115)) (List.range 8) = 5 := by decide
theorem truth_116_count : count (evalMask (truthFormula 116)) (List.range 8) = 4 := by decide
theorem truth_117_count : count (evalMask (truthFormula 117)) (List.range 8) = 5 := by decide
theorem truth_118_count : count (evalMask (truthFormula 118)) (List.range 8) = 5 := by decide
theorem truth_119_count : count (evalMask (truthFormula 119)) (List.range 8) = 6 := by decide
theorem truth_119_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_120_count : count (evalMask (truthFormula 120)) (List.range 8) = 4 := by decide
theorem truth_121_count : count (evalMask (truthFormula 121)) (List.range 8) = 5 := by decide
theorem truth_122_count : count (evalMask (truthFormula 122)) (List.range 8) = 5 := by decide
theorem truth_123_count : count (evalMask (truthFormula 123)) (List.range 8) = 6 := by decide
theorem truth_124_count : count (evalMask (truthFormula 124)) (List.range 8) = 5 := by decide
theorem truth_125_count : count (evalMask (truthFormula 125)) (List.range 8) = 6 := by decide
theorem truth_126_count : count (evalMask (truthFormula 126)) (List.range 8) = 6 := by decide
theorem truth_127_count : count (evalMask (truthFormula 127)) (List.range 8) = 7 := by decide
theorem truth_127_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_128_count : count (evalMask (truthFormula 128)) (List.range 8) = 1 := by decide
theorem truth_129_count : count (evalMask (truthFormula 129)) (List.range 8) = 2 := by decide
theorem truth_130_count : count (evalMask (truthFormula 130)) (List.range 8) = 2 := by decide
theorem truth_131_count : count (evalMask (truthFormula 131)) (List.range 8) = 3 := by decide
theorem truth_132_count : count (evalMask (truthFormula 132)) (List.range 8) = 2 := by decide
theorem truth_133_count : count (evalMask (truthFormula 133)) (List.range 8) = 3 := by decide
theorem truth_134_count : count (evalMask (truthFormula 134)) (List.range 8) = 3 := by decide
theorem truth_135_count : count (evalMask (truthFormula 135)) (List.range 8) = 4 := by decide
theorem truth_136_count : count (evalMask (truthFormula 136)) (List.range 8) = 2 := by decide
theorem truth_137_count : count (evalMask (truthFormula 137)) (List.range 8) = 3 := by decide
theorem truth_138_count : count (evalMask (truthFormula 138)) (List.range 8) = 3 := by decide
theorem truth_139_count : count (evalMask (truthFormula 139)) (List.range 8) = 4 := by decide
theorem truth_140_count : count (evalMask (truthFormula 140)) (List.range 8) = 3 := by decide
theorem truth_141_count : count (evalMask (truthFormula 141)) (List.range 8) = 4 := by decide
theorem truth_142_count : count (evalMask (truthFormula 142)) (List.range 8) = 4 := by decide
theorem truth_143_count : count (evalMask (truthFormula 143)) (List.range 8) = 5 := by decide
theorem truth_144_count : count (evalMask (truthFormula 144)) (List.range 8) = 2 := by decide
theorem truth_145_count : count (evalMask (truthFormula 145)) (List.range 8) = 3 := by decide
theorem truth_146_count : count (evalMask (truthFormula 146)) (List.range 8) = 3 := by decide
theorem truth_147_count : count (evalMask (truthFormula 147)) (List.range 8) = 4 := by decide
theorem truth_148_count : count (evalMask (truthFormula 148)) (List.range 8) = 3 := by decide
theorem truth_149_count : count (evalMask (truthFormula 149)) (List.range 8) = 4 := by decide
theorem truth_150_count : count (evalMask (truthFormula 150)) (List.range 8) = 4 := by decide
theorem truth_151_count : count (evalMask (truthFormula 151)) (List.range 8) = 5 := by decide
theorem truth_151_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_152_count : count (evalMask (truthFormula 152)) (List.range 8) = 3 := by decide
theorem truth_153_count : count (evalMask (truthFormula 153)) (List.range 8) = 4 := by decide
theorem truth_154_count : count (evalMask (truthFormula 154)) (List.range 8) = 4 := by decide
theorem truth_155_count : count (evalMask (truthFormula 155)) (List.range 8) = 5 := by decide
theorem truth_156_count : count (evalMask (truthFormula 156)) (List.range 8) = 4 := by decide
theorem truth_157_count : count (evalMask (truthFormula 157)) (List.range 8) = 5 := by decide
theorem truth_158_count : count (evalMask (truthFormula 158)) (List.range 8) = 5 := by decide
theorem truth_159_count : count (evalMask (truthFormula 159)) (List.range 8) = 6 := by decide
theorem truth_159_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_160_count : count (evalMask (truthFormula 160)) (List.range 8) = 2 := by decide
theorem truth_161_count : count (evalMask (truthFormula 161)) (List.range 8) = 3 := by decide
theorem truth_162_count : count (evalMask (truthFormula 162)) (List.range 8) = 3 := by decide
theorem truth_163_count : count (evalMask (truthFormula 163)) (List.range 8) = 4 := by decide
theorem truth_164_count : count (evalMask (truthFormula 164)) (List.range 8) = 3 := by decide
theorem truth_165_count : count (evalMask (truthFormula 165)) (List.range 8) = 4 := by decide
theorem truth_166_count : count (evalMask (truthFormula 166)) (List.range 8) = 4 := by decide
theorem truth_167_count : count (evalMask (truthFormula 167)) (List.range 8) = 5 := by decide
theorem truth_168_count : count (evalMask (truthFormula 168)) (List.range 8) = 3 := by decide
theorem truth_169_count : count (evalMask (truthFormula 169)) (List.range 8) = 4 := by decide
theorem truth_170_count : count (evalMask (truthFormula 170)) (List.range 8) = 4 := by decide
theorem truth_171_count : count (evalMask (truthFormula 171)) (List.range 8) = 5 := by decide
theorem truth_172_count : count (evalMask (truthFormula 172)) (List.range 8) = 4 := by decide
theorem truth_173_count : count (evalMask (truthFormula 173)) (List.range 8) = 5 := by decide
theorem truth_174_count : count (evalMask (truthFormula 174)) (List.range 8) = 5 := by decide
theorem truth_175_count : count (evalMask (truthFormula 175)) (List.range 8) = 6 := by decide
theorem truth_176_count : count (evalMask (truthFormula 176)) (List.range 8) = 3 := by decide
theorem truth_177_count : count (evalMask (truthFormula 177)) (List.range 8) = 4 := by decide
theorem truth_178_count : count (evalMask (truthFormula 178)) (List.range 8) = 4 := by decide
theorem truth_179_count : count (evalMask (truthFormula 179)) (List.range 8) = 5 := by decide
theorem truth_180_count : count (evalMask (truthFormula 180)) (List.range 8) = 4 := by decide
theorem truth_181_count : count (evalMask (truthFormula 181)) (List.range 8) = 5 := by decide
theorem truth_182_count : count (evalMask (truthFormula 182)) (List.range 8) = 5 := by decide
theorem truth_183_count : count (evalMask (truthFormula 183)) (List.range 8) = 6 := by decide
theorem truth_183_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_184_count : count (evalMask (truthFormula 184)) (List.range 8) = 4 := by decide
theorem truth_185_count : count (evalMask (truthFormula 185)) (List.range 8) = 5 := by decide
theorem truth_186_count : count (evalMask (truthFormula 186)) (List.range 8) = 5 := by decide
theorem truth_187_count : count (evalMask (truthFormula 187)) (List.range 8) = 6 := by decide
theorem truth_188_count : count (evalMask (truthFormula 188)) (List.range 8) = 5 := by decide
theorem truth_189_count : count (evalMask (truthFormula 189)) (List.range 8) = 6 := by decide
theorem truth_190_count : count (evalMask (truthFormula 190)) (List.range 8) = 6 := by decide
theorem truth_191_count : count (evalMask (truthFormula 191)) (List.range 8) = 7 := by decide
theorem truth_191_horn : hornCode ([⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_192_count : count (evalMask (truthFormula 192)) (List.range 8) = 2 := by decide
theorem truth_193_count : count (evalMask (truthFormula 193)) (List.range 8) = 3 := by decide
theorem truth_194_count : count (evalMask (truthFormula 194)) (List.range 8) = 3 := by decide
theorem truth_195_count : count (evalMask (truthFormula 195)) (List.range 8) = 4 := by decide
theorem truth_196_count : count (evalMask (truthFormula 196)) (List.range 8) = 3 := by decide
theorem truth_197_count : count (evalMask (truthFormula 197)) (List.range 8) = 4 := by decide
theorem truth_198_count : count (evalMask (truthFormula 198)) (List.range 8) = 4 := by decide
theorem truth_199_count : count (evalMask (truthFormula 199)) (List.range 8) = 5 := by decide
theorem truth_200_count : count (evalMask (truthFormula 200)) (List.range 8) = 3 := by decide
theorem truth_201_count : count (evalMask (truthFormula 201)) (List.range 8) = 4 := by decide
theorem truth_202_count : count (evalMask (truthFormula 202)) (List.range 8) = 4 := by decide
theorem truth_203_count : count (evalMask (truthFormula 203)) (List.range 8) = 5 := by decide
theorem truth_204_count : count (evalMask (truthFormula 204)) (List.range 8) = 4 := by decide
theorem truth_205_count : count (evalMask (truthFormula 205)) (List.range 8) = 5 := by decide
theorem truth_206_count : count (evalMask (truthFormula 206)) (List.range 8) = 5 := by decide
theorem truth_207_count : count (evalMask (truthFormula 207)) (List.range 8) = 6 := by decide
theorem truth_208_count : count (evalMask (truthFormula 208)) (List.range 8) = 3 := by decide
theorem truth_209_count : count (evalMask (truthFormula 209)) (List.range 8) = 4 := by decide
theorem truth_210_count : count (evalMask (truthFormula 210)) (List.range 8) = 4 := by decide
theorem truth_211_count : count (evalMask (truthFormula 211)) (List.range 8) = 5 := by decide
theorem truth_212_count : count (evalMask (truthFormula 212)) (List.range 8) = 4 := by decide
theorem truth_213_count : count (evalMask (truthFormula 213)) (List.range 8) = 5 := by decide
theorem truth_214_count : count (evalMask (truthFormula 214)) (List.range 8) = 5 := by decide
theorem truth_215_count : count (evalMask (truthFormula 215)) (List.range 8) = 6 := by decide
theorem truth_215_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_216_count : count (evalMask (truthFormula 216)) (List.range 8) = 4 := by decide
theorem truth_217_count : count (evalMask (truthFormula 217)) (List.range 8) = 5 := by decide
theorem truth_218_count : count (evalMask (truthFormula 218)) (List.range 8) = 5 := by decide
theorem truth_219_count : count (evalMask (truthFormula 219)) (List.range 8) = 6 := by decide
theorem truth_220_count : count (evalMask (truthFormula 220)) (List.range 8) = 5 := by decide
theorem truth_221_count : count (evalMask (truthFormula 221)) (List.range 8) = 6 := by decide
theorem truth_222_count : count (evalMask (truthFormula 222)) (List.range 8) = 6 := by decide
theorem truth_223_count : count (evalMask (truthFormula 223)) (List.range 8) = 7 := by decide
theorem truth_223_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_224_count : count (evalMask (truthFormula 224)) (List.range 8) = 3 := by decide
theorem truth_225_count : count (evalMask (truthFormula 225)) (List.range 8) = 4 := by decide
theorem truth_226_count : count (evalMask (truthFormula 226)) (List.range 8) = 4 := by decide
theorem truth_227_count : count (evalMask (truthFormula 227)) (List.range 8) = 5 := by decide
theorem truth_228_count : count (evalMask (truthFormula 228)) (List.range 8) = 4 := by decide
theorem truth_229_count : count (evalMask (truthFormula 229)) (List.range 8) = 5 := by decide
theorem truth_230_count : count (evalMask (truthFormula 230)) (List.range 8) = 5 := by decide
theorem truth_231_count : count (evalMask (truthFormula 231)) (List.range 8) = 6 := by decide
theorem truth_232_count : count (evalMask (truthFormula 232)) (List.range 8) = 4 := by decide
theorem truth_233_count : count (evalMask (truthFormula 233)) (List.range 8) = 5 := by decide
theorem truth_234_count : count (evalMask (truthFormula 234)) (List.range 8) = 5 := by decide
theorem truth_235_count : count (evalMask (truthFormula 235)) (List.range 8) = 6 := by decide
theorem truth_236_count : count (evalMask (truthFormula 236)) (List.range 8) = 5 := by decide
theorem truth_237_count : count (evalMask (truthFormula 237)) (List.range 8) = 6 := by decide
theorem truth_238_count : count (evalMask (truthFormula 238)) (List.range 8) = 6 := by decide
theorem truth_239_count : count (evalMask (truthFormula 239)) (List.range 8) = 7 := by decide
theorem truth_240_count : count (evalMask (truthFormula 240)) (List.range 8) = 4 := by decide
theorem truth_241_count : count (evalMask (truthFormula 241)) (List.range 8) = 5 := by decide
theorem truth_242_count : count (evalMask (truthFormula 242)) (List.range 8) = 5 := by decide
theorem truth_243_count : count (evalMask (truthFormula 243)) (List.range 8) = 6 := by decide
theorem truth_244_count : count (evalMask (truthFormula 244)) (List.range 8) = 5 := by decide
theorem truth_245_count : count (evalMask (truthFormula 245)) (List.range 8) = 6 := by decide
theorem truth_246_count : count (evalMask (truthFormula 246)) (List.range 8) = 6 := by decide
theorem truth_247_count : count (evalMask (truthFormula 247)) (List.range 8) = 7 := by decide
theorem truth_247_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem truth_248_count : count (evalMask (truthFormula 248)) (List.range 8) = 5 := by decide
theorem truth_249_count : count (evalMask (truthFormula 249)) (List.range 8) = 6 := by decide
theorem truth_250_count : count (evalMask (truthFormula 250)) (List.range 8) = 6 := by decide
theorem truth_251_count : count (evalMask (truthFormula 251)) (List.range 8) = 7 := by decide
theorem truth_252_count : count (evalMask (truthFormula 252)) (List.range 8) = 6 := by decide
theorem truth_253_count : count (evalMask (truthFormula 253)) (List.range 8) = 7 := by decide
theorem truth_254_count : count (evalMask (truthFormula 254)) (List.range 8) = 7 := by decide
theorem truth_255_count : count (evalMask (truthFormula 255)) (List.range 8) = 8 := by decide
theorem truth_255_horn : hornCode ([] : List (Horn.Rule3 3)) = 1 := by decide
theorem horn_rand_00_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 6)) = 0 := by decide
theorem horn_rand_01_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 2)) = 0 := by decide
theorem horn_rand_02_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨4,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 5)) = 0 := by decide
theorem horn_rand_03_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩,⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_04_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 6)) = 0 := by decide
theorem horn_rand_05_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨8,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨9,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨8,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨6,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨8,by decide⟩,⟨9,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[⟨8,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨9,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_06_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 4)) = 0 := by decide
theorem horn_rand_07_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 4)) = 0 := by decide
theorem horn_rand_08_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨6,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 8)) = 1 := by decide
theorem horn_rand_09_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 6)) = 0 := by decide
theorem horn_rand_10_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨8,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_11_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨9,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨7,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 11)) = 0 := by decide
theorem horn_rand_12_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨6,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨7,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨6,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 8)) = 0 := by decide
theorem horn_rand_13_horn : hornCode ([] : List (Horn.Rule3 2)) = 1 := by decide
theorem horn_rand_14_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 7)) = 0 := by decide
theorem horn_rand_15_horn : hornCode ([⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 8)) = 1 := by decide
theorem horn_rand_16_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 0 := by decide
theorem horn_rand_17_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 8)) = 0 := by decide
theorem horn_rand_18_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨8,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_19_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_20_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 1)) = 0 := by decide
theorem horn_rand_21_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 1)) = 0 := by decide
theorem horn_rand_22_horn : hornCode ([⟨⟨[],none⟩,by decide⟩] : List (Horn.Rule3 8)) = 0 := by decide
theorem horn_rand_23_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_24_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨3,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 7)) = 0 := by decide
theorem horn_rand_25_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 2)) = 0 := by decide
theorem horn_rand_26_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 1)) = 0 := by decide
theorem horn_rand_27_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨5,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 6)) = 0 := by decide
theorem horn_rand_28_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨6,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_29_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨7,by decide⟩,⟨8,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨6,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨8,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_30_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨3,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 5)) = 0 := by decide
theorem horn_rand_31_horn : hornCode ([⟨⟨[⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨8,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_32_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨9,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨7,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_33_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 5)) = 0 := by decide
theorem horn_rand_34_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨7,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨10,by decide⟩],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 11)) = 0 := by decide
theorem horn_rand_35_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 0 := by decide
theorem horn_rand_36_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 8)) = 0 := by decide
theorem horn_rand_37_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 8)) = 0 := by decide
theorem horn_rand_38_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_39_horn : hornCode ([⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 8)) = 1 := by decide
theorem horn_rand_40_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨3,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 5)) = 0 := by decide
theorem horn_rand_41_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩,⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨7,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨9,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_42_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨8,by decide⟩],some ⟨9,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨7,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨4,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_43_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_44_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 6)) = 0 := by decide
theorem horn_rand_45_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨3,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨5,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 7)) = 0 := by decide
theorem horn_rand_46_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],some ⟨9,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_47_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨8,by decide⟩,⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨10,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨9,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨6,by decide⟩⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨6,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 11)) = 0 := by decide
theorem horn_rand_48_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨8,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem horn_rand_49_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 4)) = 0 := by decide
theorem horn_rand_50_horn : hornCode ([⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 6)) = 1 := by decide
theorem horn_rand_51_horn : hornCode ([⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨5,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 1 := by decide
theorem horn_rand_52_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩,⟨9,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨5,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨8,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨9,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨9,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 10)) = 0 := by decide
theorem horn_rand_53_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨2,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 0 := by decide
theorem horn_rand_54_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨6,by decide⟩,⟨10,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨7,by decide⟩],some ⟨10,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨5,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨3,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 11)) = 0 := by decide
theorem horn_rand_55_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 1)) = 0 := by decide
theorem horn_rand_56_horn : hornCode ([⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩] : List (Horn.Rule3 8)) = 1 := by decide
theorem horn_rand_57_horn : hornCode ([] : List (Horn.Rule3 2)) = 1 := by decide
theorem horn_rand_58_horn : hornCode ([⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨2,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨2,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 3)) = 1 := by decide
theorem horn_rand_59_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩],some ⟨5,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨3,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩,⟨5,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨6,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 7)) = 0 := by decide
theorem horn_rand_60_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],some ⟨1,by decide⟩⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 2)) = 0 := by decide
theorem horn_rand_61_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨1,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 2)) = 0 := by decide
theorem horn_rand_62_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[],some ⟨0,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 1)) = 0 := by decide
theorem horn_rand_63_horn : hornCode ([⟨⟨[],none⟩,by decide⟩,⟨⟨[⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨7,by decide⟩⟩,by decide⟩,⟨⟨[⟨4,by decide⟩,⟨6,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨3,by decide⟩,⟨4,by decide⟩],some ⟨8,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨6,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨4,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨8,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨1,by decide⟩,⟨2,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨5,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨4,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨3,by decide⟩],some ⟨4,by decide⟩⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨1,by decide⟩,⟨7,by decide⟩],none⟩,by decide⟩,⟨⟨[⟨0,by decide⟩,⟨8,by decide⟩],some ⟨2,by decide⟩⟩,by decide⟩,⟨⟨[⟨6,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[⟨2,by decide⟩,⟨5,by decide⟩],some ⟨0,by decide⟩⟩,by decide⟩,⟨⟨[],some ⟨8,by decide⟩⟩,by decide⟩] : List (Horn.Rule3 9)) = 0 := by decide
theorem empty_zero_horn : hornCode ([] : List (Horn.Rule3 0)) = 1 := by decide
theorem contradiction_zero_horn : hornCode ([⟨⟨[],none⟩,by decide⟩] : List (Horn.Rule3 0)) = 0 := by decide
def or3_circuit : Circuit := ⟨6,[Gate.h 0,Gate.h 1,Gate.h 2,Gate.x 0,Gate.x 1,Gate.x 2,Gate.ccx 0 1 5,Gate.ccx 5 2 4,Gate.ccx 0 1 5,Gate.x 2,Gate.x 1,Gate.x 0,Gate.x 4,Gate.cx 4 3,Gate.x 4,Gate.x 0,Gate.x 1,Gate.x 2,Gate.ccx 0 1 5,Gate.ccx 5 2 4,Gate.ccx 0 1 5,Gate.x 2,Gate.x 1,Gate.x 0],[0,1,2,3]⟩
def or3_formula : Formula := (⟨3,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩ : Formula)
theorem or3_normalized : or3_circuit.tickets.length = 2^or3_circuit.hCount := by decide
theorem or3_checked_mask : count (fun bs => (bs[3]?.getD false) == verifyBits or3_formula (bs.take 3)) or3_circuit.tickets = 2^3 := by decide
theorem or3_marked_mass : count (fun bs => bs[3]?.getD false) or3_circuit.tickets = 7 := by decide
def unique3_circuit : Circuit := ⟨8,[Gate.h 0,Gate.h 1,Gate.h 2,Gate.cx 1 4,Gate.x 0,Gate.cx 0 5,Gate.x 0,Gate.x 2,Gate.cx 2 6,Gate.x 2,Gate.x 4,Gate.x 5,Gate.x 6,Gate.ccx 4 5 7,Gate.ccx 7 6 3,Gate.ccx 4 5 7,Gate.x 6,Gate.x 5,Gate.x 4,Gate.x 2,Gate.cx 2 6,Gate.x 2,Gate.x 0,Gate.cx 0 5,Gate.x 0,Gate.cx 1 4],[0,1,2,3]⟩
def unique3_formula : Formula := (⟨3,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩ : Formula)
theorem unique3_normalized : unique3_circuit.tickets.length = 2^unique3_circuit.hCount := by decide
theorem unique3_checked_mask : count (fun bs => (bs[3]?.getD false) == verifyBits unique3_formula (bs.take 3)) unique3_circuit.tickets = 2^3 := by decide
theorem unique3_marked_mass : count (fun bs => bs[3]?.getD false) unique3_circuit.tickets = 1 := by decide
def unsat2_circuit : Circuit := ⟨6,[Gate.h 0,Gate.h 1,Gate.cx 0 3,Gate.x 0,Gate.cx 0 4,Gate.x 0,Gate.x 3,Gate.x 4,Gate.ccx 3 4 2,Gate.x 4,Gate.x 3,Gate.x 0,Gate.cx 0 4,Gate.x 0,Gate.cx 0 3],[0,1,2]⟩
def unsat2_formula : Formula := (⟨2,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩ : Formula)
theorem unsat2_normalized : unsat2_circuit.tickets.length = 2^unsat2_circuit.hCount := by decide
theorem unsat2_checked_mask : count (fun bs => (bs[2]?.getD false) == verifyBits unsat2_formula (bs.take 2)) unsat2_circuit.tickets = 2^2 := by decide
theorem unsat2_marked_mass : count (fun bs => bs[2]?.getD false) unsat2_circuit.tickets = 0 := by decide
def mixed_circuit : Circuit := ⟨7,[Gate.h 0,Gate.h 1,Gate.h 2,Gate.x 1,Gate.x 2,Gate.ccx 0 1 6,Gate.ccx 6 2 4,Gate.ccx 0 1 6,Gate.x 2,Gate.x 1,Gate.x 0,Gate.ccx 0 1 6,Gate.ccx 6 2 5,Gate.ccx 0 1 6,Gate.x 0,Gate.x 4,Gate.x 5,Gate.ccx 4 5 3,Gate.x 5,Gate.x 4,Gate.x 0,Gate.ccx 0 1 6,Gate.ccx 6 2 5,Gate.ccx 0 1 6,Gate.x 0,Gate.x 1,Gate.x 2,Gate.ccx 0 1 6,Gate.ccx 6 2 4,Gate.ccx 0 1 6,Gate.x 2,Gate.x 1],[0,1,2,3]⟩
def mixed_formula : Formula := (⟨3,[⟨[⟨⟨0,by decide⟩,false⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,false⟩,⟨⟨2,by decide⟩,false⟩],by decide⟩]⟩ : Formula)
theorem mixed_normalized : mixed_circuit.tickets.length = 2^mixed_circuit.hCount := by decide
theorem mixed_checked_mask : count (fun bs => (bs[3]?.getD false) == verifyBits mixed_formula (bs.take 3)) mixed_circuit.tickets = 2^3 := by decide
theorem mixed_marked_mass : count (fun bs => bs[3]?.getD false) mixed_circuit.tickets = 6 := by decide
#print axioms truth_000_count
#print axioms truth_001_count
#print axioms truth_002_count
#print axioms truth_003_count
#print axioms truth_004_count
#print axioms truth_005_count
#print axioms truth_006_count
#print axioms truth_007_count
#print axioms truth_008_count
#print axioms truth_009_count
#print axioms truth_010_count
#print axioms truth_011_count
#print axioms truth_012_count
#print axioms truth_013_count
#print axioms truth_014_count
#print axioms truth_015_count
#print axioms truth_016_count
#print axioms truth_017_count
#print axioms truth_018_count
#print axioms truth_019_count
#print axioms truth_020_count
#print axioms truth_021_count
#print axioms truth_022_count
#print axioms truth_023_count
#print axioms truth_023_horn
#print axioms truth_024_count
#print axioms truth_025_count
#print axioms truth_026_count
#print axioms truth_027_count
#print axioms truth_028_count
#print axioms truth_029_count
#print axioms truth_030_count
#print axioms truth_031_count
#print axioms truth_031_horn
#print axioms truth_032_count
#print axioms truth_033_count
#print axioms truth_034_count
#print axioms truth_035_count
#print axioms truth_036_count
#print axioms truth_037_count
#print axioms truth_038_count
#print axioms truth_039_count
#print axioms truth_040_count
#print axioms truth_041_count
#print axioms truth_042_count
#print axioms truth_043_count
#print axioms truth_044_count
#print axioms truth_045_count
#print axioms truth_046_count
#print axioms truth_047_count
#print axioms truth_048_count
#print axioms truth_049_count
#print axioms truth_050_count
#print axioms truth_051_count
#print axioms truth_052_count
#print axioms truth_053_count
#print axioms truth_054_count
#print axioms truth_055_count
#print axioms truth_055_horn
#print axioms truth_056_count
#print axioms truth_057_count
#print axioms truth_058_count
#print axioms truth_059_count
#print axioms truth_060_count
#print axioms truth_061_count
#print axioms truth_062_count
#print axioms truth_063_count
#print axioms truth_063_horn
#print axioms truth_064_count
#print axioms truth_065_count
#print axioms truth_066_count
#print axioms truth_067_count
#print axioms truth_068_count
#print axioms truth_069_count
#print axioms truth_070_count
#print axioms truth_071_count
#print axioms truth_072_count
#print axioms truth_073_count
#print axioms truth_074_count
#print axioms truth_075_count
#print axioms truth_076_count
#print axioms truth_077_count
#print axioms truth_078_count
#print axioms truth_079_count
#print axioms truth_080_count
#print axioms truth_081_count
#print axioms truth_082_count
#print axioms truth_083_count
#print axioms truth_084_count
#print axioms truth_085_count
#print axioms truth_086_count
#print axioms truth_087_count
#print axioms truth_087_horn
#print axioms truth_088_count
#print axioms truth_089_count
#print axioms truth_090_count
#print axioms truth_091_count
#print axioms truth_092_count
#print axioms truth_093_count
#print axioms truth_094_count
#print axioms truth_095_count
#print axioms truth_095_horn
#print axioms truth_096_count
#print axioms truth_097_count
#print axioms truth_098_count
#print axioms truth_099_count
#print axioms truth_100_count
#print axioms truth_101_count
#print axioms truth_102_count
#print axioms truth_103_count
#print axioms truth_104_count
#print axioms truth_105_count
#print axioms truth_106_count
#print axioms truth_107_count
#print axioms truth_108_count
#print axioms truth_109_count
#print axioms truth_110_count
#print axioms truth_111_count
#print axioms truth_112_count
#print axioms truth_113_count
#print axioms truth_114_count
#print axioms truth_115_count
#print axioms truth_116_count
#print axioms truth_117_count
#print axioms truth_118_count
#print axioms truth_119_count
#print axioms truth_119_horn
#print axioms truth_120_count
#print axioms truth_121_count
#print axioms truth_122_count
#print axioms truth_123_count
#print axioms truth_124_count
#print axioms truth_125_count
#print axioms truth_126_count
#print axioms truth_127_count
#print axioms truth_127_horn
#print axioms truth_128_count
#print axioms truth_129_count
#print axioms truth_130_count
#print axioms truth_131_count
#print axioms truth_132_count
#print axioms truth_133_count
#print axioms truth_134_count
#print axioms truth_135_count
#print axioms truth_136_count
#print axioms truth_137_count
#print axioms truth_138_count
#print axioms truth_139_count
#print axioms truth_140_count
#print axioms truth_141_count
#print axioms truth_142_count
#print axioms truth_143_count
#print axioms truth_144_count
#print axioms truth_145_count
#print axioms truth_146_count
#print axioms truth_147_count
#print axioms truth_148_count
#print axioms truth_149_count
#print axioms truth_150_count
#print axioms truth_151_count
#print axioms truth_151_horn
#print axioms truth_152_count
#print axioms truth_153_count
#print axioms truth_154_count
#print axioms truth_155_count
#print axioms truth_156_count
#print axioms truth_157_count
#print axioms truth_158_count
#print axioms truth_159_count
#print axioms truth_159_horn
#print axioms truth_160_count
#print axioms truth_161_count
#print axioms truth_162_count
#print axioms truth_163_count
#print axioms truth_164_count
#print axioms truth_165_count
#print axioms truth_166_count
#print axioms truth_167_count
#print axioms truth_168_count
#print axioms truth_169_count
#print axioms truth_170_count
#print axioms truth_171_count
#print axioms truth_172_count
#print axioms truth_173_count
#print axioms truth_174_count
#print axioms truth_175_count
#print axioms truth_176_count
#print axioms truth_177_count
#print axioms truth_178_count
#print axioms truth_179_count
#print axioms truth_180_count
#print axioms truth_181_count
#print axioms truth_182_count
#print axioms truth_183_count
#print axioms truth_183_horn
#print axioms truth_184_count
#print axioms truth_185_count
#print axioms truth_186_count
#print axioms truth_187_count
#print axioms truth_188_count
#print axioms truth_189_count
#print axioms truth_190_count
#print axioms truth_191_count
#print axioms truth_191_horn
#print axioms truth_192_count
#print axioms truth_193_count
#print axioms truth_194_count
#print axioms truth_195_count
#print axioms truth_196_count
#print axioms truth_197_count
#print axioms truth_198_count
#print axioms truth_199_count
#print axioms truth_200_count
#print axioms truth_201_count
#print axioms truth_202_count
#print axioms truth_203_count
#print axioms truth_204_count
#print axioms truth_205_count
#print axioms truth_206_count
#print axioms truth_207_count
#print axioms truth_208_count
#print axioms truth_209_count
#print axioms truth_210_count
#print axioms truth_211_count
#print axioms truth_212_count
#print axioms truth_213_count
#print axioms truth_214_count
#print axioms truth_215_count
#print axioms truth_215_horn
#print axioms truth_216_count
#print axioms truth_217_count
#print axioms truth_218_count
#print axioms truth_219_count
#print axioms truth_220_count
#print axioms truth_221_count
#print axioms truth_222_count
#print axioms truth_223_count
#print axioms truth_223_horn
#print axioms truth_224_count
#print axioms truth_225_count
#print axioms truth_226_count
#print axioms truth_227_count
#print axioms truth_228_count
#print axioms truth_229_count
#print axioms truth_230_count
#print axioms truth_231_count
#print axioms truth_232_count
#print axioms truth_233_count
#print axioms truth_234_count
#print axioms truth_235_count
#print axioms truth_236_count
#print axioms truth_237_count
#print axioms truth_238_count
#print axioms truth_239_count
#print axioms truth_240_count
#print axioms truth_241_count
#print axioms truth_242_count
#print axioms truth_243_count
#print axioms truth_244_count
#print axioms truth_245_count
#print axioms truth_246_count
#print axioms truth_247_count
#print axioms truth_247_horn
#print axioms truth_248_count
#print axioms truth_249_count
#print axioms truth_250_count
#print axioms truth_251_count
#print axioms truth_252_count
#print axioms truth_253_count
#print axioms truth_254_count
#print axioms truth_255_count
#print axioms truth_255_horn
#print axioms horn_rand_00_horn
#print axioms horn_rand_01_horn
#print axioms horn_rand_02_horn
#print axioms horn_rand_03_horn
#print axioms horn_rand_04_horn
#print axioms horn_rand_05_horn
#print axioms horn_rand_06_horn
#print axioms horn_rand_07_horn
#print axioms horn_rand_08_horn
#print axioms horn_rand_09_horn
#print axioms horn_rand_10_horn
#print axioms horn_rand_11_horn
#print axioms horn_rand_12_horn
#print axioms horn_rand_13_horn
#print axioms horn_rand_14_horn
#print axioms horn_rand_15_horn
#print axioms horn_rand_16_horn
#print axioms horn_rand_17_horn
#print axioms horn_rand_18_horn
#print axioms horn_rand_19_horn
#print axioms horn_rand_20_horn
#print axioms horn_rand_21_horn
#print axioms horn_rand_22_horn
#print axioms horn_rand_23_horn
#print axioms horn_rand_24_horn
#print axioms horn_rand_25_horn
#print axioms horn_rand_26_horn
#print axioms horn_rand_27_horn
#print axioms horn_rand_28_horn
#print axioms horn_rand_29_horn
#print axioms horn_rand_30_horn
#print axioms horn_rand_31_horn
#print axioms horn_rand_32_horn
#print axioms horn_rand_33_horn
#print axioms horn_rand_34_horn
#print axioms horn_rand_35_horn
#print axioms horn_rand_36_horn
#print axioms horn_rand_37_horn
#print axioms horn_rand_38_horn
#print axioms horn_rand_39_horn
#print axioms horn_rand_40_horn
#print axioms horn_rand_41_horn
#print axioms horn_rand_42_horn
#print axioms horn_rand_43_horn
#print axioms horn_rand_44_horn
#print axioms horn_rand_45_horn
#print axioms horn_rand_46_horn
#print axioms horn_rand_47_horn
#print axioms horn_rand_48_horn
#print axioms horn_rand_49_horn
#print axioms horn_rand_50_horn
#print axioms horn_rand_51_horn
#print axioms horn_rand_52_horn
#print axioms horn_rand_53_horn
#print axioms horn_rand_54_horn
#print axioms horn_rand_55_horn
#print axioms horn_rand_56_horn
#print axioms horn_rand_57_horn
#print axioms horn_rand_58_horn
#print axioms horn_rand_59_horn
#print axioms horn_rand_60_horn
#print axioms horn_rand_61_horn
#print axioms horn_rand_62_horn
#print axioms horn_rand_63_horn
#print axioms empty_zero_horn
#print axioms contradiction_zero_horn
#print axioms or3_normalized
#print axioms or3_checked_mask
#print axioms or3_marked_mass
#print axioms unique3_normalized
#print axioms unique3_checked_mask
#print axioms unique3_marked_mass
#print axioms unsat2_normalized
#print axioms unsat2_checked_mask
#print axioms unsat2_marked_mass
#print axioms mixed_normalized
#print axioms mixed_checked_mask
#print axioms mixed_marked_mass
end AXIOM.Hpoly.Audit
