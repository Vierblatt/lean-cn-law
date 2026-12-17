import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国海商法》（2025 年修订，2026-05-01 施行）第十一章 海事赔偿责任限制

《中华人民共和国海商法》已由第十四届全国人民代表大会常务委员会第十八次会议于 2025-10-28
修订通过，自 2026-05-01 起施行（中华人民共和国主席令第五十八号）。本章为第 213–224 条。

本模块只核四组可计算关系，全部以整数精确表达，不含浮点：

1. 第 219 条第 1 项、第 2 项的吨位分段赔偿限额，及其单调性与段界衔接；
2. 第 220 条旅客人身伤亡定额，与第 219 条首句的排除关系；
3. 第 219 条第 3 项、第 4 项在受偿顺位上的两种读法，及其分歧条件；
4. 第 224 条反请求抵销后责任限额的适用范围。

建模约定（均非原文，属作者沙盒设定）：

* 吨位以总吨整数计；金额以「计算单位」整数计。「计算单位」依第 306 条为国际货币基金组织
  特别提款权，其折合人民币的汇率与折算日由第 306 条另定，不在本模块。
* 第 219 条第 1 项、第 2 项的吨位区间均含本数（「300总吨至500总吨」「501总吨至2000总吨」），
  故各段下界取上一段上界，区间首尾相接，既无缝隙也无重叠。
* 不满 300 总吨的船舶、以及从事沿海作业的船舶，其限额由国务院交通运输主管部门制定并报
  国务院批准（第 219 条倒数第二款）。模型只覆盖 300 总吨及以上，对该区间以下不给出任何
  法定值，也不推定其等于邻近吨位段的数值。
* 第 220 条的「船舶证书规定的载客定额」取整数定额；证书本身是外部事实，不在本模块认定。
* 第 219 条第 3 项的按比例受偿按整数除法向下取整表示；尾差如何分配属于另需解决的问题，
  本模块不表态。
-/

namespace CnLaw.Semantics.Maritime.Limitation

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.LegalModel

/-! ## 法源对象：第 219、220、224 条逐款原文 -/

/-- 第 219 条第 1 款：计算赔偿责任限额的引导句。 -/
@[legal_source] def art219Lead : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "1"⟩,
   "除本法第二百二十条另有规定外，海事赔偿责任限制，依照下列规定计算赔偿责任限额："⟩

/-- 第 219 条第 1 款第（一）项：人身伤亡的赔偿请求。 -/
@[legal_source] def art219InjuryHead : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "1.1"⟩,
   "（一）关于人身伤亡的赔偿请求"⟩

/-- 第 219 条第 2 款：第（一）项第 1、2 目；300–500 总吨为 500000 计算单位，超过部分分段增加。 -/
@[legal_source] def art219InjuryBase : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "2"⟩,
   "1.300总吨至500总吨的船舶，赔偿责任限额为500000计算单位；\n2.超过500总吨的船舶，500总吨以下部分适用本项第1目的规定，500总吨以上的部分，应当增加下列数额："⟩

/-- 第 219 条第 3 款：501–2000 总吨每总吨增加 1000 计算单位。 -/
@[legal_source] def art219Band1 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "3"⟩,
   "501总吨至2000总吨的部分，每总吨增加1000计算单位；"⟩

/-- 第 219 条第 4 款：2001–30000 总吨每总吨增加 800 计算单位。 -/
@[legal_source] def art219Band2 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "4"⟩,
   "2001总吨至30000总吨的部分，每总吨增加800计算单位；"⟩

/-- 第 219 条第 5 款：30001–70000 总吨每总吨增加 600 计算单位。 -/
@[legal_source] def art219Band3 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "5"⟩,
   "30001总吨至70000总吨的部分，每总吨增加600计算单位；"⟩

/-- 第 219 条第 6 款：超过 70000 总吨每总吨增加 400 计算单位。 -/
@[legal_source] def art219Band4 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "6"⟩,
   "超过70000总吨的部分，每总吨增加400计算单位。"⟩

/-- 第 219 条第 6 款第（二）项：非人身伤亡的赔偿请求。 -/
@[legal_source] def art219PropertyHead : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "6.1"⟩,
   "（二）关于非人身伤亡的赔偿请求"⟩

/-- 第 219 条第 7 款：第（二）项第 1、2 目；300–500 总吨为 250000 计算单位。 -/
@[legal_source] def art219PropertyBase : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "7"⟩,
   "1.300总吨至500总吨的船舶，赔偿责任限额为250000计算单位；\n2.超过500总吨的船舶，500总吨以下部分适用本项第1目的规定，500总吨以上的部分，应当增加下列数额："⟩

/-- 第 219 条第 11 款：第（二）项末段，70000 总吨以上每总吨增加 200 计算单位。 -/
@[legal_source] def art219PropertyBands : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "11"⟩,
   "超过70000总吨的部分，每总吨增加200计算单位。"⟩

/-- 第 219 条第 11 款第（三）项：人身伤亡差额与非人身伤亡请求并列，从第二项数额中按比例受偿。 -/
@[legal_source] def art219Third : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "11.1"⟩,
   "（三）依照第一项规定的限额，不足以支付全部人身伤亡的赔偿请求的，其差额应当与非人身伤亡的赔偿请求并列，从第二项数额中按照比例受偿。"⟩

