import AmplificationOracle
open AXIOM.Hpoly AXIOM.Hpoly.OracleAmplification
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000
namespace AXIOM.OracleCases
def f0 : Formula := ⟨0,[]⟩
theorem count_0 : countModels f0 = 1 ∧ countUnmarked f0 = 0 := by decide
theorem probability_0_0 : numerator (countModels f0) (countUnmarked f0) 0 = 1 ∧ denominator (countModels f0) (countUnmarked f0) 0 = 1 := by decide
theorem probability_0_1 : numerator (countModels f0) (countUnmarked f0) 1 = 1 ∧ denominator (countModels f0) (countUnmarked f0) 1 = 1 := by decide
theorem probability_0_2 : numerator (countModels f0) (countUnmarked f0) 2 = 1 ∧ denominator (countModels f0) (countUnmarked f0) 2 = 1 := by decide
theorem probability_0_3 : numerator (countModels f0) (countUnmarked f0) 3 = 1 ∧ denominator (countModels f0) (countUnmarked f0) 3 = 1 := by decide
def f1 : Formula := ⟨0,[⟨[],by decide⟩]⟩
theorem count_1 : countModels f1 = 0 ∧ countUnmarked f1 = 1 := by decide
theorem probability_1_0 : numerator (countModels f1) (countUnmarked f1) 0 = 0 ∧ denominator (countModels f1) (countUnmarked f1) 0 = 1 := by decide
theorem probability_1_1 : numerator (countModels f1) (countUnmarked f1) 1 = 0 ∧ denominator (countModels f1) (countUnmarked f1) 1 = 1 := by decide
theorem probability_1_2 : numerator (countModels f1) (countUnmarked f1) 2 = 0 ∧ denominator (countModels f1) (countUnmarked f1) 2 = 1 := by decide
theorem probability_1_3 : numerator (countModels f1) (countUnmarked f1) 3 = 0 ∧ denominator (countModels f1) (countUnmarked f1) 3 = 1 := by decide
def f2 : Formula := ⟨1,[]⟩
theorem count_2 : countModels f2 = 2 ∧ countUnmarked f2 = 0 := by decide
theorem probability_2_0 : numerator (countModels f2) (countUnmarked f2) 0 = 2 ∧ denominator (countModels f2) (countUnmarked f2) 0 = 2 := by decide
theorem probability_2_1 : numerator (countModels f2) (countUnmarked f2) 1 = 8 ∧ denominator (countModels f2) (countUnmarked f2) 1 = 8 := by decide
theorem probability_2_2 : numerator (countModels f2) (countUnmarked f2) 2 = 32 ∧ denominator (countModels f2) (countUnmarked f2) 2 = 32 := by decide
theorem probability_2_3 : numerator (countModels f2) (countUnmarked f2) 3 = 128 ∧ denominator (countModels f2) (countUnmarked f2) 3 = 128 := by decide
def f3 : Formula := ⟨1,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩]⟩
theorem count_3 : countModels f3 = 1 ∧ countUnmarked f3 = 1 := by decide
theorem probability_3_0 : numerator (countModels f3) (countUnmarked f3) 0 = 1 ∧ denominator (countModels f3) (countUnmarked f3) 0 = 2 := by decide
theorem probability_3_1 : numerator (countModels f3) (countUnmarked f3) 1 = 4 ∧ denominator (countModels f3) (countUnmarked f3) 1 = 8 := by decide
theorem probability_3_2 : numerator (countModels f3) (countUnmarked f3) 2 = 16 ∧ denominator (countModels f3) (countUnmarked f3) 2 = 32 := by decide
theorem probability_3_3 : numerator (countModels f3) (countUnmarked f3) 3 = 64 ∧ denominator (countModels f3) (countUnmarked f3) 3 = 128 := by decide
def f4 : Formula := ⟨1,[⟨[⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_4 : countModels f4 = 1 ∧ countUnmarked f4 = 1 := by decide
theorem probability_4_0 : numerator (countModels f4) (countUnmarked f4) 0 = 1 ∧ denominator (countModels f4) (countUnmarked f4) 0 = 2 := by decide
theorem probability_4_1 : numerator (countModels f4) (countUnmarked f4) 1 = 4 ∧ denominator (countModels f4) (countUnmarked f4) 1 = 8 := by decide
theorem probability_4_2 : numerator (countModels f4) (countUnmarked f4) 2 = 16 ∧ denominator (countModels f4) (countUnmarked f4) 2 = 32 := by decide
theorem probability_4_3 : numerator (countModels f4) (countUnmarked f4) 3 = 64 ∧ denominator (countModels f4) (countUnmarked f4) 3 = 128 := by decide
def f5 : Formula := ⟨1,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_5 : countModels f5 = 0 ∧ countUnmarked f5 = 2 := by decide
theorem probability_5_0 : numerator (countModels f5) (countUnmarked f5) 0 = 0 ∧ denominator (countModels f5) (countUnmarked f5) 0 = 2 := by decide
theorem probability_5_1 : numerator (countModels f5) (countUnmarked f5) 1 = 0 ∧ denominator (countModels f5) (countUnmarked f5) 1 = 8 := by decide
theorem probability_5_2 : numerator (countModels f5) (countUnmarked f5) 2 = 0 ∧ denominator (countModels f5) (countUnmarked f5) 2 = 32 := by decide
theorem probability_5_3 : numerator (countModels f5) (countUnmarked f5) 3 = 0 ∧ denominator (countModels f5) (countUnmarked f5) 3 = 128 := by decide
def f6 : Formula := ⟨2,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩],by decide⟩]⟩
theorem count_6 : countModels f6 = 3 ∧ countUnmarked f6 = 1 := by decide
theorem probability_6_0 : numerator (countModels f6) (countUnmarked f6) 0 = 3 ∧ denominator (countModels f6) (countUnmarked f6) 0 = 4 := by decide
theorem probability_6_1 : numerator (countModels f6) (countUnmarked f6) 1 = 0 ∧ denominator (countModels f6) (countUnmarked f6) 1 = 64 := by decide
theorem probability_6_2 : numerator (countModels f6) (countUnmarked f6) 2 = 768 ∧ denominator (countModels f6) (countUnmarked f6) 2 = 1024 := by decide
theorem probability_6_3 : numerator (countModels f6) (countUnmarked f6) 3 = 12288 ∧ denominator (countModels f6) (countUnmarked f6) 3 = 16384 := by decide
def f7 : Formula := ⟨2,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩],by decide⟩]⟩
theorem count_7 : countModels f7 = 1 ∧ countUnmarked f7 = 3 := by decide
theorem probability_7_0 : numerator (countModels f7) (countUnmarked f7) 0 = 1 ∧ denominator (countModels f7) (countUnmarked f7) 0 = 4 := by decide
theorem probability_7_1 : numerator (countModels f7) (countUnmarked f7) 1 = 64 ∧ denominator (countModels f7) (countUnmarked f7) 1 = 64 := by decide
theorem probability_7_2 : numerator (countModels f7) (countUnmarked f7) 2 = 256 ∧ denominator (countModels f7) (countUnmarked f7) 2 = 1024 := by decide
theorem probability_7_3 : numerator (countModels f7) (countUnmarked f7) 3 = 4096 ∧ denominator (countModels f7) (countUnmarked f7) 3 = 16384 := by decide
def f8 : Formula := ⟨2,[⟨[],by decide⟩]⟩
theorem count_8 : countModels f8 = 0 ∧ countUnmarked f8 = 4 := by decide
theorem probability_8_0 : numerator (countModels f8) (countUnmarked f8) 0 = 0 ∧ denominator (countModels f8) (countUnmarked f8) 0 = 4 := by decide
theorem probability_8_1 : numerator (countModels f8) (countUnmarked f8) 1 = 0 ∧ denominator (countModels f8) (countUnmarked f8) 1 = 64 := by decide
theorem probability_8_2 : numerator (countModels f8) (countUnmarked f8) 2 = 0 ∧ denominator (countModels f8) (countUnmarked f8) 2 = 1024 := by decide
theorem probability_8_3 : numerator (countModels f8) (countUnmarked f8) 3 = 0 ∧ denominator (countModels f8) (countUnmarked f8) 3 = 16384 := by decide
def f9 : Formula := ⟨2,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_9 : countModels f9 = 4 ∧ countUnmarked f9 = 0 := by decide
theorem probability_9_0 : numerator (countModels f9) (countUnmarked f9) 0 = 4 ∧ denominator (countModels f9) (countUnmarked f9) 0 = 4 := by decide
theorem probability_9_1 : numerator (countModels f9) (countUnmarked f9) 1 = 64 ∧ denominator (countModels f9) (countUnmarked f9) 1 = 64 := by decide
theorem probability_9_2 : numerator (countModels f9) (countUnmarked f9) 2 = 1024 ∧ denominator (countModels f9) (countUnmarked f9) 2 = 1024 := by decide
theorem probability_9_3 : numerator (countModels f9) (countUnmarked f9) 3 = 16384 ∧ denominator (countModels f9) (countUnmarked f9) 3 = 16384 := by decide
def f10 : Formula := ⟨3,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩
theorem count_10 : countModels f10 = 7 ∧ countUnmarked f10 = 1 := by decide
theorem probability_10_0 : numerator (countModels f10) (countUnmarked f10) 0 = 7 ∧ denominator (countModels f10) (countUnmarked f10) 0 = 8 := by decide
theorem probability_10_1 : numerator (countModels f10) (countUnmarked f10) 1 = 112 ∧ denominator (countModels f10) (countUnmarked f10) 1 = 512 := by decide
theorem probability_10_2 : numerator (countModels f10) (countUnmarked f10) 2 = 1792 ∧ denominator (countModels f10) (countUnmarked f10) 2 = 32768 := by decide
theorem probability_10_3 : numerator (countModels f10) (countUnmarked f10) 3 = 1404928 ∧ denominator (countModels f10) (countUnmarked f10) 3 = 2097152 := by decide
def f11 : Formula := ⟨3,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,false⟩,⟨⟨2,by decide⟩,false⟩],by decide⟩]⟩
theorem count_11 : countModels f11 = 4 ∧ countUnmarked f11 = 4 := by decide
theorem probability_11_0 : numerator (countModels f11) (countUnmarked f11) 0 = 4 ∧ denominator (countModels f11) (countUnmarked f11) 0 = 8 := by decide
theorem probability_11_1 : numerator (countModels f11) (countUnmarked f11) 1 = 256 ∧ denominator (countModels f11) (countUnmarked f11) 1 = 512 := by decide
theorem probability_11_2 : numerator (countModels f11) (countUnmarked f11) 2 = 16384 ∧ denominator (countModels f11) (countUnmarked f11) 2 = 32768 := by decide
theorem probability_11_3 : numerator (countModels f11) (countUnmarked f11) 3 = 1048576 ∧ denominator (countModels f11) (countUnmarked f11) 3 = 2097152 := by decide
def f12 : Formula := ⟨3,[⟨[⟨⟨0,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨2,by decide⟩,false⟩],by decide⟩]⟩
theorem count_12 : countModels f12 = 1 ∧ countUnmarked f12 = 7 := by decide
theorem probability_12_0 : numerator (countModels f12) (countUnmarked f12) 0 = 1 ∧ denominator (countModels f12) (countUnmarked f12) 0 = 8 := by decide
theorem probability_12_1 : numerator (countModels f12) (countUnmarked f12) 1 = 400 ∧ denominator (countModels f12) (countUnmarked f12) 1 = 512 := by decide
theorem probability_12_2 : numerator (countModels f12) (countUnmarked f12) 2 = 30976 ∧ denominator (countModels f12) (countUnmarked f12) 2 = 32768 := by decide
theorem probability_12_3 : numerator (countModels f12) (countUnmarked f12) 3 = 692224 ∧ denominator (countModels f12) (countUnmarked f12) 3 = 2097152 := by decide
def f13 : Formula := ⟨3,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,false⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,false⟩],by decide⟩]⟩
theorem count_13 : countModels f13 = 5 ∧ countUnmarked f13 = 3 := by decide
theorem probability_13_0 : numerator (countModels f13) (countUnmarked f13) 0 = 5 ∧ denominator (countModels f13) (countUnmarked f13) 0 = 8 := by decide
theorem probability_13_1 : numerator (countModels f13) (countUnmarked f13) 1 = 80 ∧ denominator (countModels f13) (countUnmarked f13) 1 = 512 := by decide
theorem probability_13_2 : numerator (countModels f13) (countUnmarked f13) 2 = 32000 ∧ denominator (countModels f13) (countUnmarked f13) 2 = 32768 := by decide
theorem probability_13_3 : numerator (countModels f13) (countUnmarked f13) 3 = 20480 ∧ denominator (countModels f13) (countUnmarked f13) 3 = 2097152 := by decide
def f14 : Formula := ⟨4,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨0,by decide⟩,false⟩,⟨⟨1,by decide⟩,false⟩,⟨⟨3,by decide⟩,true⟩],by decide⟩]⟩
theorem count_14 : countModels f14 = 12 ∧ countUnmarked f14 = 4 := by decide
theorem probability_14_0 : numerator (countModels f14) (countUnmarked f14) 0 = 12 ∧ denominator (countModels f14) (countUnmarked f14) 0 = 16 := by decide
theorem probability_14_1 : numerator (countModels f14) (countUnmarked f14) 1 = 0 ∧ denominator (countModels f14) (countUnmarked f14) 1 = 4096 := by decide
theorem probability_14_2 : numerator (countModels f14) (countUnmarked f14) 2 = 786432 ∧ denominator (countModels f14) (countUnmarked f14) 2 = 1048576 := by decide
theorem probability_14_3 : numerator (countModels f14) (countUnmarked f14) 3 = 201326592 ∧ denominator (countModels f14) (countUnmarked f14) 3 = 268435456 := by decide
def f15 : Formula := ⟨4,[⟨[⟨⟨0,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩
theorem count_15 : countModels f15 = 14 ∧ countUnmarked f15 = 2 := by decide
theorem probability_15_0 : numerator (countModels f15) (countUnmarked f15) 0 = 14 ∧ denominator (countModels f15) (countUnmarked f15) 0 = 16 := by decide
theorem probability_15_1 : numerator (countModels f15) (countUnmarked f15) 1 = 896 ∧ denominator (countModels f15) (countUnmarked f15) 1 = 4096 := by decide
theorem probability_15_2 : numerator (countModels f15) (countUnmarked f15) 2 = 57344 ∧ denominator (countModels f15) (countUnmarked f15) 2 = 1048576 := by decide
theorem probability_15_3 : numerator (countModels f15) (countUnmarked f15) 3 = 179830784 ∧ denominator (countModels f15) (countUnmarked f15) 3 = 268435456 := by decide
def f16 : Formula := ⟨4,[⟨[⟨⟨0,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨2,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨3,by decide⟩,false⟩],by decide⟩]⟩
theorem count_16 : countModels f16 = 1 ∧ countUnmarked f16 = 15 := by decide
theorem probability_16_0 : numerator (countModels f16) (countUnmarked f16) 0 = 1 ∧ denominator (countModels f16) (countUnmarked f16) 0 = 16 := by decide
theorem probability_16_1 : numerator (countModels f16) (countUnmarked f16) 1 = 1936 ∧ denominator (countModels f16) (countUnmarked f16) 1 = 4096 := by decide
theorem probability_16_2 : numerator (countModels f16) (countUnmarked f16) 2 = 952576 ∧ denominator (countModels f16) (countUnmarked f16) 2 = 1048576 := by decide
theorem probability_16_3 : numerator (countModels f16) (countUnmarked f16) 3 = 258052096 ∧ denominator (countModels f16) (countUnmarked f16) 3 = 268435456 := by decide
def f17 : Formula := ⟨3,[⟨[⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩
theorem count_17 : countModels f17 = 4 ∧ countUnmarked f17 = 4 := by decide
theorem probability_17_0 : numerator (countModels f17) (countUnmarked f17) 0 = 4 ∧ denominator (countModels f17) (countUnmarked f17) 0 = 8 := by decide
theorem probability_17_1 : numerator (countModels f17) (countUnmarked f17) 1 = 256 ∧ denominator (countModels f17) (countUnmarked f17) 1 = 512 := by decide
theorem probability_17_2 : numerator (countModels f17) (countUnmarked f17) 2 = 16384 ∧ denominator (countModels f17) (countUnmarked f17) 2 = 32768 := by decide
theorem probability_17_3 : numerator (countModels f17) (countUnmarked f17) 3 = 1048576 ∧ denominator (countModels f17) (countUnmarked f17) 3 = 2097152 := by decide
def f18 : Formula := ⟨3,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_18 : countModels f18 = 2 ∧ countUnmarked f18 = 6 := by decide
theorem probability_18_0 : numerator (countModels f18) (countUnmarked f18) 0 = 2 ∧ denominator (countModels f18) (countUnmarked f18) 0 = 8 := by decide
theorem probability_18_1 : numerator (countModels f18) (countUnmarked f18) 1 = 512 ∧ denominator (countModels f18) (countUnmarked f18) 1 = 512 := by decide
theorem probability_18_2 : numerator (countModels f18) (countUnmarked f18) 2 = 8192 ∧ denominator (countModels f18) (countUnmarked f18) 2 = 32768 := by decide
theorem probability_18_3 : numerator (countModels f18) (countUnmarked f18) 3 = 524288 ∧ denominator (countModels f18) (countUnmarked f18) 3 = 2097152 := by decide
def f19 : Formula := ⟨3,[⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨2,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩,⟨⟨2,by decide⟩,false⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_19 : countModels f19 = 6 ∧ countUnmarked f19 = 2 := by decide
theorem probability_19_0 : numerator (countModels f19) (countUnmarked f19) 0 = 6 ∧ denominator (countModels f19) (countUnmarked f19) 0 = 8 := by decide
theorem probability_19_1 : numerator (countModels f19) (countUnmarked f19) 1 = 0 ∧ denominator (countModels f19) (countUnmarked f19) 1 = 512 := by decide
theorem probability_19_2 : numerator (countModels f19) (countUnmarked f19) 2 = 24576 ∧ denominator (countModels f19) (countUnmarked f19) 2 = 32768 := by decide
theorem probability_19_3 : numerator (countModels f19) (countUnmarked f19) 3 = 1572864 ∧ denominator (countModels f19) (countUnmarked f19) 3 = 2097152 := by decide
def f20 : Formula := ⟨4,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩,⟨⟨3,by decide⟩,false⟩,⟨⟨0,by decide⟩,true⟩],by decide⟩]⟩
theorem count_20 : countModels f20 = 8 ∧ countUnmarked f20 = 8 := by decide
theorem probability_20_0 : numerator (countModels f20) (countUnmarked f20) 0 = 8 ∧ denominator (countModels f20) (countUnmarked f20) 0 = 16 := by decide
theorem probability_20_1 : numerator (countModels f20) (countUnmarked f20) 1 = 2048 ∧ denominator (countModels f20) (countUnmarked f20) 1 = 4096 := by decide
theorem probability_20_2 : numerator (countModels f20) (countUnmarked f20) 2 = 524288 ∧ denominator (countModels f20) (countUnmarked f20) 2 = 1048576 := by decide
theorem probability_20_3 : numerator (countModels f20) (countUnmarked f20) 3 = 134217728 ∧ denominator (countModels f20) (countUnmarked f20) 3 = 268435456 := by decide
def f21 : Formula := ⟨2,[⟨[⟨⟨0,by decide⟩,true⟩],by decide⟩]⟩
theorem count_21 : countModels f21 = 2 ∧ countUnmarked f21 = 2 := by decide
theorem probability_21_0 : numerator (countModels f21) (countUnmarked f21) 0 = 2 ∧ denominator (countModels f21) (countUnmarked f21) 0 = 4 := by decide
theorem probability_21_1 : numerator (countModels f21) (countUnmarked f21) 1 = 32 ∧ denominator (countModels f21) (countUnmarked f21) 1 = 64 := by decide
theorem probability_21_2 : numerator (countModels f21) (countUnmarked f21) 2 = 512 ∧ denominator (countModels f21) (countUnmarked f21) 2 = 1024 := by decide
theorem probability_21_3 : numerator (countModels f21) (countUnmarked f21) 3 = 8192 ∧ denominator (countModels f21) (countUnmarked f21) 3 = 16384 := by decide
def f22 : Formula := ⟨2,[⟨[⟨⟨1,by decide⟩,false⟩,⟨⟨0,by decide⟩,true⟩],by decide⟩]⟩
theorem count_22 : countModels f22 = 3 ∧ countUnmarked f22 = 1 := by decide
theorem probability_22_0 : numerator (countModels f22) (countUnmarked f22) 0 = 3 ∧ denominator (countModels f22) (countUnmarked f22) 0 = 4 := by decide
theorem probability_22_1 : numerator (countModels f22) (countUnmarked f22) 1 = 0 ∧ denominator (countModels f22) (countUnmarked f22) 1 = 64 := by decide
theorem probability_22_2 : numerator (countModels f22) (countUnmarked f22) 2 = 768 ∧ denominator (countModels f22) (countUnmarked f22) 2 = 1024 := by decide
theorem probability_22_3 : numerator (countModels f22) (countUnmarked f22) 3 = 12288 ∧ denominator (countModels f22) (countUnmarked f22) 3 = 16384 := by decide
def f23 : Formula := ⟨2,[⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨0,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,true⟩],by decide⟩]⟩
theorem count_23 : countModels f23 = 2 ∧ countUnmarked f23 = 2 := by decide
theorem probability_23_0 : numerator (countModels f23) (countUnmarked f23) 0 = 2 ∧ denominator (countModels f23) (countUnmarked f23) 0 = 4 := by decide
theorem probability_23_1 : numerator (countModels f23) (countUnmarked f23) 1 = 32 ∧ denominator (countModels f23) (countUnmarked f23) 1 = 64 := by decide
theorem probability_23_2 : numerator (countModels f23) (countUnmarked f23) 2 = 512 ∧ denominator (countModels f23) (countUnmarked f23) 2 = 1024 := by decide
theorem probability_23_3 : numerator (countModels f23) (countUnmarked f23) 3 = 8192 ∧ denominator (countModels f23) (countUnmarked f23) 3 = 16384 := by decide
def f24 : Formula := ⟨4,[⟨[⟨⟨3,by decide⟩,false⟩,⟨⟨2,by decide⟩,false⟩,⟨⟨1,by decide⟩,false⟩],by decide⟩]⟩
theorem count_24 : countModels f24 = 14 ∧ countUnmarked f24 = 2 := by decide
theorem probability_24_0 : numerator (countModels f24) (countUnmarked f24) 0 = 14 ∧ denominator (countModels f24) (countUnmarked f24) 0 = 16 := by decide
theorem probability_24_1 : numerator (countModels f24) (countUnmarked f24) 1 = 896 ∧ denominator (countModels f24) (countUnmarked f24) 1 = 4096 := by decide
theorem probability_24_2 : numerator (countModels f24) (countUnmarked f24) 2 = 57344 ∧ denominator (countModels f24) (countUnmarked f24) 2 = 1048576 := by decide
theorem probability_24_3 : numerator (countModels f24) (countUnmarked f24) 3 = 179830784 ∧ denominator (countModels f24) (countUnmarked f24) 3 = 268435456 := by decide
def f25 : Formula := ⟨3,[⟨[⟨⟨2,by decide⟩,true⟩,⟨⟨1,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,false⟩,⟨⟨2,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩],by decide⟩]⟩
theorem count_25 : countModels f25 = 5 ∧ countUnmarked f25 = 3 := by decide
theorem probability_25_0 : numerator (countModels f25) (countUnmarked f25) 0 = 5 ∧ denominator (countModels f25) (countUnmarked f25) 0 = 8 := by decide
theorem probability_25_1 : numerator (countModels f25) (countUnmarked f25) 1 = 80 ∧ denominator (countModels f25) (countUnmarked f25) 1 = 512 := by decide
theorem probability_25_2 : numerator (countModels f25) (countUnmarked f25) 2 = 32000 ∧ denominator (countModels f25) (countUnmarked f25) 2 = 32768 := by decide
theorem probability_25_3 : numerator (countModels f25) (countUnmarked f25) 3 = 20480 ∧ denominator (countModels f25) (countUnmarked f25) 3 = 2097152 := by decide
def f26 : Formula := ⟨3,[⟨[⟨⟨2,by decide⟩,true⟩],by decide⟩,⟨[⟨⟨1,by decide⟩,true⟩,⟨⟨0,by decide⟩,false⟩,⟨⟨2,by decide⟩,true⟩],by decide⟩]⟩
theorem count_26 : countModels f26 = 4 ∧ countUnmarked f26 = 4 := by decide
theorem probability_26_0 : numerator (countModels f26) (countUnmarked f26) 0 = 4 ∧ denominator (countModels f26) (countUnmarked f26) 0 = 8 := by decide
theorem probability_26_1 : numerator (countModels f26) (countUnmarked f26) 1 = 256 ∧ denominator (countModels f26) (countUnmarked f26) 1 = 512 := by decide
theorem probability_26_2 : numerator (countModels f26) (countUnmarked f26) 2 = 16384 ∧ denominator (countModels f26) (countUnmarked f26) 2 = 32768 := by decide
theorem probability_26_3 : numerator (countModels f26) (countUnmarked f26) 3 = 1048576 ∧ denominator (countModels f26) (countUnmarked f26) 3 = 2097152 := by decide
end AXIOM.OracleCases
