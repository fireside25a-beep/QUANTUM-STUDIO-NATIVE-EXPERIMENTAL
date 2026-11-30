import Lean
namespace AXIOM.Hpoly.Local
set_option maxRecDepth 4096
set_option maxHeartbeats 0
def members (t mask : Nat) : List Nat :=
  (List.range (2^t)).filter (fun x => mask.testBit x)
def closed (t mask : Nat) : Bool :=
  let xs := members t mask
  xs.all (fun x => xs.all (fun y => xs.all (fun z => mask.testBit ((x ^^^ y) ^^^ z))))
def cls (t mask : Nat) : Nat :=
  if mask = 0 then 0 else if closed t mask then 1 else 2
def parity (t h x : Nat) : Bool :=
  (List.range t).foldl (fun acc i => xor acc (h.testBit i && x.testBit i)) false
def equivalent (t mask : Nat) (rows : List (Nat × Bool)) : Bool :=
  (List.range (2^t)).all (fun x =>
    mask.testBit x == rows.all (fun r => parity t r.1 x == r.2))
theorem classification_0_0 : cls 0 0 = 0 := by decide
theorem encoding_0_0 : equivalent 0 0 [(0, true)] = true := by decide
theorem classification_0_1 : cls 0 1 = 1 := by decide
theorem encoding_0_1 : equivalent 0 1 [] = true := by decide
theorem classification_1_0 : cls 1 0 = 0 := by decide
theorem encoding_1_0 : equivalent 1 0 [(0, true)] = true := by decide
theorem classification_1_1 : cls 1 1 = 1 := by decide
theorem encoding_1_1 : equivalent 1 1 [(1, false)] = true := by decide
theorem classification_1_2 : cls 1 2 = 1 := by decide
theorem encoding_1_2 : equivalent 1 2 [(1, true)] = true := by decide
theorem classification_1_3 : cls 1 3 = 1 := by decide
theorem encoding_1_3 : equivalent 1 3 [] = true := by decide
theorem classification_2_0 : cls 2 0 = 0 := by decide
theorem encoding_2_0 : equivalent 2 0 [(0, true)] = true := by decide
theorem classification_2_1 : cls 2 1 = 1 := by decide
theorem encoding_2_1 : equivalent 2 1 [(1, false), (2, false), (3, false)] = true := by decide
theorem classification_2_2 : cls 2 2 = 1 := by decide
theorem encoding_2_2 : equivalent 2 2 [(1, true), (2, false), (3, true)] = true := by decide
theorem classification_2_3 : cls 2 3 = 1 := by decide
theorem encoding_2_3 : equivalent 2 3 [(2, false)] = true := by decide
theorem classification_2_4 : cls 2 4 = 1 := by decide
theorem encoding_2_4 : equivalent 2 4 [(1, false), (2, true), (3, true)] = true := by decide
theorem classification_2_5 : cls 2 5 = 1 := by decide
theorem encoding_2_5 : equivalent 2 5 [(1, false)] = true := by decide
theorem classification_2_6 : cls 2 6 = 1 := by decide
theorem encoding_2_6 : equivalent 2 6 [(3, true)] = true := by decide
theorem classification_2_7 : cls 2 7 = 2 := by decide
theorem classification_2_8 : cls 2 8 = 1 := by decide
theorem encoding_2_8 : equivalent 2 8 [(1, true), (2, true), (3, false)] = true := by decide
theorem classification_2_9 : cls 2 9 = 1 := by decide
theorem encoding_2_9 : equivalent 2 9 [(3, false)] = true := by decide
theorem classification_2_10 : cls 2 10 = 1 := by decide
theorem encoding_2_10 : equivalent 2 10 [(1, true)] = true := by decide
theorem classification_2_11 : cls 2 11 = 2 := by decide
theorem classification_2_12 : cls 2 12 = 1 := by decide
theorem encoding_2_12 : equivalent 2 12 [(2, true)] = true := by decide
theorem classification_2_13 : cls 2 13 = 2 := by decide
theorem classification_2_14 : cls 2 14 = 2 := by decide
theorem classification_2_15 : cls 2 15 = 1 := by decide
theorem encoding_2_15 : equivalent 2 15 [] = true := by decide
theorem classification_3_0 : cls 3 0 = 0 := by decide
theorem encoding_3_0 : equivalent 3 0 [(0, true)] = true := by decide
theorem classification_3_1 : cls 3 1 = 1 := by decide
theorem encoding_3_1 : equivalent 3 1 [(1, false), (2, false), (3, false), (4, false), (5, false), (6, false), (7, false)] = true := by decide
theorem classification_3_2 : cls 3 2 = 1 := by decide
theorem encoding_3_2 : equivalent 3 2 [(1, true), (2, false), (3, true), (4, false), (5, true), (6, false), (7, true)] = true := by decide
theorem classification_3_3 : cls 3 3 = 1 := by decide
theorem encoding_3_3 : equivalent 3 3 [(2, false), (4, false), (6, false)] = true := by decide
theorem classification_3_4 : cls 3 4 = 1 := by decide
theorem encoding_3_4 : equivalent 3 4 [(1, false), (2, true), (3, true), (4, false), (5, false), (6, true), (7, true)] = true := by decide
theorem classification_3_5 : cls 3 5 = 1 := by decide
theorem encoding_3_5 : equivalent 3 5 [(1, false), (4, false), (5, false)] = true := by decide
theorem classification_3_6 : cls 3 6 = 1 := by decide
theorem encoding_3_6 : equivalent 3 6 [(3, true), (4, false), (7, true)] = true := by decide
theorem classification_3_7 : cls 3 7 = 2 := by decide
theorem classification_3_8 : cls 3 8 = 1 := by decide
theorem encoding_3_8 : equivalent 3 8 [(1, true), (2, true), (3, false), (4, false), (5, true), (6, true), (7, false)] = true := by decide
theorem classification_3_9 : cls 3 9 = 1 := by decide
theorem encoding_3_9 : equivalent 3 9 [(3, false), (4, false), (7, false)] = true := by decide
theorem classification_3_10 : cls 3 10 = 1 := by decide
theorem encoding_3_10 : equivalent 3 10 [(1, true), (4, false), (5, true)] = true := by decide
theorem classification_3_11 : cls 3 11 = 2 := by decide
theorem classification_3_12 : cls 3 12 = 1 := by decide
theorem encoding_3_12 : equivalent 3 12 [(2, true), (4, false), (6, true)] = true := by decide
theorem classification_3_13 : cls 3 13 = 2 := by decide
theorem classification_3_14 : cls 3 14 = 2 := by decide
theorem classification_3_15 : cls 3 15 = 1 := by decide
theorem encoding_3_15 : equivalent 3 15 [(4, false)] = true := by decide
theorem classification_3_16 : cls 3 16 = 1 := by decide
theorem encoding_3_16 : equivalent 3 16 [(1, false), (2, false), (3, false), (4, true), (5, true), (6, true), (7, true)] = true := by decide
theorem classification_3_17 : cls 3 17 = 1 := by decide
theorem encoding_3_17 : equivalent 3 17 [(1, false), (2, false), (3, false)] = true := by decide
theorem classification_3_18 : cls 3 18 = 1 := by decide
theorem encoding_3_18 : equivalent 3 18 [(2, false), (5, true), (7, true)] = true := by decide
theorem classification_3_19 : cls 3 19 = 2 := by decide
theorem classification_3_20 : cls 3 20 = 1 := by decide
theorem encoding_3_20 : equivalent 3 20 [(1, false), (6, true), (7, true)] = true := by decide
theorem classification_3_21 : cls 3 21 = 2 := by decide
theorem classification_3_22 : cls 3 22 = 2 := by decide
theorem classification_3_23 : cls 3 23 = 2 := by decide
theorem classification_3_24 : cls 3 24 = 1 := by decide
theorem encoding_3_24 : equivalent 3 24 [(3, false), (5, true), (6, true)] = true := by decide
theorem classification_3_25 : cls 3 25 = 2 := by decide
theorem classification_3_26 : cls 3 26 = 2 := by decide
theorem classification_3_27 : cls 3 27 = 2 := by decide
theorem classification_3_28 : cls 3 28 = 2 := by decide
theorem classification_3_29 : cls 3 29 = 2 := by decide
theorem classification_3_30 : cls 3 30 = 2 := by decide
theorem classification_3_31 : cls 3 31 = 2 := by decide
theorem classification_3_32 : cls 3 32 = 1 := by decide
theorem encoding_3_32 : equivalent 3 32 [(1, true), (2, false), (3, true), (4, true), (5, false), (6, true), (7, false)] = true := by decide
theorem classification_3_33 : cls 3 33 = 1 := by decide
theorem encoding_3_33 : equivalent 3 33 [(2, false), (5, false), (7, false)] = true := by decide
theorem classification_3_34 : cls 3 34 = 1 := by decide
theorem encoding_3_34 : equivalent 3 34 [(1, true), (2, false), (3, true)] = true := by decide
theorem classification_3_35 : cls 3 35 = 2 := by decide
theorem classification_3_36 : cls 3 36 = 1 := by decide
theorem encoding_3_36 : equivalent 3 36 [(3, true), (5, false), (6, true)] = true := by decide
theorem classification_3_37 : cls 3 37 = 2 := by decide
theorem classification_3_38 : cls 3 38 = 2 := by decide
theorem classification_3_39 : cls 3 39 = 2 := by decide
theorem classification_3_40 : cls 3 40 = 1 := by decide
theorem encoding_3_40 : equivalent 3 40 [(1, true), (6, true), (7, false)] = true := by decide
theorem classification_3_41 : cls 3 41 = 2 := by decide
theorem classification_3_42 : cls 3 42 = 2 := by decide
theorem classification_3_43 : cls 3 43 = 2 := by decide
theorem classification_3_44 : cls 3 44 = 2 := by decide
theorem classification_3_45 : cls 3 45 = 2 := by decide
theorem classification_3_46 : cls 3 46 = 2 := by decide
theorem classification_3_47 : cls 3 47 = 2 := by decide
theorem classification_3_48 : cls 3 48 = 1 := by decide
theorem encoding_3_48 : equivalent 3 48 [(2, false), (4, true), (6, true)] = true := by decide
theorem classification_3_49 : cls 3 49 = 2 := by decide
theorem classification_3_50 : cls 3 50 = 2 := by decide
theorem classification_3_51 : cls 3 51 = 1 := by decide
theorem encoding_3_51 : equivalent 3 51 [(2, false)] = true := by decide
theorem classification_3_52 : cls 3 52 = 2 := by decide
theorem classification_3_53 : cls 3 53 = 2 := by decide
theorem classification_3_54 : cls 3 54 = 2 := by decide
theorem classification_3_55 : cls 3 55 = 2 := by decide
theorem classification_3_56 : cls 3 56 = 2 := by decide
theorem classification_3_57 : cls 3 57 = 2 := by decide
theorem classification_3_58 : cls 3 58 = 2 := by decide
theorem classification_3_59 : cls 3 59 = 2 := by decide
theorem classification_3_60 : cls 3 60 = 1 := by decide
theorem encoding_3_60 : equivalent 3 60 [(6, true)] = true := by decide
theorem classification_3_61 : cls 3 61 = 2 := by decide
theorem classification_3_62 : cls 3 62 = 2 := by decide
theorem classification_3_63 : cls 3 63 = 2 := by decide
theorem classification_3_64 : cls 3 64 = 1 := by decide
theorem encoding_3_64 : equivalent 3 64 [(1, false), (2, true), (3, true), (4, true), (5, true), (6, false), (7, false)] = true := by decide
theorem classification_3_65 : cls 3 65 = 1 := by decide
theorem encoding_3_65 : equivalent 3 65 [(1, false), (6, false), (7, false)] = true := by decide
theorem classification_3_66 : cls 3 66 = 1 := by decide
theorem encoding_3_66 : equivalent 3 66 [(3, true), (5, true), (6, false)] = true := by decide
theorem classification_3_67 : cls 3 67 = 2 := by decide
theorem classification_3_68 : cls 3 68 = 1 := by decide
theorem encoding_3_68 : equivalent 3 68 [(1, false), (2, true), (3, true)] = true := by decide
theorem classification_3_69 : cls 3 69 = 2 := by decide
theorem classification_3_70 : cls 3 70 = 2 := by decide
theorem classification_3_71 : cls 3 71 = 2 := by decide
theorem classification_3_72 : cls 3 72 = 1 := by decide
theorem encoding_3_72 : equivalent 3 72 [(2, true), (5, true), (7, false)] = true := by decide
theorem classification_3_73 : cls 3 73 = 2 := by decide
theorem classification_3_74 : cls 3 74 = 2 := by decide
theorem classification_3_75 : cls 3 75 = 2 := by decide
theorem classification_3_76 : cls 3 76 = 2 := by decide
theorem classification_3_77 : cls 3 77 = 2 := by decide
theorem classification_3_78 : cls 3 78 = 2 := by decide
theorem classification_3_79 : cls 3 79 = 2 := by decide
theorem classification_3_80 : cls 3 80 = 1 := by decide
theorem encoding_3_80 : equivalent 3 80 [(1, false), (4, true), (5, true)] = true := by decide
theorem classification_3_81 : cls 3 81 = 2 := by decide
theorem classification_3_82 : cls 3 82 = 2 := by decide
theorem classification_3_83 : cls 3 83 = 2 := by decide
theorem classification_3_84 : cls 3 84 = 2 := by decide
theorem classification_3_85 : cls 3 85 = 1 := by decide
theorem encoding_3_85 : equivalent 3 85 [(1, false)] = true := by decide
theorem classification_3_86 : cls 3 86 = 2 := by decide
theorem classification_3_87 : cls 3 87 = 2 := by decide
theorem classification_3_88 : cls 3 88 = 2 := by decide
theorem classification_3_89 : cls 3 89 = 2 := by decide
theorem classification_3_90 : cls 3 90 = 1 := by decide
theorem encoding_3_90 : equivalent 3 90 [(5, true)] = true := by decide
theorem classification_3_91 : cls 3 91 = 2 := by decide
theorem classification_3_92 : cls 3 92 = 2 := by decide
theorem classification_3_93 : cls 3 93 = 2 := by decide
theorem classification_3_94 : cls 3 94 = 2 := by decide
theorem classification_3_95 : cls 3 95 = 2 := by decide
theorem classification_3_96 : cls 3 96 = 1 := by decide
theorem encoding_3_96 : equivalent 3 96 [(3, true), (4, true), (7, false)] = true := by decide
theorem classification_3_97 : cls 3 97 = 2 := by decide
theorem classification_3_98 : cls 3 98 = 2 := by decide
theorem classification_3_99 : cls 3 99 = 2 := by decide
theorem classification_3_100 : cls 3 100 = 2 := by decide
theorem classification_3_101 : cls 3 101 = 2 := by decide
theorem classification_3_102 : cls 3 102 = 1 := by decide
theorem encoding_3_102 : equivalent 3 102 [(3, true)] = true := by decide
theorem classification_3_103 : cls 3 103 = 2 := by decide
theorem classification_3_104 : cls 3 104 = 2 := by decide
theorem classification_3_105 : cls 3 105 = 1 := by decide
theorem encoding_3_105 : equivalent 3 105 [(7, false)] = true := by decide
theorem classification_3_106 : cls 3 106 = 2 := by decide
theorem classification_3_107 : cls 3 107 = 2 := by decide
theorem classification_3_108 : cls 3 108 = 2 := by decide
theorem classification_3_109 : cls 3 109 = 2 := by decide
theorem classification_3_110 : cls 3 110 = 2 := by decide
theorem classification_3_111 : cls 3 111 = 2 := by decide
theorem classification_3_112 : cls 3 112 = 2 := by decide
theorem classification_3_113 : cls 3 113 = 2 := by decide
theorem classification_3_114 : cls 3 114 = 2 := by decide
theorem classification_3_115 : cls 3 115 = 2 := by decide
theorem classification_3_116 : cls 3 116 = 2 := by decide
theorem classification_3_117 : cls 3 117 = 2 := by decide
theorem classification_3_118 : cls 3 118 = 2 := by decide
theorem classification_3_119 : cls 3 119 = 2 := by decide
theorem classification_3_120 : cls 3 120 = 2 := by decide
theorem classification_3_121 : cls 3 121 = 2 := by decide
theorem classification_3_122 : cls 3 122 = 2 := by decide
theorem classification_3_123 : cls 3 123 = 2 := by decide
theorem classification_3_124 : cls 3 124 = 2 := by decide
theorem classification_3_125 : cls 3 125 = 2 := by decide
theorem classification_3_126 : cls 3 126 = 2 := by decide
theorem classification_3_127 : cls 3 127 = 2 := by decide
theorem classification_3_128 : cls 3 128 = 1 := by decide
theorem encoding_3_128 : equivalent 3 128 [(1, true), (2, true), (3, false), (4, true), (5, false), (6, false), (7, true)] = true := by decide
theorem classification_3_129 : cls 3 129 = 1 := by decide
theorem encoding_3_129 : equivalent 3 129 [(3, false), (5, false), (6, false)] = true := by decide
theorem classification_3_130 : cls 3 130 = 1 := by decide
theorem encoding_3_130 : equivalent 3 130 [(1, true), (6, false), (7, true)] = true := by decide
theorem classification_3_131 : cls 3 131 = 2 := by decide
theorem classification_3_132 : cls 3 132 = 1 := by decide
theorem encoding_3_132 : equivalent 3 132 [(2, true), (5, false), (7, true)] = true := by decide
theorem classification_3_133 : cls 3 133 = 2 := by decide
theorem classification_3_134 : cls 3 134 = 2 := by decide
theorem classification_3_135 : cls 3 135 = 2 := by decide
theorem classification_3_136 : cls 3 136 = 1 := by decide
theorem encoding_3_136 : equivalent 3 136 [(1, true), (2, true), (3, false)] = true := by decide
theorem classification_3_137 : cls 3 137 = 2 := by decide
theorem classification_3_138 : cls 3 138 = 2 := by decide
theorem classification_3_139 : cls 3 139 = 2 := by decide
theorem classification_3_140 : cls 3 140 = 2 := by decide
theorem classification_3_141 : cls 3 141 = 2 := by decide
theorem classification_3_142 : cls 3 142 = 2 := by decide
theorem classification_3_143 : cls 3 143 = 2 := by decide
theorem classification_3_144 : cls 3 144 = 1 := by decide
theorem encoding_3_144 : equivalent 3 144 [(3, false), (4, true), (7, true)] = true := by decide
theorem classification_3_145 : cls 3 145 = 2 := by decide
theorem classification_3_146 : cls 3 146 = 2 := by decide
theorem classification_3_147 : cls 3 147 = 2 := by decide
theorem classification_3_148 : cls 3 148 = 2 := by decide
theorem classification_3_149 : cls 3 149 = 2 := by decide
theorem classification_3_150 : cls 3 150 = 1 := by decide
theorem encoding_3_150 : equivalent 3 150 [(7, true)] = true := by decide
theorem classification_3_151 : cls 3 151 = 2 := by decide
theorem classification_3_152 : cls 3 152 = 2 := by decide
theorem classification_3_153 : cls 3 153 = 1 := by decide
theorem encoding_3_153 : equivalent 3 153 [(3, false)] = true := by decide
theorem classification_3_154 : cls 3 154 = 2 := by decide
theorem classification_3_155 : cls 3 155 = 2 := by decide
theorem classification_3_156 : cls 3 156 = 2 := by decide
theorem classification_3_157 : cls 3 157 = 2 := by decide
theorem classification_3_158 : cls 3 158 = 2 := by decide
theorem classification_3_159 : cls 3 159 = 2 := by decide
theorem classification_3_160 : cls 3 160 = 1 := by decide
theorem encoding_3_160 : equivalent 3 160 [(1, true), (4, true), (5, false)] = true := by decide
theorem classification_3_161 : cls 3 161 = 2 := by decide
theorem classification_3_162 : cls 3 162 = 2 := by decide
theorem classification_3_163 : cls 3 163 = 2 := by decide
theorem classification_3_164 : cls 3 164 = 2 := by decide
theorem classification_3_165 : cls 3 165 = 1 := by decide
theorem encoding_3_165 : equivalent 3 165 [(5, false)] = true := by decide
theorem classification_3_166 : cls 3 166 = 2 := by decide
theorem classification_3_167 : cls 3 167 = 2 := by decide
theorem classification_3_168 : cls 3 168 = 2 := by decide
theorem classification_3_169 : cls 3 169 = 2 := by decide
theorem classification_3_170 : cls 3 170 = 1 := by decide
theorem encoding_3_170 : equivalent 3 170 [(1, true)] = true := by decide
theorem classification_3_171 : cls 3 171 = 2 := by decide
theorem classification_3_172 : cls 3 172 = 2 := by decide
theorem classification_3_173 : cls 3 173 = 2 := by decide
theorem classification_3_174 : cls 3 174 = 2 := by decide
theorem classification_3_175 : cls 3 175 = 2 := by decide
theorem classification_3_176 : cls 3 176 = 2 := by decide
theorem classification_3_177 : cls 3 177 = 2 := by decide
theorem classification_3_178 : cls 3 178 = 2 := by decide
theorem classification_3_179 : cls 3 179 = 2 := by decide
theorem classification_3_180 : cls 3 180 = 2 := by decide
theorem classification_3_181 : cls 3 181 = 2 := by decide
theorem classification_3_182 : cls 3 182 = 2 := by decide
theorem classification_3_183 : cls 3 183 = 2 := by decide
theorem classification_3_184 : cls 3 184 = 2 := by decide
theorem classification_3_185 : cls 3 185 = 2 := by decide
theorem classification_3_186 : cls 3 186 = 2 := by decide
theorem classification_3_187 : cls 3 187 = 2 := by decide
theorem classification_3_188 : cls 3 188 = 2 := by decide
theorem classification_3_189 : cls 3 189 = 2 := by decide
theorem classification_3_190 : cls 3 190 = 2 := by decide
theorem classification_3_191 : cls 3 191 = 2 := by decide
theorem classification_3_192 : cls 3 192 = 1 := by decide
theorem encoding_3_192 : equivalent 3 192 [(2, true), (4, true), (6, false)] = true := by decide
theorem classification_3_193 : cls 3 193 = 2 := by decide
theorem classification_3_194 : cls 3 194 = 2 := by decide
theorem classification_3_195 : cls 3 195 = 1 := by decide
theorem encoding_3_195 : equivalent 3 195 [(6, false)] = true := by decide
theorem classification_3_196 : cls 3 196 = 2 := by decide
theorem classification_3_197 : cls 3 197 = 2 := by decide
theorem classification_3_198 : cls 3 198 = 2 := by decide
theorem classification_3_199 : cls 3 199 = 2 := by decide
theorem classification_3_200 : cls 3 200 = 2 := by decide
theorem classification_3_201 : cls 3 201 = 2 := by decide
theorem classification_3_202 : cls 3 202 = 2 := by decide
theorem classification_3_203 : cls 3 203 = 2 := by decide
theorem classification_3_204 : cls 3 204 = 1 := by decide
theorem encoding_3_204 : equivalent 3 204 [(2, true)] = true := by decide
theorem classification_3_205 : cls 3 205 = 2 := by decide
theorem classification_3_206 : cls 3 206 = 2 := by decide
theorem classification_3_207 : cls 3 207 = 2 := by decide
theorem classification_3_208 : cls 3 208 = 2 := by decide
theorem classification_3_209 : cls 3 209 = 2 := by decide
theorem classification_3_210 : cls 3 210 = 2 := by decide
theorem classification_3_211 : cls 3 211 = 2 := by decide
theorem classification_3_212 : cls 3 212 = 2 := by decide
theorem classification_3_213 : cls 3 213 = 2 := by decide
theorem classification_3_214 : cls 3 214 = 2 := by decide
theorem classification_3_215 : cls 3 215 = 2 := by decide
theorem classification_3_216 : cls 3 216 = 2 := by decide
theorem classification_3_217 : cls 3 217 = 2 := by decide
theorem classification_3_218 : cls 3 218 = 2 := by decide
theorem classification_3_219 : cls 3 219 = 2 := by decide
theorem classification_3_220 : cls 3 220 = 2 := by decide
theorem classification_3_221 : cls 3 221 = 2 := by decide
theorem classification_3_222 : cls 3 222 = 2 := by decide
theorem classification_3_223 : cls 3 223 = 2 := by decide
theorem classification_3_224 : cls 3 224 = 2 := by decide
theorem classification_3_225 : cls 3 225 = 2 := by decide
theorem classification_3_226 : cls 3 226 = 2 := by decide
theorem classification_3_227 : cls 3 227 = 2 := by decide
theorem classification_3_228 : cls 3 228 = 2 := by decide
theorem classification_3_229 : cls 3 229 = 2 := by decide
theorem classification_3_230 : cls 3 230 = 2 := by decide
theorem classification_3_231 : cls 3 231 = 2 := by decide
theorem classification_3_232 : cls 3 232 = 2 := by decide
theorem classification_3_233 : cls 3 233 = 2 := by decide
theorem classification_3_234 : cls 3 234 = 2 := by decide
theorem classification_3_235 : cls 3 235 = 2 := by decide
theorem classification_3_236 : cls 3 236 = 2 := by decide
theorem classification_3_237 : cls 3 237 = 2 := by decide
theorem classification_3_238 : cls 3 238 = 2 := by decide
theorem classification_3_239 : cls 3 239 = 2 := by decide
theorem classification_3_240 : cls 3 240 = 1 := by decide
theorem encoding_3_240 : equivalent 3 240 [(4, true)] = true := by decide
theorem classification_3_241 : cls 3 241 = 2 := by decide
theorem classification_3_242 : cls 3 242 = 2 := by decide
theorem classification_3_243 : cls 3 243 = 2 := by decide
theorem classification_3_244 : cls 3 244 = 2 := by decide
theorem classification_3_245 : cls 3 245 = 2 := by decide
theorem classification_3_246 : cls 3 246 = 2 := by decide
theorem classification_3_247 : cls 3 247 = 2 := by decide
theorem classification_3_248 : cls 3 248 = 2 := by decide
theorem classification_3_249 : cls 3 249 = 2 := by decide
theorem classification_3_250 : cls 3 250 = 2 := by decide
theorem classification_3_251 : cls 3 251 = 2 := by decide
theorem classification_3_252 : cls 3 252 = 2 := by decide
theorem classification_3_253 : cls 3 253 = 2 := by decide
theorem classification_3_254 : cls 3 254 = 2 := by decide
theorem classification_3_255 : cls 3 255 = 1 := by decide
theorem encoding_3_255 : equivalent 3 255 [] = true := by decide
end AXIOM.Hpoly.Local