/-- 第 219 条第 11 款第（四）项：港口工程等请求优先，且不影响第三项。 -/
@[legal_source] def art219Fourth : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "11.2"⟩,
   "（四）在不影响第三项关于人身伤亡赔偿请求的情况下，就港口工程、港池、航道和助航设施的损害提出的赔偿请求，应当较第二项中的其他赔偿请求优先受偿。"⟩

/-- 第 219 条第 11 款第（五）项：救助方按 1500 总吨计算。 -/
@[legal_source] def art219Fifth : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "11.3"⟩,
   "（五）不以船舶进行救助作业或者在被救船舶上进行救助作业的海难救助方，其赔偿责任限额按照1500总吨的船舶计算。"⟩

/-- 第 219 条第 12 款：不满 300 总吨及沿海作业船舶由主管部门另定。 -/
@[legal_source] def art219Delegated : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (219 : ArticleId), "12"⟩,
   "不满300总吨的船舶，以及从事沿海作业的船舶，其赔偿责任限额由国务院交通运输主管部门制定，报国务院批准后施行。"⟩

/-- 第 220 条第 1 款：旅客限额 = 175000 计算单位 × 证书载客定额。 -/
@[legal_source] def art220 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (220 : ArticleId), "1"⟩,
   "海上旅客运输的旅客人身伤亡赔偿责任限制，按照175000计算单位乘以船舶证书规定的载客定额计算赔偿责任限额。"⟩

/-- 第 224 条第 1 款：请求与反请求相互抵销，限额只适用于差额。 -/
@[legal_source] def art224 : SourceText :=
  ⟨⟨.registered "cn_03_005", "2026-05-01", (224 : ArticleId), "1"⟩,
   "享受本章规定的责任限制的人，就同一事故向请求人提出反请求的，双方的请求金额应当相互抵销，本章规定的赔偿责任限额仅适用于两个请求金额之间的差额。"⟩
/-! ## 一、吨位分段限额（第 219 条第 1 项、第 2 项） -/

@[legal_auxiliary "整数分段增量的纯算术定义：区间 (prev, upper] 内每总吨按 rate 增加"]
def band (prev upper rate gt : Nat) : Nat := (min gt upper - prev) * rate

@[legal_auxiliary "第 219 条第 1 项分段表的纯算术取值"]
def injuryCeilingValue (gt : Nat) : Nat :=
  500000 + band 500 2000 1000 gt + band 2000 30000 800 gt + band 30000 70000 600 gt
    + (gt - 70000) * 400

@[legal_auxiliary "第 219 条第 2 项分段表的纯算术取值"]
def propertyCeilingValue (gt : Nat) : Nat :=
  250000 + band 500 2000 500 gt + band 2000 30000 400 gt + band 30000 70000 300 gt
    + (gt - 70000) * 200

@[legal_model] def injuryCeiling : LegalModel (Nat → Nat) :=
  ⟨{ source := art219InjuryBase
     methods := [.literal, .systematic]
     conclusion := "人身伤亡的赔偿限额按总吨分五段累加：基数 500000 计算单位，其后每总吨分别加 1000、800、600、400。"
     scopeNote := "只判第 219 条第 1 项；吨位不低于 300 总吨，各段区间含本数。"
     supporting :=
       [⟨art219InjuryHead, .relatedProvision, "第（一）项标题。"⟩,
        ⟨art219Band1, .relatedProvision, "501–2000 总吨段，每总吨 1000。"⟩,
        ⟨art219Band2, .relatedProvision, "2001–30000 总吨段，每总吨 800。"⟩,
        ⟨art219Band3, .relatedProvision, "30001–70000 总吨段，每总吨 600。"⟩,
        ⟨art219Band4, .relatedProvision, "70000 总吨以上段，每总吨 400。"⟩,
        ⟨art219Delegated, .relatedProvision, "不满 300 总吨由主管部门另定，不在本模型。"⟩]
     externalFacts := ["船舶总吨（整数）"] },
   injuryCeilingValue⟩

@[legal_model] def propertyCeiling : LegalModel (Nat → Nat) :=
  ⟨{ source := art219PropertyBase
     methods := [.literal, .systematic]
     conclusion := "非人身伤亡的赔偿限额按总吨分五段累加：基数 250000 计算单位，其后每总吨分别加 500、400、300、200。"
     scopeNote := "只判第 219 条第 2 项；吨位不低于 300 总吨，各段区间含本数。"
     supporting :=
       [⟨art219PropertyHead, .relatedProvision, "第（二）项标题。"⟩,
        ⟨art219PropertyBands, .relatedProvision, "末段给出 70000 总吨以上每总吨 200。"⟩,
        ⟨art219Delegated, .relatedProvision, "不满 300 总吨由主管部门另定，不在本模型。"⟩]
     externalFacts := ["船舶总吨（整数）"] },
   propertyCeilingValue⟩

@[legal_auxiliary "模型取值与分段表取值的恒等，供改写使用"]
theorem injuryCeiling_expected (gt : Nat) : injuryCeiling.expected gt = injuryCeilingValue gt := rfl

@[legal_auxiliary "模型取值与分段表取值的恒等，供改写使用"]
theorem propertyCeiling_expected (gt : Nat) : propertyCeiling.expected gt = propertyCeilingValue gt :=
  rfl

@[legal_auxiliary "第 219 条末款前的适用下限判断"]
def statutoryTonnageFloor (gt : Nat) : Prop := 300 ≤ gt

