package com.mdrifatdev.texcalc

data class CategoryDef(val id: String, val titleBn: String, val titleEn: String) {
    fun title(bn: Boolean) = if (bn) titleBn else titleEn
}
data class InputDef(
    val key: String,
    val labelBn: String,
    val labelEn: String,
    val unit: String = "",
    val defaultValue: Double = 0.0
) {
    fun label(bn: Boolean) = if (bn) labelBn else labelEn
}
data class CalculatorDef(
    val id: String,
    val category: String,
    val titleBn: String,
    val titleEn: String,
    val formulaBn: String = "",
    val formulaEn: String = "",
    val inputs: List<InputDef> = emptyList()
) {
    fun title(bn: Boolean) = if (bn) titleBn else titleEn
}

object Registry {
    val categories = listOf(
        CategoryDef("spinning", "স্পিনিং", "Spinning"),
        CategoryDef("weaving", "উইভিং", "Weaving"),
        CategoryDef("knitting", "নিটিং", "Knitting"),
        CategoryDef("dyeing", "ডাইং", "Dyeing"),
        CategoryDef("garments", "গার্মেন্টস", "Garments"),
        CategoryDef("ttqc", "টি.টি.কিউ.সি", "TTQC"),
        CategoryDef("converter", "কনভার্টার", "Converter"),
        CategoryDef("finishing", "ফিনিশিং", "Finishing"),
        CategoryDef("printing", "প্রিন্টিং", "Printing"),
        CategoryDef("spinning-prep", "স্পিনিং প্রিপ", "Spinning Prep"),
        CategoryDef("weaving-prep", "উইভিং প্রিপ", "Weaving Prep"),
        CategoryDef("ie", "আই.ই.", "IE")
    )

    private fun calc(id: String, category: String, bn: String, en: String, formula: String = "", inputs: List<InputDef> = emptyList()) =
        CalculatorDef(id, category, bn, en, formula, formula, inputs)