@[legal_auxiliary "纯算术分段引理：吨位不高于段下界时该段增量为 0"]
theorem band_zero (prev upper rate gt : Nat) (h : gt ≤ prev) : band prev upper rate gt = 0 := by
  unfold band
  have h1 : min gt upper ≤ prev := by omega
  rw [Nat.sub_eq_zero_of_le h1]
  exact Nat.zero_mul rate

@[legal_auxiliary "纯算术分段引理：吨位落在段内时按实际吨位计"]
theorem band_mid (prev upper rate gt : Nat) (_h1 : prev ≤ gt) (h2 : gt ≤ upper) :
    band prev upper rate gt = (gt - prev) * rate := by
  unfold band
  have h3 : min gt upper = gt := by omega
  rw [h3]

@[legal_auxiliary "纯算术分段引理：吨位超过段上界时按整段计"]
theorem band_full (prev upper rate gt : Nat) (h : upper ≤ gt) :
    band prev upper rate gt = (upper - prev) * rate := by
  unfold band
  have h1 : min gt upper = upper := by omega
  rw [h1]

@[legal_auxiliary "纯算术分段引理：段内增量随吨位单调"]
theorem band_mono (prev upper rate : Nat) {x y : Nat} (h : x ≤ y) :
    band prev upper rate x ≤ band prev upper rate y := by
  unfold band
  have hm : min x upper ≤ min y upper := by omega
  exact Nat.mul_le_mul_right _ (Nat.sub_le_sub_right hm prev)

@[legal_auxiliary "纯算术：费率加倍等价于该段增量加倍"]
theorem band_mul_two (prev upper rate gt : Nat) :
    band prev upper (rate * 2) gt = 2 * band prev upper rate gt := by
  unfold band
  rw [Nat.mul_comm rate 2, ← Nat.mul_assoc, ← Nat.mul_assoc,
    Nat.mul_comm (min gt upper - prev) 2]

/-! ### 分段表取值引理 -/

@[legal_auxiliary "第 1 项 500 总吨及以下的取值"]
theorem injuryTier1 (gt : Nat) (h : gt ≤ 500) : injuryCeilingValue gt = 500000 := by
  have e1 : band 500 2000 1000 gt = 0 := band_zero 500 2000 1000 gt h
  have e2 : band 2000 30000 800 gt = 0 := band_zero 2000 30000 800 gt (by omega)
  have e3 : band 30000 70000 600 gt = 0 := band_zero 30000 70000 600 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold injuryCeilingValue
  omega

@[legal_auxiliary "第 1 项 501–2000 总吨的取值"]
theorem injuryTier2 (gt : Nat) (h1 : 500 ≤ gt) (h2 : gt ≤ 2000) :
    injuryCeilingValue gt = 500000 + (gt - 500) * 1000 := by
  have e1 : band 500 2000 1000 gt = (gt - 500) * 1000 := band_mid 500 2000 1000 gt h1 h2
  have e2 : band 2000 30000 800 gt = 0 := band_zero 2000 30000 800 gt (by omega)
  have e3 : band 30000 70000 600 gt = 0 := band_zero 30000 70000 600 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold injuryCeilingValue
  omega

@[legal_auxiliary "第 1 项 2001–30000 总吨的取值"]
theorem injuryTier3 (gt : Nat) (h1 : 2000 ≤ gt) (h2 : gt ≤ 30000) :
    injuryCeilingValue gt = 2000000 + (gt - 2000) * 800 := by
  have e1 : band 500 2000 1000 gt = 1500000 := by
    rw [band_full 500 2000 1000 gt (by omega)]
  have e2 : band 2000 30000 800 gt = (gt - 2000) * 800 := band_mid 2000 30000 800 gt h1 h2
  have e3 : band 30000 70000 600 gt = 0 := band_zero 30000 70000 600 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold injuryCeilingValue
  omega

@[legal_auxiliary "第 1 项 30001–70000 总吨的取值"]
theorem injuryTier4 (gt : Nat) (h1 : 30000 ≤ gt) (h2 : gt ≤ 70000) :
    injuryCeilingValue gt = 24400000 + (gt - 30000) * 600 := by
  have e1 : band 500 2000 1000 gt = 1500000 := by
    rw [band_full 500 2000 1000 gt (by omega)]
  have e2 : band 2000 30000 800 gt = 22400000 := by
    rw [band_full 2000 30000 800 gt (by omega)]
  have e3 : band 30000 70000 600 gt = (gt - 30000) * 600 := band_mid 30000 70000 600 gt h1 h2
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold injuryCeilingValue
  omega

@[legal_auxiliary "第 1 项 70000 总吨以上的取值"]
theorem injuryTier5 (gt : Nat) (h : 70000 ≤ gt) :
    injuryCeilingValue gt = 48400000 + (gt - 70000) * 400 := by
  have e1 : band 500 2000 1000 gt = 1500000 := by
    rw [band_full 500 2000 1000 gt (by omega)]
  have e2 : band 2000 30000 800 gt = 22400000 := by
    rw [band_full 2000 30000 800 gt (by omega)]
  have e3 : band 30000 70000 600 gt = 24000000 := by
    rw [band_full 30000 70000 600 gt h]
  unfold injuryCeilingValue
  omega

@[legal_auxiliary "第 2 项 500 总吨及以下的取值"]
theorem propertyTier1 (gt : Nat) (h : gt ≤ 500) : propertyCeilingValue gt = 250000 := by
  have e1 : band 500 2000 500 gt = 0 := band_zero 500 2000 500 gt h
  have e2 : band 2000 30000 400 gt = 0 := band_zero 2000 30000 400 gt (by omega)
  have e3 : band 30000 70000 300 gt = 0 := band_zero 30000 70000 300 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold propertyCeilingValue
  omega

@[legal_auxiliary "第 2 项 501–2000 总吨的取值"]
theorem propertyTier2 (gt : Nat) (h1 : 500 ≤ gt) (h2 : gt ≤ 2000) :
    propertyCeilingValue gt = 250000 + (gt - 500) * 500 := by
  have e1 : band 500 2000 500 gt = (gt - 500) * 500 := band_mid 500 2000 500 gt h1 h2
  have e2 : band 2000 30000 400 gt = 0 := band_zero 2000 30000 400 gt (by omega)
  have e3 : band 30000 70000 300 gt = 0 := band_zero 30000 70000 300 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold propertyCeilingValue
  omega

@[legal_auxiliary "第 2 项 2001–30000 总吨的取值"]
theorem propertyTier3 (gt : Nat) (h1 : 2000 ≤ gt) (h2 : gt ≤ 30000) :
    propertyCeilingValue gt = 1000000 + (gt - 2000) * 400 := by
  have e1 : band 500 2000 500 gt = 750000 := by
    rw [band_full 500 2000 500 gt (by omega)]
  have e2 : band 2000 30000 400 gt = (gt - 2000) * 400 := band_mid 2000 30000 400 gt h1 h2
  have e3 : band 30000 70000 300 gt = 0 := band_zero 30000 70000 300 gt (by omega)
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold propertyCeilingValue
  omega

@[legal_auxiliary "第 2 项 30001–70000 总吨的取值"]
theorem propertyTier4 (gt : Nat) (h1 : 30000 ≤ gt) (h2 : gt ≤ 70000) :
    propertyCeilingValue gt = 12200000 + (gt - 30000) * 300 := by
  have e1 : band 500 2000 500 gt = 750000 := by
    rw [band_full 500 2000 500 gt (by omega)]
  have e2 : band 2000 30000 400 gt = 11200000 := by
    rw [band_full 2000 30000 400 gt (by omega)]
  have e3 : band 30000 70000 300 gt = (gt - 30000) * 300 := band_mid 30000 70000 300 gt h1 h2
  have e4 : gt - 70000 = 0 := Nat.sub_eq_zero_of_le (by omega)
  unfold propertyCeilingValue
  omega

@[legal_auxiliary "第 2 项 70000 总吨以上的取值"]
theorem propertyTier5 (gt : Nat) (h : 70000 ≤ gt) :
    propertyCeilingValue gt = 24200000 + (gt - 70000) * 200 := by
  have e1 : band 500 2000 500 gt = 750000 := by
    rw [band_full 500 2000 500 gt (by omega)]
  have e2 : band 2000 30000 400 gt = 11200000 := by
    rw [band_full 2000 30000 400 gt (by omega)]
  have e3 : band 30000 70000 300 gt = 12000000 := by
    rw [band_full 30000 70000 300 gt h]
  unfold propertyCeilingValue
  omega
/-! ### 绑定第 219 条的公开定理 -/

/-- 第 1 项在全吨位单调：不存在「吨位更大而限额更低」的倒挂。 -/
theorem injuryCeiling_mono {x y : Nat} (h : x ≤ y) : injuryCeiling.expected x ≤ injuryCeiling.expected y := by
  rw [injuryCeiling_expected, injuryCeiling_expected]
  have h1 : band 500 2000 1000 x ≤ band 500 2000 1000 y := band_mono 500 2000 1000 h
  have h2 : band 2000 30000 800 x ≤ band 2000 30000 800 y := band_mono 2000 30000 800 h
  have h3 : band 30000 70000 600 x ≤ band 30000 70000 600 y := band_mono 30000 70000 600 h
  have h4 : (x - 70000) * 400 ≤ (y - 70000) * 400 :=
    Nat.mul_le_mul_right _ (Nat.sub_le_sub_right h 70000)
  unfold injuryCeilingValue
  omega

/-- 第 2 项在全吨位单调。 -/
theorem propertyCeiling_mono {x y : Nat} (h : x ≤ y) : propertyCeiling.expected x ≤ propertyCeiling.expected y := by
  rw [propertyCeiling_expected, propertyCeiling_expected]
  have h1 : band 500 2000 500 x ≤ band 500 2000 500 y := band_mono 500 2000 500 h
  have h2 : band 2000 30000 400 x ≤ band 2000 30000 400 y := band_mono 2000 30000 400 h
  have h3 : band 30000 70000 300 x ≤ band 30000 70000 300 y := band_mono 30000 70000 300 h
  have h4 : (x - 70000) * 200 ≤ (y - 70000) * 200 :=
    Nat.mul_le_mul_right _ (Nat.sub_le_sub_right h 70000)
  unfold propertyCeilingValue
  omega

/-- 段界 2000 总吨的衔接：2001 比 2000 恰多一段 800，既无缝隙也无重叠。 -/
theorem injuryCeiling_contiguous_2000 :
    injuryCeiling.expected 2001 = injuryCeiling.expected 2000 + 800 := by
  rw [injuryCeiling_expected, injuryCeiling_expected]
  have a := injuryTier3 2001 (by omega) (by omega)
  have b := injuryTier3 2000 (by omega) (by omega)
  omega