    val calculators = listOf(
        calc("sp-count","spinning","কাউন্ট কনভার্সন","Count Conversion","Tex = 590.5 / Ne; Denier = 5315 / Ne; Nm = Ne × 1.693",
            listOf(InputDef("ne","কাউন্ট","Count","Ne",30.0))),
        calc("sp-twist","spinning","টুইস্ট (TPI & TF)","Twist (TPI & TF)","TPI = TF × √Ne"),
        calc("sp-strength","spinning","স্ট্রেনথ (RKM & CSP)","Strength (RKM & CSP)","RKM = Strength × Ne × 0.0064"),
        calc("sp-production","spinning","রিং ফ্রেম প্রডাকশন","Ring Frame Production","Kg/shift = RPM × 60 × hours × efficiency × Tex / (TPI × 39.37 × 10⁶)"),
        calc("sp-quality","spinning","ড্রাফট, ব্লেন্ড ও ওয়েস্ট","Draft, Blend & Waste","Draft = delivery / feed"),
        calc("sp-roving","spinning","রোভিং হাংক ও ববিন","Roving Hank & Bobbin"),
        calc("sp-yarn-dia","spinning","সুতার ডায়ামিটার","Yarn Diameter","Diameter = 0.907 / √Ne"),
        calc("sp-traveler","spinning","ট্র্যাভেলার স্পিড","Traveler Speed","Speed = π × ring diameter × RPM / 60000"),
        calc("sp-yarn-cost","spinning","সুতার কস্টিং","Yarn Costing"),
        calc("sp-sample-count","spinning","স্যাম্পল কাউন্ট","Yarn Sample Count","Tex = weight(g) × 1000 / length(m)"),
        calc("sp-doubling","spinning","ডাবলিং কাউন্ট","Yarn Doubling"),
        calc("wv-gsm","weaving","জিএসএম ও কভার ফ্যাক্টর","GSM & Cover Factor","GSM = (EPI/warpNe + PPI/weftNe) × 23.25 × crimp",
            listOf(InputDef("epi","EPI","EPI","",100.0),InputDef("warpNe","ওয়ার্প কাউন্ট","Warp Count","Ne",30.0),InputDef("ppi","PPI","PPI","",80.0),InputDef("weftNe","ওয়েফট কাউন্ট","Weft Count","Ne",30.0),InputDef("crimp","ক্রিম্প ফ্যাক্টর","Crimp Factor","",1.05))),
        calc("wv-dimension","weaving","ওয়ার্প, ওয়েফট ও মাপ","Warp, Weft & Dimensions"),
        calc("wv-efficiency","weaving","এফিশিয়েন্সি ও প্রডাকশন","Efficiency & Production","Efficiency = actual / target × 100"),
        calc("wv-reed","weaving","রিড ও EPI","Reed & EPI"),
        calc("wv-roll","weaving","রোল লেংথ ও ওজন","Roll Length & Weight"),
        calc("wv-jacquard-size","weaving","জ্যাকার্ড ডিজাইন সাইজ","Jacquard Design Size"),
        calc("wv-jacquard-harness","weaving","জ্যাকার্ড হারনেস ফ্যাক্টর","Jacquard Harness Factors"),
        calc("wv-fabric-compare","weaving","ফ্যাব্রিক স্পেসিফিকেশন তুলনা","Fabric Specification Comparison"),
        calc("kn-gsm","knitting","জিএসএম ও লুপ ডেনসিটি","GSM & Loop Density","GSM = stitch length × course × wales"),
        calc("kn-production","knitting","প্রডাকশন ও কনসাম্পশন","Production & Consumption"),
        calc("kn-single-jersey","knitting","সিঙ্গেল জার্সি প্রডাকশন","Single Jersey Production"),
        calc("kn-fabric","knitting","ফ্যাব্রিক প্রপার্টি","Fabric Properties"),
        calc("kn-machine","knitting","নিটিং মেশিন প্রডাকশন","Knitting Machine Production"),
        calc("kn-course","knitting","স্টিচ লেংথ (কোর্স লেংথ থেকে)","Stitch Length from Course Length"),
        calc("dy-liquor","dyeing","লিকার রেশিও ও লবণ","Liquor Ratio & Salt","Liquor = fabric kg × liquor ratio"),
        calc("dy-chemical","dyeing","কেমিক্যাল ডোজিং","Chemical Dosing"),
        calc("dy-recipe","dyeing","রেসিপি স্কেলিং ও ব্যাচ","Recipe Scaling & Batch"),
        calc("dy-bath","dyeing","ডাই বাথ ভলিউম ও ডাইলিউশন","Dye Bath Volume & Dilution"),
        calc("dy-shade","dyeing","OWF% ও ফিক্সেশন","OWF% & Fixation"),
        calc("dy-cost","dyeing","ডাই ও কেমিক্যাল কস্ট","Dye & Chemical Cost"),
        calc("gm-efficiency","garments","লাইন ও অপারেটর এফিশিয়েন্সি","Line & Operator Efficiency","Efficiency = earned minutes / available minutes × 100"),
        calc("gm-consumption","garments","ফ্যাব্রিক কনসাম্পশন ও মার্কার","Fabric Consumption & Marker"),
        calc("gm-target","garments","টার্গেট, কস্ট ও WIP","Targets, Cost & WIP"),
        calc("gm-costing","garments","কস্টিং ও CM","Costing & CM"),
        calc("gm-line","garments","লাইন ক্যাপাসিটি ও WIP","Line Capacity & WIP"),
        calc("gm-thread","garments","সেলাই সুতার খরচ","Sewing Thread Consumption"),
        calc("gm-fabric-cost","garments","ফ্যাব্রিক কস্টিং","Fabric Costing"),
        calc("gm-smv-ops","garments","SMV অপারেশন ব্রেকডাউন","SMV Operation Breakdown"),
        calc("gm-cm-salary","garments","সিএম কস্টিং — বেতন থেকে CM খরচ","CM Costing from Salary — Salary-Derived CM"),
        calc("gm-fob","garments","এফওবি কস্টিং — FOB খরচ","FOB Costing — FOB Price"),
        calc("gm-fabric-tshirt","garments","টি-শার্ট ফ্যাব্রিক খরচ — কনসাম্পশন ও কস্টিং","T-Shirt Fabric Consumption & Cost"),
        calc("tt-aql","ttqc","AQL স্যাম্পলিং","AQL Sampling","Sample size and accept/reject by lot size"),
        calc("tt-defect","ttqc","ডিফেক্ট মেট্রিক্স","Defect Metrics"),
        calc("tt-quality","ttqc","কোয়ালিটি মেট্রিক্স","Quality Metrics"),
        calc("tt-fabric","ttqc","ফ্যাব্রিক টেস্ট","Fabric Tests"),
        calc("tt-sample-gsm","ttqc","স্যাম্পল GSM","Fabric Sample GSM","GSM = weight(g) × 10000 / area(cm²)"),
        calc("co-unit","converter","ইউনিট কনভার্টার","Unit Converter","Convert length, weight, temperature and yarn count",
            listOf(InputDef("value","মান","Value","",1.0))),
        calc("fi-shrinkage","finishing","শ্রিংকেজ (%)","Shrinkage %","Shrinkage = (before - after) / before × 100"),
        calc("fi-stenter","finishing","স্টেনটার প্রডাকশন","Stenter Production"),
        calc("fi-gsm-after","finishing","ফিনিশিংয়ের পর GSM","GSM After Finishing"),
        calc("fi-pickup","finishing","প্যাড পিক-আপ ও কেমিক্যাল","Pad Pick-up & Chemical"),
        calc("pr-paste","printing","পেস্ট কনসাম্পশন","Paste Consumption"),
        calc("pr-repeat","printing","স্ক্রিন রিপিট","Screen Repeat"),
        calc("pr-production","printing","প্রিন্ট প্রডাকশন","Print Production"),
        calc("spp-blowroom","spinning-prep","ব্লোরুম প্রডাকশন","Blowroom Production"),
        calc("spp-carding","spinning-prep","কার্ডিং প্রডাকশন","Carding Production"),
        calc("spp-drawframe","spinning-prep","ড্র ফ্রেম ড্রাফট ও প্রডাকশন","Draw Frame Draft & Production"),
        calc("spp-comber","spinning-prep","কম্বার নয়েল ও প্রডাকশন","Comber Noil & Production"),
        calc("wvp-warping","weaving-prep","ওয়ার্পিং প্রডাকশন","Warping Production"),
        calc("wvp-sizing","weaving-prep","সাইজিং পিক-আপ ও ওজন","Sizing Pick-up & Weight"),
        calc("wvp-winding","weaving-prep","ওয়াইন্ডিং প্রডাকশন","Winding Production"),
        calc("ie-smv","ie","SMV ও SAM","SMV & SAM"),
        calc("ie-line-balance","ie","লাইন ব্যালেন্সিং","Line Balancing"),
        calc("ie-manpower","ie","ম্যানপাওয়ার","Manpower Requirement"),
        calc("ie-oee","ie","OEE (%)","OEE (%)","OEE = availability × performance × quality"),
        calc("ie-fuel","ie","ফুয়েল ও এমিশন","Fuel & Emissions")
    )

    fun byId(id: String) = calculators.firstOrNull { it.id == id }
}