/-- 段界 30000 总吨的衔接。 -/
theorem injuryCeiling_contiguous_30000 :
    injuryCeiling.expected 30001 = injuryCeiling.expected 30000 + 600 := by
  rw [injuryCeiling_expected, injuryCeiling_expected]
  have a := injuryTier4 30001 (by omega) (by omega)
  have b := injuryTier3 30000 (by omega) (by omega)
  omega

/-- 段界 70000 总吨的衔接。 -/
theorem injuryCeiling_contiguous_70000 :
    injuryCeiling.expected 70001 = injuryCeiling.expected 70000 + 400 := by
  rw [injuryCeiling_expected, injuryCeiling_expected]
  have a := injuryTier5 70001 (by omega)
  have b := injuryTier4 70000 (by omega) (by omega)
  omega

/-- 第 2 项在 2000 总吨段界的衔接。 -/
theorem propertyCeiling_contiguous_2000 :
    propertyCeiling.expected 2001 = propertyCeiling.expected 2000 + 400 := by
  rw [propertyCeiling_expected, propertyCeiling_expected]
  have a := propertyTier3 2001 (by omega) (by omega)
  have b := propertyTier3 2000 (by omega) (by omega)
  omega

/-- 第 2 项在 30000 总吨段界的衔接。 -/
theorem propertyCeiling_contiguous_30000 :
    propertyCeiling.expected 30001 = propertyCeiling.expected 30000 + 300 := by
  rw [propertyCeiling_expected, propertyCeiling_expected]
  have a := propertyTier4 30001 (by omega) (by omega)
  have b := propertyTier3 30000 (by omega) (by omega)
  omega

/-- 第 2 项在 70000 总吨段界的衔接。 -/
theorem propertyCeiling_contiguous_70000 :
    propertyCeiling.expected 70001 = propertyCeiling.expected 70000 + 200 := by
  rw [propertyCeiling_expected, propertyCeiling_expected]
  have a := propertyTier5 70001 (by omega)
  have b := propertyTier4 70000 (by omega) (by omega)
  omega

/-- 两张表在各段段首的精确值，供逐格核对。 -/
theorem injuryCeiling_at_300 : injuryCeiling.expected 300 = 500000 := by
  rw [injuryCeiling_expected]; exact injuryTier1 300 (by omega)

theorem injuryCeiling_at_500 : injuryCeiling.expected 500 = 500000 := by
  rw [injuryCeiling_expected]; exact injuryTier1 500 (by omega)

theorem injuryCeiling_at_2000 : injuryCeiling.expected 2000 = 2000000 := by
  rw [injuryCeiling_expected]
  have h := injuryTier2 2000 (by omega) (by omega); omega

theorem injuryCeiling_at_30000 : injuryCeiling.expected 30000 = 24400000 := by
  rw [injuryCeiling_expected]
  have h := injuryTier3 30000 (by omega) (by omega); omega

theorem injuryCeiling_at_70000 : injuryCeiling.expected 70000 = 48400000 := by
  rw [injuryCeiling_expected]
  have h := injuryTier4 70000 (by omega) (by omega); omega

theorem propertyCeiling_at_300 : propertyCeiling.expected 300 = 250000 := by
  rw [propertyCeiling_expected]; exact propertyTier1 300 (by omega)

theorem propertyCeiling_at_500 : propertyCeiling.expected 500 = 250000 := by
  rw [propertyCeiling_expected]; exact propertyTier1 500 (by omega)

theorem propertyCeiling_at_2000 : propertyCeiling.expected 2000 = 1000000 := by
  rw [propertyCeiling_expected]
  have h := propertyTier2 2000 (by omega) (by omega); omega

theorem propertyCeiling_at_30000 : propertyCeiling.expected 30000 = 12200000 := by
  rw [propertyCeiling_expected]
  have h := propertyTier3 30000 (by omega) (by omega); omega

theorem propertyCeiling_at_70000 : propertyCeiling.expected 70000 = 24200000 := by
  rw [propertyCeiling_expected]
  have h := propertyTier4 70000 (by omega) (by omega); omega

/-- 吨位每增加 1 总吨，第 1 项限额至多增加最高段费率 1000 计算单位。 -/
theorem injuryCeiling_step_le (gt : Nat) :
    injuryCeiling.expected (gt + 1) - injuryCeiling.expected gt ≤ 1000 := by
  rw [injuryCeiling_expected, injuryCeiling_expected]
  by_cases h500 : gt + 1 ≤ 500
  · have a := injuryTier1 (gt + 1) h500
    have b := injuryTier1 gt (by omega)
    omega
  · by_cases h2000 : gt + 1 ≤ 2000
    · have a := injuryTier2 (gt + 1) (by omega) h2000
      by_cases hs : gt ≤ 500
      · have b := injuryTier1 gt hs; omega
      · have b := injuryTier2 gt (by omega) (by omega); omega
    · by_cases h30000 : gt + 1 ≤ 30000
      · have a := injuryTier3 (gt + 1) (by omega) h30000
        by_cases hs : gt ≤ 2000
        · have b := injuryTier2 gt (by omega) hs; omega
        · have b := injuryTier3 gt (by omega) (by omega); omega
      · by_cases h70000 : gt + 1 ≤ 70000
        · have a := injuryTier4 (gt + 1) (by omega) h70000
          by_cases hs : gt ≤ 30000
          · have b := injuryTier3 gt (by omega) hs; omega
          · have b := injuryTier4 gt (by omega) (by omega); omega
        · have a := injuryTier5 (gt + 1) (by omega)
          by_cases hs : gt ≤ 70000
          · have b := injuryTier4 gt (by omega) hs; omega
          · have b := injuryTier5 gt (by omega); omega

/-- 第 219 条第 2 项的限额恰为第 1 项的一半：对全部吨位恒成立，两表倍率关系不随段变化。 -/
theorem propertyCeiling_double (gt : Nat) :
    2 * propertyCeiling.expected gt = injuryCeiling.expected gt := by
  rw [injuryCeiling_expected, propertyCeiling_expected]
  by_cases h1 : gt ≤ 500
  · have a := injuryTier1 gt h1; have b := propertyTier1 gt h1; omega
  · by_cases h2 : gt ≤ 2000
    · have a := injuryTier2 gt (by omega) h2; have b := propertyTier2 gt (by omega) h2; omega
    · by_cases h3 : gt ≤ 30000
      · have a := injuryTier3 gt (by omega) h3; have b := propertyTier3 gt (by omega) h3; omega
      · by_cases h4 : gt ≤ 70000
        · have a := injuryTier4 gt (by omega) h4; have b := propertyTier4 gt (by omega) h4; omega
        · have a := injuryTier5 gt (by omega); have b := propertyTier5 gt (by omega); omega

/-- 低于 300 总吨时，本法第 219 条不直接给出限额：该区间由国务院交通运输主管部门另定
（第 219 条倒数第二款），故第 1 项与第 2 项的分段表对该区间不成立。 -/
theorem below_300_delegated (gt : Nat) (h : gt < 300) :
    ¬ statutoryTonnageFloor gt ∧ injuryCeiling.expected gt = injuryCeilingValue gt := by
  refine ⟨?_, injuryCeiling_expected gt⟩
  unfold statutoryTonnageFloor
  omega

/-- 第 219 条第 5 项：救助方按 1500 总吨计算，人身伤亡限额为 1500000 计算单位。 -/
theorem salvor_injury : injuryCeiling.expected 1500 = 1500000 := by
  rw [injuryCeiling_expected]
  have h := injuryTier2 1500 (by omega) (by omega); omega

/-- 第 219 条第 5 项：救助方的非人身伤亡限额为 750000 计算单位。 -/
theorem salvor_property : propertyCeiling.expected 1500 = 750000 := by
  rw [propertyCeiling_expected]
  have h := propertyTier2 1500 (by omega) (by omega); omega
/-! ## 二、第 219 条第 3 项的按比例受偿 -/

/-- 第 219 条第 3 项的按比例受偿：在 total 的请求总额中，x 分得 pool * x / total。
整数除法向下取整；尾差如何分配本模块不表态。 -/
@[legal_model] def proRataShare : LegalModel (Nat → Nat → Nat → Nat) :=
  ⟨{ source := art219Third
     methods := [.literal]
     conclusion := "人身伤亡差额与非人身伤亡的赔偿请求并列，从第二项数额中按照比例受偿。"
     scopeNote := "只判按比例这一分配方式；并列主体的范围与尾差分配另核。"
     externalFacts := ["可分配数额、各笔请求金额及其总额"] },
   fun pool x total => pool * x / total⟩

@[legal_auxiliary "按比例受偿的整数除法取值，与模型取值恒等"]
theorem proRataShare_expected (pool x total : Nat) :
    proRataShare.expected pool x total = pool * x / total := rfl

@[legal_auxiliary "纯算术：无请求时按比例受偿为零"]
theorem share_zero (total : Nat) : proRataShare.expected 0 0 total = 0 := by
  rw [proRataShare_expected]; simp

@[legal_auxiliary "纯算术：请求总额恰等于可分配额时全额受偿"]
theorem share_full (pool total : Nat) (h : 0 < total) :
    proRataShare.expected pool total total = pool := by
  rw [proRataShare_expected, Nat.mul_comm]
  exact Nat.mul_div_right pool h

@[legal_auxiliary "纯算术：单笔请求所得不超过其请求金额"]
theorem share_le_claim (pool x total : Nat) (hp : pool ≤ total) :
    proRataShare.expected pool x total ≤ x := by
  rw [proRataShare_expected]
  exact Nat.div_le_of_le_mul (Nat.mul_le_mul_right x hp)

@[legal_auxiliary "纯算术：请求金额越大所得越多"]
theorem share_mono (pool total : Nat) {x y : Nat} (h : x ≤ y) :
    proRataShare.expected pool x total ≤ proRataShare.expected pool y total := by
  rw [proRataShare_expected, proRataShare_expected]
  exact Nat.div_le_div_right (Nat.mul_le_mul_left pool h)

/-- 单笔请求所得不超过可分配总额：第 3 项的按比例受偿不会超付。 -/
theorem share_le_pool (pool x total : Nat) (hx : x ≤ total) :
    proRataShare.expected pool x total ≤ pool := by
  rw [proRataShare_expected]
  apply Nat.div_le_of_le_mul
  have h1 : pool * x ≤ pool * total := Nat.mul_le_mul_left pool hx
  rw [Nat.mul_comm total pool]
  exact h1

/-! ## 三、第 220 条旅客人身伤亡定额 -/

/-- 第 220 条：海上旅客运输的旅客人身伤亡限额 = 175000 计算单位 × 证书规定的载客定额。
第 219 条首句「除本法第二百二十条另有规定外」，旅客运输不适用第 1 项的吨位分段表。 -/
@[legal_model] def passengerCeiling : LegalModel (Nat → Nat) :=
  ⟨{ source := art220
     methods := [.literal, .systematic]
     conclusion := "旅客人身伤亡限额为 175000 计算单位乘以船舶证书规定的载客定额。"
     scopeNote := "只判第 220 条的定额乘法；载客定额取自证书，是外部事实。"
     supporting := [⟨art219Lead, .relatedProvision, "第 219 条首句将第 220 条情形排除在外。"⟩]
     externalFacts := ["船舶证书载明的载客定额（整数）"] },
   fun m => 175000 * m⟩

@[legal_auxiliary "第 220 条模型取值的恒等，供改写使用"]
theorem passengerCeiling_expected (m : Nat) :
    passengerCeiling.expected m = 175000 * m := rfl

/-- 载客定额越大，旅客限额越高。 -/
theorem passengerCeiling_mono {m n : Nat} (h : m ≤ n) :
    passengerCeiling.expected m ≤ passengerCeiling.expected n := by
  rw [passengerCeiling_expected, passengerCeiling_expected]
  exact Nat.mul_le_mul_left _ h

/-- 载客 1 人时的定额值，供核对「175000 计算单位乘以载客定额」。 -/
theorem passenger_one : passengerCeiling.expected 1 = 175000 := by decide

/-! ## 四、第 219 条第 3 项与第 4 项：两种受偿读法 -/

@[legal_auxiliary "财产限额在两类受偿主体间的分配结果"]
structure Allocation where
  /-- 第 3 项人身伤亡差额所得。 -/
  injuryShare : Nat
  /-- 第 4 项港口工程、港池、航道和助航设施的损害请求所得。 -/
  portWorksShare : Nat
  /-- 第 2 项其余非人身伤亡请求所得。 -/
  othersShare : Nat
  deriving DecidableEq, Repr

/-- 读法甲：第 3 项先让差额与非人身伤亡请求并列按比例分得财产限额，余额在非人身组内
再由港口工程请求优先。依据是第 4 项明文「在不影响第三项关于人身伤亡赔偿请求的情况下」。 -/
@[legal_model] def allocateInjuryFirst : LegalModel (Nat → Nat → Nat → Nat → Allocation) :=
  ⟨{ source := art219Fourth
     methods := [.literal, .systematic]
     conclusion := "第 4 项的优先受偿以不影响第 3 项为条件，故第 3 项的并列分配先于第 4 项的优先。"
     scopeNote := "读法甲；只判第 3 项与第 4 项的先后关系，不判各笔请求的实体成立。"
     supporting := [⟨art219Third, .relatedProvision, "第 3 项确立差额并列按比例。"⟩]
     externalFacts := ["财产限额、各笔请求金额"] },
   fun pool s w o =>
     let injuryShare := pool * s / (s + w + o)
     let rest := pool - injuryShare
     let portWorksShare := min w rest
     ⟨injuryShare, portWorksShare, rest - portWorksShare⟩⟩

/-- 读法乙：港口工程请求先就财产限额优先受偿，余额再由人身伤亡差额与其他非人身伤亡请求
按比例。此读法把第 4 项的「较第二项中的其他赔偿请求优先」读成「较第二项全部请求优先」。 -/
@[legal_model] def allocatePortWorksFirst : LegalModel (Nat → Nat → Nat → Nat → Allocation) :=
  ⟨{ source := art219Fourth
     methods := [.literal]
     conclusion := "第 4 项的港口工程请求较第二项中的其他赔偿请求一律优先，包括第 3 项并列的差额。"
     scopeNote := "读法乙；与读法甲仅在港口工程请求足以占满财产限额时给出不同结果。"
     externalFacts := ["财产限额、各笔请求金额"] },
   fun pool s w o =>
     let portWorksShare := min w pool
     let rest := pool - portWorksShare
     let injuryShare := rest * s / (s + o)
     ⟨injuryShare, portWorksShare, rest - injuryShare⟩⟩

/-- 读法甲的分配总额恰等于财产限额：不产生超付。 -/
theorem allocateInjuryFirst_conserved (pool s w o : Nat) :
    let a := allocateInjuryFirst.expected pool s w o
    a.injuryShare + a.portWorksShare + a.othersShare = pool := by
  have h1 : pool * s / (s + w + o) ≤ pool :=
    share_le_pool pool s (s + w + o) (by omega)
  show pool * s / (s + w + o) + min w (pool - pool * s / (s + w + o))
      + (pool - pool * s / (s + w + o) - min w (pool - pool * s / (s + w + o))) = pool
  omega

/-- 读法乙的分配总额恰等于财产限额。 -/
theorem allocatePortWorksFirst_conserved (pool s w o : Nat) :
    let a := allocatePortWorksFirst.expected pool s w o
    a.injuryShare + a.portWorksShare + a.othersShare = pool := by
  have h2 : (pool - min w pool) * s / (s + o) ≤ pool - min w pool :=
    share_le_pool (pool - min w pool) s (s + o) (by omega)
  show (pool - min w pool) * s / (s + o) + min w pool
      + (pool - min w pool - (pool - min w pool) * s / (s + o)) = pool
  omega

/-- 分歧见证：财产限额 1000，人身伤亡差额 500，港口工程 600，其余请求 0。
读法甲按 500 : 600 给人身差额 454；读法乙先扣 600，余额 400 全归人身差额。 -/
theorem readings_diverge :
    (allocateInjuryFirst.expected 1000 500 600 0).injuryShare = 454 ∧
    (allocatePortWorksFirst.expected 1000 500 600 0).injuryShare = 400 := by
  constructor <;> decide

/-- 分歧的普遍条件：港口工程请求不少于财产限额时，读法乙使人身伤亡差额一分不得。 -/
theorem portFirst_starves_injury (pool s w o : Nat) (hw : pool ≤ w) :
    (allocatePortWorksFirst.expected pool s w o).injuryShare = 0 := by
  have hm : min w pool = pool := Nat.min_eq_right hw
  have h0 : pool - pool = 0 := Nat.sub_self pool
  show (pool - min w pool) * s / (s + o) = 0
  rw [hm, h0]
  simp

/-- 无港口工程请求时两读归并：优先受偿无对象。 -/
theorem readings_agree_without_portWorks (pool s o : Nat) :
    (allocateInjuryFirst.expected pool s 0 o).injuryShare =
      (allocatePortWorksFirst.expected pool s 0 o).injuryShare := rfl

/-! ## 五、第 224 条：反请求抵销后的限额适用范围 -/

@[legal_auxiliary "抵销后的赔付上限"]
def offsetPay (claim counter ceiling : Nat) : Nat := min (claim - counter) ceiling

@[legal_auxiliary "不作抵销、分别结算的净赔付"]
def separatePay (claim counter ceiling : Nat) : Nat := min claim ceiling - counter

/-- 第 224 条：请求与反请求相互抵销后，责任限额只适用于两个请求金额之间的差额。 -/
@[legal_model] def offsetCeiling : LegalModel (Nat → Nat → Nat → Nat) :=
  ⟨{ source := art224
     methods := [.literal]
     conclusion := "抵销后，本章的赔偿责任限额仅适用于两个请求金额之间的差额。"
     scopeNote := "只判限额适用于差额这一点；反请求是否成立、抵销的具体范围另核。"
     externalFacts := ["请求金额、反请求金额、责任限额"] },
   fun claim counter ceiling => offsetPay claim counter ceiling⟩

@[legal_auxiliary "第 224 条模型取值的恒等，供改写使用"]
theorem offsetCeiling_expected (claim counter ceiling : Nat) :
    offsetCeiling.expected claim counter ceiling = offsetPay claim counter ceiling := rfl

/-- 抵销恒不低于分别结算：第 224 条只会抬高责任人的净赔付，不会压低。 -/
theorem offset_ge_separate (claim counter ceiling : Nat) :
    separatePay claim counter ceiling ≤ offsetCeiling.expected claim counter ceiling := by
  rw [offsetCeiling_expected]
  unfold separatePay offsetPay
  by_cases h : claim ≤ counter
  · have h1 : claim - counter = 0 := Nat.sub_eq_zero_of_le h
    have h2 : min claim ceiling - counter = 0 := Nat.sub_eq_zero_of_le (by omega)
    rw [h1, h2]; simp
  · have h2 : min claim ceiling - counter = min (claim - counter) (ceiling - counter) := by omega
    rw [h2]; omega

/-- 抵销后的赔付不超过责任限额。 -/
theorem offset_le_ceiling (claim counter ceiling : Nat) :
    offsetCeiling.expected claim counter ceiling ≤ ceiling := Nat.min_le_right _ _

/-- 抵销后的赔付不超过请求净额。 -/
theorem offset_le_difference (claim counter ceiling : Nat) :
    offsetCeiling.expected claim counter ceiling ≤ claim - counter := Nat.min_le_left _ _

/-- 反请求不小于请求时，抵销后净额为零。 -/
theorem offset_zero_of_ge (claim counter ceiling : Nat) (h : claim ≤ counter) :
    offsetCeiling.expected claim counter ceiling = 0 := by
  rw [offsetCeiling_expected]
  unfold offsetPay
  rw [Nat.sub_eq_zero_of_le h]
  exact Nat.zero_min ceiling

/-- 抵销确有实益的见证：请求 1000、反请求 3、限额 100 时，抵销后赔 100，分别结算只赔 97。 -/
theorem offset_witness :
    separatePay 1000 3 100 = 97 ∧ offsetCeiling.expected 1000 3 100 = 100 := by decide

/-- 抵销实益的普遍条件：反请求不超过限额、请求足以同时覆盖反请求与限额时，抵销恒增反请求金额。 -/
theorem offset_gain (claim counter ceiling : Nat)
    (hc : counter ≤ ceiling) (h : counter + ceiling ≤ claim) :
    offsetCeiling.expected claim counter ceiling =
      separatePay claim counter ceiling + counter := by
  rw [offsetCeiling_expected]
  unfold offsetPay separatePay
  have h2 : min claim ceiling = ceiling := Nat.min_eq_right (by omega)
  have h3 : claim - counter = ceiling + (claim - counter - ceiling) := by omega
  have h4 : ceiling ≤ ceiling + (claim - counter - ceiling) := Nat.le_add_right _ _
  have h5 : ceiling - counter + counter = ceiling := Nat.sub_add_cancel hc
  rw [h2, h3, Nat.min_eq_right h4, h5]

end CnLaw.Semantics.Maritime.Limitation