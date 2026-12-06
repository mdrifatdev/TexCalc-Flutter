// Part of the Knowledge Base glossary — see knowledge_base.dart.
// Split into three files so no single file exceeds the ~128 KiB
// push limit (the full 249-term list in one file is ~145 KiB).
part of 'knowledge_base.dart';

const List<KbTerm> kbTermsA = [

  // ── Spinning ─────────────────────────────────────────────────────────
  KbTerm(
    id: 'yarn-count-ne',
    termBn: 'কাউন্ট (Ne)',
    termEn: 'Count (Ne)',
    definitionBn:
        'ইংরেজি কাউন্ট পদ্ধতিতে সুতার সূক্ষ্মতা মাপা হয়; এক পাউন্ড সুতায় ৮৪০ গজের যতগুলো হ্যাংক থাকে, সেটাই Ne সংখ্যা। Ne বেশি হলে সুতা তত সূক্ষ্ম হয়।',
    definitionEn:
        'In the English count system, yarn fineness is measured by how many 840-yard hanks weigh one pound; that number is the Ne. A higher Ne means a finer yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'tex',
    termBn: 'টেক্স',
    termEn: 'Tex',
    definitionBn:
        'টেক্স হলো সরাসরি কাউন্ট পদ্ধতি; ১০০০ মিটার সুতার ওজন গ্রামে যত, সেটাই টেক্স। টেক্স বেশি হলে সুতা তত মোটা হয়।',
    definitionEn:
        'Tex is a direct count system: the weight in grams of 1,000 metres of yarn. A higher tex means a coarser yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'denier',
    termBn: 'ডেনিয়ার',
    termEn: 'Denier',
    definitionBn:
        'ডেনিয়ার হলো ফিলামেন্ট সুতার কাউন্ট; ৯০০০ মিটার সুতার ওজন গ্রামে যত, সেটাই ডেনিয়ার। মোটা ফিলামেন্টের ডেনিয়ার বেশি হয়।',
    definitionEn:
        'Denier is the count used for filament yarns: the weight in grams of 9,000 metres of yarn. Coarser filaments have a higher denier.',
    category: 'spinning',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'twist',
    termBn: 'টুইস্ট',
    termEn: 'Twist',
    definitionBn:
        'সুতার মধ্যে ফাইবারগুলোকে একসাথে ধরে রাখতে সুতায় পাক দেওয়া হয়; এই পাকই টুইস্ট। পাক বেশি হলে সুতা শক্ত হয়, তবে নরম ভাব কমে যায়।',
    definitionEn:
        'Twist is the helical winding put into yarn to hold the fibres together. More twist makes a stronger yarn but a harsher feel.',
    category: 'spinning',
    relatedCalcId: 'sp-twist',
  ),
  KbTerm(
    id: 'tpi',
    termBn: 'টিপিআই',
    termEn: 'TPI',
    definitionBn:
        'প্রতি ইঞ্চি সুতায় যত পাক থাকে, সেটাই টিপিআই (Twists Per Inch)। টিপিআই বেশি হলে সুতা শক্ত ও কম নরম হয়।',
    definitionEn:
        'TPI (Twists Per Inch) is the number of turns of twist in one inch of yarn. Higher TPI gives a stronger, harsher yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-twist',
  ),
  KbTerm(
    id: 'tpm',
    termBn: 'টিপিএম',
    termEn: 'TPM',
    definitionBn:
        'প্রতি মিটার সুতায় যত পাক থাকে, সেটাই টিপিএম (Twists Per Metre)। মেট্রিক পদ্ধতিতে টুইস্ট মাপার একক এটি।',
    definitionEn:
        'TPM (Twists Per Metre) is the number of turns of twist in one metre of yarn, the metric way to state twist.',
    category: 'spinning',
    relatedCalcId: 'sp-twist',
  ),
  KbTerm(
    id: 'twist-factor',
    termBn: 'টুইস্ট ফ্যাক্টর',
    termEn: 'Twist Factor',
    definitionBn:
        'টুইস্ট ফ্যাক্টর হলো টুইস্ট ও কাউন্টের সম্পর্কের সংখ্যা; Ne পদ্ধতিতে TF = TPI ÷ √Ne। একই TF মানে ভিন্ন কাউন্টেও একই রকম পাকের অনুভূতি।',
    definitionEn:
        'Twist factor relates twist to count; in the Ne system TF = TPI divided by the square root of Ne. The same TF gives a similar twist feel at different counts.',
    category: 'spinning',
    relatedCalcId: 'sp-twist',
  ),
  KbTerm(
    id: 'yarn-strength',
    termBn: 'সুতার শক্তি',
    termEn: 'Yarn Strength',
    definitionBn:
        'সুতা ছিঁড়তে যত বল লাগে, সেটাই সুতার শক্তি। সাধারণত লিফ শক্তি পরীক্ষা বা একক সুতার শক্তি পরীক্ষা দিয়ে মাপা হয়।',
    definitionEn:
        'Yarn strength is the force needed to break a yarn, usually measured by a lea-strength test or a single-yarn strength test.',
    category: 'spinning',
    relatedCalcId: 'sp-strength',
  ),
  KbTerm(
    id: 'csp',
    termBn: 'সিএসপি',
    termEn: 'CSP',
    definitionBn:
        'সিএসপি (Count Strength Product) হলো লিফ শক্তি ও কাউন্টের গুণফল; সুতার মান বিচারের একটি প্রচলিত সূচক। সিএসপি বেশি হলে সুতার মান ভালো ধরা হয়।',
    definitionEn:
        'CSP (Count Strength Product) is lea strength multiplied by count, a common index of yarn quality. Higher CSP means better yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-strength',
  ),
  KbTerm(
    id: 'rkm',
    termBn: 'আরকেএম',
    termEn: 'RKM',
    definitionBn:
        'আরকেএম হলো সুতা নিজের ওজনে ছিঁড়ে যাওয়ার আগ পর্যন্ত কত কিলোমিটার ঝুলতে পারে, তার মাপ। একক সুতার শক্তিকে কাউন্ট দিয়ে ভাগ করে এটি বের করা হয়।',
    definitionEn:
        'RKM is the length in kilometres of yarn that would break under its own weight; it is single-yarn strength divided by count.',
    category: 'spinning',
    relatedCalcId: 'sp-strength',
  ),
  KbTerm(
    id: 'tenacity',
    termBn: 'টেনাসিটি',
    termEn: 'Tenacity',
    definitionBn:
        'টেনাসিটি হলো ফাইবার বা সুতার প্রতি একক রৈখিক ঘনত্বে শক্তি, সাধারণত গ্রাম/টেক্স বা সেন্টিনিউটন/টেক্স এককে মাপা হয়।',
    definitionEn:
        'Tenacity is strength per unit linear density of a fibre or yarn, usually stated in grams per tex or centinewtons per tex.',
    category: 'spinning',
    relatedCalcId: 'sp-strength',
  ),
  KbTerm(
    id: 'elongation',
    termBn: 'ইলংগেশন',
    termEn: 'Elongation',
    definitionBn:
        'সুতা বা ফ্যাব্রিক ছিঁড়ে যাওয়ার আগে নিজের দৈর্ঘ্যের কত শতাংশ পর্যন্ত লম্বা হতে পারে, সেটাই ইলংগেশন। বেশি ইলংগেশন মানে সুতা বেশি প্রসারিত হয়।',
    definitionEn:
        'Elongation is how much a yarn or fabric stretches, as a percentage of its length, before breaking. Higher elongation means more stretch.',
    category: 'spinning',
    relatedCalcId: 'sp-strength',
  ),
  KbTerm(
    id: 'unevenness',
    termBn: 'আনইভেননেস',
    termEn: 'Unevenness',
    definitionBn:
        'সুতার পুরুত্ব জায়গায় জায়গায় এক রকম না থাকলে সেটাই আনইভেননেস; U% দিয়ে মাপা হয়। আনইভেননেস বেশি হলে ফ্যাব্রিকে দাগ দেখা যায়।',
    definitionEn:
        'Unevenness is variation in yarn thickness along its length, measured as U%. High unevenness shows up as streaks in fabric.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'cv-percent',
    termBn: 'সিভি%',
    termEn: 'CV%',
    definitionBn:
        'সিভি% হলো সুতার ভরের ওঠানামার পরিসংখ্যানগত মাপ (স্ট্যান্ডার্ড ডেভিয়েশন ÷ গড় × ১০০)। সিভি% কম হলে সুতা বেশি সমান ধরা হয়।',
    definitionEn:
        'CV% is the statistical measure of yarn mass variation (standard deviation divided by mean, times 100). Lower CV% means a more even yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'thick-place',
    termBn: 'থিক প্লেস',
    termEn: 'Thick Place',
    definitionBn:
        'সুতার যে অংশ স্বাভাবিকের চেয়ে অনেক মোটা, সেটাই থিক প্লেস। বেশি থিক প্লেস থাকলে ফ্যাব্রিকে মোটা দাগ দেখা যায়।',
    definitionEn:
        'A thick place is a section of yarn much thicker than normal. Too many thick places show as thick streaks in fabric.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'thin-place',
    termBn: 'থিন প্লেস',
    termEn: 'Thin Place',
    definitionBn:
        'সুতার যে অংশ স্বাভাবিকের চেয়ে অনেক পাতলা, সেটাই থিন প্লেস। থিন প্লেসে সুতা সহজে ছিঁড়ে যায়।',
    definitionEn:
        'A thin place is a section of yarn much thinner than normal. Yarn breaks most easily at thin places.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'neps',
    termBn: 'নেপস',
    termEn: 'Neps',
    definitionBn:
        'নেপস হলো সুতার গায়ে ছোট ছোট গিঁট বা ফাইবারের জট। বেশি নেপস থাকলে ফ্যাব্রিকের উপরিভাগ অমসৃণ দেখায়।',
    definitionEn:
        'Neps are small knots or tangled fibre clusters on a yarn. Too many neps make the fabric surface look rough.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'hairiness',
    termBn: 'হেয়ারিনেস',
    termEn: 'Hairiness',
    definitionBn:
        'সুতার গা থেকে বেরিয়ে থাকা ছোট ফাইবারের পরিমাণই হেয়ারিনেস। হেয়ারিনেস বেশি হলে ফ্যাব্রিক দ্রুত পিলিং করে।',
    definitionEn:
        'Hairiness is the amount of short fibres sticking out of the yarn surface. High hairiness leads to faster pilling.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'roving',
    termBn: 'রোভিং',
    termEn: 'Roving',
    definitionBn:
        'রোভিং হলো ড্র ফ্রেমের স্লাইভারকে আরও পাতলা করে সামান্য পাক দিয়ে ববিনে জড়ানো অবস্থা; রিং ফ্রেমের কাঁচামাল এটি।',
    definitionEn:
        'Roving is sliver drafted finer and given a little twist, wound on a bobbin; it is the feed material for the ring frame.',
    category: 'spinning',
    relatedCalcId: 'sp-roving',
  ),
  KbTerm(
    id: 'hank',
    termBn: 'হ্যাংক',
    termEn: 'Hank',
    definitionBn:
        'হ্যাংক হলো সুতার দৈর্ঘ্য মাপার একক; এক হ্যাংক মানে ৮৪০ গজ। Ne কাউন্ট এই হ্যাংক দিয়ে সংজ্ঞায়িত হয়।',
    definitionEn:
        'A hank is a unit of yarn length: one hank is 840 yards. The Ne count is defined with hanks.',
    category: 'spinning',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'traveler',
    termBn: 'ট্র্যাভেলার',
    termEn: 'Traveller',
    definitionBn:
        'ট্র্যাভেলার হলো রিং ফ্রেমের রিংয়ের ওপর ঘোরে এমন ছোট ধাতব টুকরা; এটি সুতায় টুইস্ট দেয় ও ববিনে সুতা জড়াতে সাহায্য করে। এর গতি ৪৫ মি/সে এর বেশি হলে সুতা ছিঁড়ে যায়।',
    definitionEn:
        'The traveller is a small metal piece that runs around the ring on a ring frame; it inserts twist and winds yarn onto the bobbin. Above about 45 m/s it breaks the yarn.',
    category: 'spinning',
    relatedCalcId: 'sp-traveler',
  ),
  KbTerm(
    id: 'ring-frame',
    termBn: 'রিং ফ্রেম',
    termEn: 'Ring Frame',
    definitionBn:
        'রিং ফ্রেম হলো সবচেয়ে প্রচলিত স্পিনিং মেশিন; রোভিং থেকে টুইস্ট দিয়ে সুতা তৈরি করে ববিনে জড়ায়।',
    definitionEn:
        'The ring frame is the most common spinning machine; it drafts roving, inserts twist and winds the yarn onto bobbins.',
    category: 'spinning',
    relatedCalcId: 'sp-production',
  ),
  KbTerm(
    id: 'spindle-speed',
    termBn: 'স্পিন্ডল গতি',
    termEn: 'Spindle Speed',
    definitionBn:
        'স্পিন্ডল হলো রিং ফ্রেমের ঘূর্ণায়মান অংশ; এর গতি আরপিএমে মাপা হয়। স্পিন্ডল গতি বেশি হলে উৎপাদন বাড়ে, তবে সুতায় টানও বাড়ে।',
    definitionEn:
        'The spindle is the rotating part of a ring frame; its speed is measured in RPM. Higher spindle speed raises production but also yarn tension.',
    category: 'spinning',
    relatedCalcId: 'sp-traveler',
  ),
  KbTerm(
    id: 'draft',
    termBn: 'ড্রাফট',
    termEn: 'Draft',
    definitionBn:
        'ড্রাফট হলো স্পিনিংয়ে স্লাইভার বা রোভিংকে পাতলা করার অনুপাত; ঢোকা ওজনের তুলনায় বেরোনো ওজন যত গুণ কম, ড্রাফট তত।',
    definitionEn:
        'Draft is the ratio by which sliver or roving is made finer in spinning: input weight divided by output weight.',
    category: 'spinning',
    relatedCalcId: 'sp-quality',
  ),
  KbTerm(
    id: 'draw-frame',
    termBn: 'ড্র ফ্রেম',
    termEn: 'Draw Frame',
    definitionBn:
        'ড্র ফ্রেমে কয়েকটি স্লাইভার একসাথে টেনে পাতলা করে সমান করা হয়; এতে সুতার আনইভেননেস কমে।',
    definitionEn:
        'The draw frame drafts several slivers together to make them finer and more even, reducing yarn unevenness.',
    category: 'spinning',
    relatedCalcId: 'spp-drawframe',
  ),
  KbTerm(
    id: 'carding',
    termBn: 'কার্ডিং',
    termEn: 'Carding',
    definitionBn:
        'কার্ডিংয়ে তুলার গুচ্ছ খুলে ফাইবারগুলোকে সমান্তরাল করে স্লাইভার তৈরি করা হয়; অপরিষ্কার অংশ ও ছোট ফাইবার এখানে বেরিয়ে যায়।',
    definitionEn:
        'Carding opens cotton tufts, aligns the fibres and forms sliver; dirt and very short fibres are removed here.',
    category: 'spinning',
    relatedCalcId: 'spp-carding',
  ),
  KbTerm(
    id: 'blowroom',
    termBn: 'ব্লোরুম',
    termEn: 'Blowroom',
    definitionBn:
        'ব্লোরুম হলো স্পিনিংয়ের প্রথম ধাপ; এখানে তুলার বেল খুলে পরিষ্কার করে ল্যাপ বা চুট ফিড আকারে কার্ডিংয়ে পাঠানো হয়।',
    definitionEn:
        'The blowroom is the first step of spinning; cotton bales are opened and cleaned, then fed to carding as lap or chute feed.',
    category: 'spinning',
    relatedCalcId: 'spp-blowroom',
  ),
  KbTerm(
    id: 'comber',
    termBn: 'কম্বার',
    termEn: 'Comber',
    definitionBn:
        'কম্বারে স্লাইভার থেকে ছোট ফাইবার (নয়েল) সরিয়ে লম্বা ফাইবার রাখা হয়; এতে সুতা মসৃণ ও শক্ত হয়।',
    definitionEn:
        'The comber removes short fibres (noil) from sliver, keeping the long fibres; the resulting yarn is smoother and stronger.',
    category: 'spinning',
    relatedCalcId: 'spp-comber',
  ),
  KbTerm(
    id: 'sliver',
    termBn: 'স্লাইভার',
    termEn: 'Sliver',
    definitionBn:
        'স্লাইভার হলো কার্ডিং বা ড্র ফ্রেম থেকে বেরোনো পাকহীন ফাইবারের দড়ির মতো পাতলা স্তর; এ থেকেই রোভিং ও সুতা তৈরি হয়।',
    definitionEn:
        'Sliver is the untwisted rope-like strand of fibres from carding or the draw frame; roving and yarn are made from it.',
    category: 'spinning',
    relatedCalcId: 'spp-carding',
  ),
  KbTerm(
    id: 'doubling',
    termBn: 'ডাবলিং',
    termEn: 'Doubling',
    definitionBn:
        'ডাবলিং হলো দুই বা ততোধিক সুতাকে একসাথে পাক দিয়ে একটি মোটা সুতা বানানো; ফলে সুতা শক্ত ও সমান হয়।',
    definitionEn:
        'Doubling twists two or more yarns together into one thicker yarn, making it stronger and more even.',
    category: 'spinning',
    relatedCalcId: 'sp-doubling',
  ),
  KbTerm(
    id: 'yarn-diameter',
    termBn: 'সুতার ডায়ামিটার',
    termEn: 'Yarn Diameter',
    definitionBn:
        'সুতার ডায়ামিটার হলো সুতার প্রস্থ; কাউন্ট ও সুতার ঘনত্ব থেকে এটি হিসাব করা যায়। মোটা সুতার ডায়ামিটার বেশি হয়।',
    definitionEn:
        'Yarn diameter is the width of a yarn, calculated from its count and density. Coarser yarns have a larger diameter.',
    category: 'spinning',
    relatedCalcId: 'sp-yarn-dia',
  ),
  KbTerm(
    id: 'winding',
    termBn: 'ওয়াইন্ডিং',
    termEn: 'Winding',
    definitionBn:
        'ওয়াইন্ডিংয়ে ছোট ববিনের সুতা বড় প্যাকেজে (কোন বা চিজ) জড়ানো হয়; এ সময় সুতার ত্রুটি পরিষ্কার করা হয়।',
    definitionEn:
        'Winding transfers yarn from small bobbins onto large packages (cones or cheeses) and clears yarn faults on the way.',
    category: 'spinning',
    relatedCalcId: 'wvp-winding',
  ),
  // ── Weaving ──────────────────────────────────────────────────────────
  KbTerm(
    id: 'gsm',
    termBn: 'জিএসএম',
    termEn: 'GSM',
    definitionBn:
        'জিএসএম হলো প্রতি বর্গমিটার ফ্যাব্রিকের ওজন গ্রামে। ফ্যাব্রিক কত ভারী বা হালকা, তা জিএসএম দিয়ে বোঝা যায়।',
    definitionEn:
        'GSM is the weight of one square metre of fabric in grams. It tells how heavy or light a fabric is.',
    category: 'weaving',
    relatedCalcId: 'wv-gsm',
  ),
  KbTerm(
    id: 'epi',
    termBn: 'ইপিআই',
    termEn: 'EPI',
    definitionBn:
        'ইপিআই হলো প্রতি ইঞ্চি ফ্যাব্রিকে টানার (ওয়ার্প) সুতার সংখ্যা। ইপিআই বেশি হলে ফ্যাব্রিক ঘন হয়।',
    definitionEn:
        'EPI is the number of warp ends in one inch of fabric. Higher EPI means a denser fabric.',
    category: 'weaving',
    relatedCalcId: 'wv-reed',
  ),
  KbTerm(
    id: 'ppi',
    termBn: 'পিপিআই',
    termEn: 'PPI',
    definitionBn:
        'পিপিআই হলো প্রতি ইঞ্চি ফ্যাব্রিকে পড়নের (ওয়েফট) সুতার সংখ্যা। পিপিআই বেশি হলে ফ্যাব্রিক ঘন হয়।',
    definitionEn:
        'PPI is the number of weft picks in one inch of fabric. Higher PPI means a denser fabric.',
    category: 'weaving',
    relatedCalcId: 'wv-efficiency',
  ),
  KbTerm(
    id: 'warp',
    termBn: 'ওয়ার্প',
    termEn: 'Warp',
    definitionBn:
        'ওয়ার্প হলো ফ্যাব্রিকের লম্বালম্বি সুতা; লুমে টানটান করে বসানো থাকে। ওয়ার্পের সংখ্যা ইপিআই দিয়ে মাপা হয়।',
    definitionEn:
        'Warp is the set of yarns running lengthwise in a fabric, held taut on the loom. Their count is measured as EPI.',
    category: 'weaving',
    relatedCalcId: 'wv-dimension',
  ),
  KbTerm(
    id: 'weft',
    termBn: 'ওয়েফট',
    termEn: 'Weft',
    definitionBn:
        'ওয়েফট হলো ফ্যাব্রিকের আড়াআড়ি সুতা; পিক হিসেবে ওয়ার্পের ভেতর দিয়ে যাতায়াত করে।',
    definitionEn:
        'Weft is the set of yarns running across a fabric, inserted as picks through the warp.',
    category: 'weaving',
    relatedCalcId: 'wv-dimension',
  ),
  KbTerm(
    id: 'reed',
    termBn: 'রিড',
    termEn: 'Reed',
    definitionBn:
        'রিড হলো লুমের চিরুনির মতো অংশ; এটি ওয়েফট সুতাকে ফ্যাব্রিকের গায়ে ঠেলে দেয় এবং ওয়ার্প সুতার ফাঁক ঠিক রাখে।',
    definitionEn:
        'The reed is the comb-like part of a loom; it beats each weft pick into the fabric and keeps the warp spacing even.',
    category: 'weaving',
    relatedCalcId: 'wv-reed',
  ),
  KbTerm(
    id: 'dent',
    termBn: 'ডেন্ট',
    termEn: 'Dent',
    definitionBn:
        'রিডের দুই তারের মাঝের ফাঁককে ডেন্ট বলে; প্রতি ডেন্টে যত ওয়ার্প সুতা থাকে, তা দিয়ে রিডের ঘনত্ব বোঝা যায়।',
    definitionEn:
        'A dent is the gap between two wires of the reed; the number of warp ends per dent shows how fine the reed is.',
    category: 'weaving',
    relatedCalcId: 'wv-reed',
  ),
  KbTerm(
    id: 'loom',
    termBn: 'লুম',
    termEn: 'Loom',
    definitionBn: 'লুম হলো ওয়ার্প ও ওয়েফট সুতা দিয়ে ফ্যাব্রিক বোনার মেশিন।',
    definitionEn:
        'A loom is the machine that weaves fabric from warp and weft yarns.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'picks-per-minute',
    termBn: 'পিকস/মিনিট',
    termEn: 'Picks per Minute',
    definitionBn:
        'লুম প্রতি মিনিটে যতবার ওয়েফট সুতা ঢোকায়, সেটাই পিকস/মিনিট; এটি লুমের আরপিএম ও এফিশিয়েন্সির গুণফলের সমান।',
    definitionEn:
        'Picks per minute is how many weft insertions a loom makes each minute; it equals loom RPM times efficiency.',
    category: 'weaving',
    relatedCalcId: 'wv-efficiency',
  ),
  KbTerm(
    id: 'loom-efficiency',
    termBn: 'লুম এফিশিয়েন্সি',
    termEn: 'Loom Efficiency',
    definitionBn:
        'লুম এফিশিয়েন্সি হলো লুম আসলে যত সময় চলে, তার তুলনায় মোট সময়ের শতাংশ। বন্ধ থাকা সময় বেশি হলে এফিশিয়েন্সি কমে।',
    definitionEn:
        'Loom efficiency is the percentage of total time the loom actually runs. More stoppages mean lower efficiency.',
    category: 'weaving',
    relatedCalcId: 'wv-efficiency',
  ),
  KbTerm(
    id: 'cover-factor',
    termBn: 'কভার ফ্যাক্টর',
    termEn: 'Cover Factor',
    definitionBn:
        'কভার ফ্যাক্টর হলো ফ্যাব্রিকের পৃষ্ঠের কত ভাগ সুতা দিয়ে ঢাকা, তার মাপ। ওয়ার্প ও ওয়েফট কভার ফ্যাক্টর আলাদা করে হিসাব করা হয়।',
    definitionEn:
        'Cover factor measures how much of the fabric surface is covered by yarn. Warp and weft cover factors are worked out separately.',
    category: 'weaving',
    relatedCalcId: 'wv-gsm',
  ),
  KbTerm(
    id: 'crimp',
    termBn: 'ক্রিম্প',
    termEn: 'Crimp',
    definitionBn:
        'বোনার সময় সুতা ওয়ার্প-ওয়েফটের ওঠানামায় ঢেউ খেয়ে যায়; এই বাড়তি দৈর্ঘ্যের শতাংশই ক্রিম্প। ক্রিম্পের কারণে ফ্যাব্রিকে সুতার খরচ বাড়ে।',
    definitionEn:
        'Crimp is the waviness yarn takes as it interlaces warp and weft, stated as a percentage of extra length. Crimp raises yarn consumption.',
    category: 'weaving',
    relatedCalcId: 'wv-dimension',
  ),
  KbTerm(
    id: 'selvedge',
    termBn: 'সেলভেজ',
    termEn: 'Selvedge',
    definitionBn:
        'সেলভেজ হলো ফ্যাব্রিকের দুই পাশের শক্ত কিনারা; এটি ফ্যাব্রিককে ছিঁড়ে যাওয়া থেকে রক্ষা করে।',
    definitionEn:
        'Selvedge is the firm finished edge on both sides of a fabric; it stops the fabric from unravelling.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'air-jet-loom',
    termBn: 'এয়ার জেট লুম',
    termEn: 'Air Jet Loom',
    definitionBn:
        'এয়ার জেট লুমে বাতাসের ঝাপটায় ওয়েফট সুতা ঢোকানো হয়; এটি খুব দ্রুতগতির লুম।',
    definitionEn:
        'An air jet loom inserts weft with a blast of air; it is a very high-speed loom.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'rapier-loom',
    termBn: 'রেপিয়ার লুম',
    termEn: 'Rapier Loom',
    definitionBn:
        'রেপিয়ার লুমে ধাতব আঙুল (রেপিয়ার) ওয়েফট সুতাকে ওয়ার্পের ভেতর দিয়ে টেনে নেয়; ভারী ফ্যাব্রিকের জন্য উপযোগী।',
    definitionEn:
        'A rapier loom carries the weft through the warp with a metal finger (rapier); it suits heavy fabrics.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'jacquard',
    termBn: 'জ্যাকার্ড',
    termEn: 'Jacquard',
    definitionBn:
        'জ্যাকার্ড হলো জটিল নকশা বোনার পদ্ধতি, যেখানে প্রতিটি ওয়ার্প সুতাকে আলাদাভাবে নিয়ন্ত্রণ করা হয়।',
    definitionEn:
        'Jacquard is a weaving method for complex patterns, where each warp yarn is controlled individually.',
    category: 'weaving',
    relatedCalcId: 'wv-jacquard-size',
  ),
  KbTerm(
    id: 'dobby',
    termBn: 'ডবি',
    termEn: 'Dobby',
    definitionBn:
        'ডবি হলো ছোট নকশা বোনার যন্ত্র; জ্যাকার্ডের চেয়ে সহজ, তবে প্লেইন লুমের চেয়ে বেশি নকশা করা যায়।',
    definitionEn:
        'A dobby is a device for weaving small patterns; simpler than jacquard but more versatile than a plain loom.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'harness',
    termBn: 'হারনেস',
    termEn: 'Harness',
    definitionBn:
        'হারনেস হলো জ্যাকার্ড লুমে ওয়ার্প সুতাগুলোকে নিয়ন্ত্রণকারী তারের গুচ্ছ; নকশার প্রতি সারির জন্য আলাদা হারনেস লাগে।',
    definitionEn:
        'A harness is the set of cords that controls warp yarns on a jacquard loom; each row of the design needs its own harness.',
    category: 'weaving',
    relatedCalcId: 'wv-jacquard-harness',
  ),
  KbTerm(
    id: 'warp-beam',
    termBn: 'ওয়ার্প বিম',
    termEn: 'Warp Beam',
    definitionBn:
        'ওয়ার্প বিম হলো বড় রোল, যাতে হাজার হাজার ওয়ার্প সুতা সমান টানে জড়ানো থাকে; লুমে এটিই ওয়ার্পের উৎস।',
    definitionEn:
        'A warp beam is a large roll holding thousands of warp yarns at even tension; it is the warp supply for the loom.',
    category: 'weaving',
    relatedCalcId: 'wvp-warping',
  ),
  KbTerm(
    id: 'sizing',
    termBn: 'সাইজিং',
    termEn: 'Sizing',
    definitionBn:
        'সাইজিংয়ে ওয়ার্প সুতার গায়ে আঠালো প্রলেপ (সাইজ) দেওয়া হয়, যাতে বোনার সময় সুতা না ছিঁড়ে। পরে ফ্যাব্রিক থেকে সাইজ ধুয়ে ফেলা হয়।',
    definitionEn:
        'Sizing coats warp yarns with a protective size so they do not break in weaving. The size is washed out of the fabric later.',
    category: 'weaving',
    relatedCalcId: 'wvp-sizing',
  ),
  KbTerm(
    id: 'roll-length',
    termBn: 'রোল লেংথ',
    termEn: 'Roll Length',
    definitionBn:
        'রোল লেংথ হলো ফ্যাব্রিকের একটি রোলে মোট কত মিটার কাপড় আছে, তা রোলের ওজন ও জিএসএম থেকে হিসাব করা হয়।',
    definitionEn:
        'Roll length is the total metres of fabric in a roll, worked out from the roll weight and the GSM.',
    category: 'weaving',
    relatedCalcId: 'wv-roll',
  ),
  KbTerm(
    id: 'plain-weave',
    termBn: 'প্লেইন উইভ',
    termEn: 'Plain Weave',
    definitionBn:
        'প্লেইন উইভ হলো সবচেয়ে সহজ বুনন; প্রতিটি ওয়েফট একবার ওয়ার্পের ওপরে ও একবার নিচে যায়।',
    definitionEn:
        'Plain weave is the simplest weave; each weft goes over one warp and under the next.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'twill-weave',
    termBn: 'টুইল উইভ',
    termEn: 'Twill Weave',
    definitionBn:
        'টুইল উইভে ওয়েফট ধাপে ধাপে সরে যায়, ফলে ফ্যাব্রিকে তির্যক রেখা দেখা যায়; ডেনিম এর উদাহরণ।',
    definitionEn:
        'In twill weave the weft steps across progressively, giving the fabric a diagonal line; denim is an example.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'satin-weave',
    termBn: 'সাটিন উইভ',
    termEn: 'Satin Weave',
    definitionBn:
        'সাটিন উইভে ওয়েফট লম্বা ভাসমান অংশ তৈরি করে, ফলে ফ্যাব্রিকের উপরিভাগ মসৃণ ও চকচকে হয়।',
    definitionEn:
        'In satin weave the weft makes long floats, so the fabric surface is smooth and shiny.',
    category: 'weaving',
  ),
  KbTerm(
    id: 'fabric-compare',
    termBn: 'ফ্যাব্রিক তুলনা',
    termEn: 'Fabric Comparison',
    definitionBn:
        'ফ্যাব্রিক তুলনা হলো দুই বা ততোধিক ফ্যাব্রিকের জিএসএম, ইপিআই, পিপিআই ও কাউন্ট পাশাপাশি মিলিয়ে দেখা।',
    definitionEn:
        'Fabric comparison is checking two or more fabrics side by side on GSM, EPI, PPI and count.',
    category: 'weaving',
    relatedCalcId: 'wv-fabric-compare',
  ),
  KbTerm(
    id: 'shuttle',
    termBn: 'শাটল',
    termEn: 'Shuttle',
    definitionBn:
        'শাটল হলো পুরনো লুমে ওয়েফট বহনকারী নৌকা আকৃতির যন্ত্র; আধুনিক লুমে শাটলের বদলে বাতাস বা রেপিয়ার ব্যবহার করা হয়।',
    definitionEn:
        'A shuttle is the boat-shaped device that carried weft in old looms; modern looms use air or rapiers instead.',
    category: 'weaving',
  ),
  // ── Knitting ─────────────────────────────────────────────────────────
  KbTerm(
    id: 'course',
    termBn: 'কোর্স',
    termEn: 'Course',
    definitionBn:
        'কোর্স হলো নিট ফ্যাব্রিকের আড়াআড়ি সারি; এক সারিতে পাশাপাশি যত লুপ থাকে, সেটাই এক কোর্স।',
    definitionEn:
        'A course is one horizontal row of loops in a knitted fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-course',
  ),
  KbTerm(
    id: 'wale',
    termBn: 'ওয়েল',
    termEn: 'Wale',
    definitionBn:
        'ওয়েল হলো নিট ফ্যাব্রিকের লম্বালম্বি কলাম; এক কলামে ওপর-নিচে যত লুপ থাকে, সেটাই এক ওয়েল।',
    definitionEn: 'A wale is one vertical column of loops in a knitted fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-course',
  ),
  KbTerm(
    id: 'stitch-density',
    termBn: 'স্টিচ ডেনসিটি',
    termEn: 'Stitch Density',
    definitionBn:
        'স্টিচ ডেনসিটি হলো প্রতি বর্গসেন্টিমিটারে কত লুপ আছে; কোর্স ও ওয়েলের সংখ্যার গুণফল দিয়ে এটি বের করা হয়।',
    definitionEn:
        'Stitch density is the number of loops per square centimetre, found by multiplying courses by wales.',
    category: 'knitting',
    relatedCalcId: 'kn-gsm',
  ),
  KbTerm(
    id: 'stitch-length',
    termBn: 'স্টিচ লেংথ',
    termEn: 'Stitch Length',
    definitionBn:
        'স্টিচ লেংথ হলো একটি লুপ তৈরিতে যত সুতার দৈর্ঘ্য লাগে। স্টিচ লেংথ বেশি হলে ফ্যাব্রিক ঢিলে ও হালকা হয়।',
    definitionEn:
        'Stitch length is the length of yarn in one loop. Longer stitch length makes a looser, lighter fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-course',
  ),
  KbTerm(
    id: 'tightness-factor',
    termBn: 'টাইটনেস ফ্যাক্টর',
    termEn: 'Tightness Factor',
    definitionBn:
        'টাইটনেস ফ্যাক্টর হলো স্টিচ লেংথ ও সুতার কাউন্টের সম্পর্ক; বেশি টাইটনেস মানে ঘন ও শক্ত ফ্যাব্রিক।',
    definitionEn:
        'Tightness factor relates stitch length to yarn count; a higher factor means a denser, firmer fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-fabric',
  ),
  KbTerm(
    id: 'single-jersey',
    termBn: 'সিঙ্গেল জার্সি',
    termEn: 'Single Jersey',
    definitionBn:
        'সিঙ্গেল জার্সি হলো এক সারি নিডলে বোনা নিট ফ্যাব্রিক; এক পাশ মসৃণ, অন্য পাশে লুপ দেখা যায়। টি-শার্টে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'Single jersey is knitted on one set of needles; one side is smooth and the other shows loops. It is the usual T-shirt fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-single-jersey',
  ),
  KbTerm(
    id: 'rib',
    termBn: 'রিব',
    termEn: 'Rib',
    definitionBn:
        'রিব হলো দুই সারি নিডলে বোনা নিট ফ্যাব্রিক, যাতে লম্বা উঁচু-নিচু দাগ থাকে; এটি প্রসারিত হয় বলে কলার ও কাফে ব্যবহার করা হয়।',
    definitionEn:
        'Rib is knitted on two sets of needles with lengthwise ridges; it stretches well, so it is used for collars and cuffs.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'interlock',
    termBn: 'ইন্টারলক',
    termEn: 'Interlock',
    definitionBn:
        'ইন্টারলক হলো দুই স্তরের রিব নিট, যা মসৃণ ও মোটা; পোলো শার্ট ও বাচ্চাদের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Interlock is a double-layer rib knit that is smooth and thick; it is used for polo shirts and babywear.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'gauge',
    termBn: 'গেজ',
    termEn: 'Gauge',
    definitionBn:
        'গেজ হলো নিটিং মেশিনে প্রতি ইঞ্চিতে নিডলের সংখ্যা। গেজ বেশি হলে ফ্যাব্রিক সূক্ষ্ম হয়।',
    definitionEn:
        'Gauge is the number of needles per inch on a knitting machine. Higher gauge gives a finer fabric.',
    category: 'knitting',
    relatedCalcId: 'kn-machine',
  ),
  KbTerm(
    id: 'feeder',
    termBn: 'ফিডার',
    termEn: 'Feeder',
    definitionBn:
        'ফিডার হলো নিটিং মেশিনের যে অংশ দিয়ে সুতা নিডলে ঢোকানো হয়; ফিডার সংখ্যা বেশি হলে উৎপাদন বাড়ে।',
    definitionEn:
        'A feeder is the part of a knitting machine that supplies yarn to the needles; more feeders mean higher production.',
    category: 'knitting',
    relatedCalcId: 'kn-production',
  ),
  KbTerm(
    id: 'cylinder-diameter',
    termBn: 'সিলিন্ডার ডায়ামিটার',
    termEn: 'Cylinder Diameter',
    definitionBn:
        'সিলিন্ডার ডায়ামিটার হলো বৃত্তাকার নিটিং মেশিনের ব্যাস; এ দিয়ে ফ্যাব্রিকের প্রস্থ নির্ধারিত হয়।',
    definitionEn:
        'Cylinder diameter is the diameter of a circular knitting machine; it sets the fabric width.',
    category: 'knitting',
    relatedCalcId: 'kn-machine',
  ),
  KbTerm(
    id: 'sinker',
    termBn: 'সিঙ্কার',
    termEn: 'Sinker',
    definitionBn:
        'সিঙ্কার হলো নিটিং মেশিনের ছোট অংশ, যা লুপ ধরে রাখে ও নতুন লুপ তৈরি করতে সাহায্য করে।',
    definitionEn:
        'A sinker is a small part of a knitting machine that holds loops in place while new loops form.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'needle',
    termBn: 'নিডল',
    termEn: 'Needle',
    definitionBn: 'নিডল হলো নিটিং মেশিনের মূল অংশ; এটি সুতা ধরে লুপ তৈরি করে।',
    definitionEn:
        'A needle is the main working part of a knitting machine; it catches yarn and forms loops.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'cam',
    termBn: 'ক্যাম',
    termEn: 'Cam',
    definitionBn:
        'ক্যাম হলো নিটিং মেশিনের অংশ, যা নিডলের ওঠানামা নিয়ন্ত্রণ করে; ক্যামের নকশা দিয়ে নিটের ধরন ঠিক হয়।',
    definitionEn:
        'A cam is the part of a knitting machine that controls needle movement; its design sets the knit pattern.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'fleece',
    termBn: 'ফ্লিস',
    termEn: 'Fleece',
    definitionBn:
        'ফ্লিস হলো এক পাশে নরম লোমযুক্ত নিট ফ্যাব্রিক; সোয়েটশার্ট ও শীতের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Fleece is a knit fabric with a soft brushed pile on one side; it is used for sweatshirts and winter wear.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'terry',
    termBn: 'টেরি',
    termEn: 'Terry',
    definitionBn:
        'টেরি হলো লুপযুক্ত নিট ফ্যাব্রিক, যা পানি শোষণ করে; তোয়ালে ও পোলো শার্টে ব্যবহার করা হয়।',
    definitionEn:
        'Terry is a looped knit fabric that absorbs water; it is used for towels and polo shirts.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'pique',
    termBn: 'পিকে',
    termEn: 'Pique',
    definitionBn:
        'পিকে হলো ছোট ছোট গর্তযুক্ত নিট ফ্যাব্রিক; পোলো শার্টের কাপড় হিসেবে পরিচিত।',
    definitionEn:
        'Pique is a knit fabric with a small textured pattern; it is the classic polo shirt fabric.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'knit-gsm',
    termBn: 'নিট জিএসএম',
    termEn: 'Knit GSM',
    definitionBn:
        'নিট ফ্যাব্রিকের জিএসএম নির্ভর করে স্টিচ লেংথ, স্টিচ ডেনসিটি ও সুতার কাউন্টের ওপর। স্টিচ লেংথ কমালে জিএসএম বাড়ে।',
    definitionEn:
        'Knit GSM depends on stitch length, stitch density and yarn count. Shorter stitch length raises the GSM.',
    category: 'knitting',
    relatedCalcId: 'kn-gsm',
  ),
  KbTerm(
    id: 'knit-production',
    termBn: 'নিট প্রডাকশন',
    termEn: 'Knit Production',
    definitionBn:
        'নিট প্রডাকশন নির্ভর করে মেশিনের গতি, ফিডার সংখ্যা, দক্ষতা ও ফ্যাব্রিকের প্রস্থের ওপর।',
    definitionEn:
        'Knit production depends on machine speed, number of feeders, efficiency and fabric width.',
    category: 'knitting',
    relatedCalcId: 'kn-production',
  ),
  KbTerm(
    id: 'grey-knit-fabric',
    termBn: 'গ্রে নিট ফ্যাব্রিক',
    termEn: 'Grey Knit Fabric',
    definitionBn:
        'গ্রে ফ্যাব্রিক হলো বোনার পর কিন্তু ডাইং-ফিনিশিংয়ের আগের কাঁচা ফ্যাব্রিক।',
    definitionEn:
        'Grey fabric is fabric straight off the knitting machine, before dyeing and finishing.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'lycra-knit',
    termBn: 'লাইক্রা',
    termEn: 'Lycra',
    definitionBn:
        'লাইক্রা হলো ইলাস্টেন ফাইবারের ব্র্যান্ড নাম; সুতার সাথে মিশিয়ে ফ্যাব্রিকে প্রসারণ ক্ষমতা দেওয়া হয়।',
    definitionEn:
        'Lycra is a brand name for elastane fibre; blended into yarn, it gives fabric stretch.',
    category: 'knitting',
  ),
  KbTerm(
    id: 'course-length',
    termBn: 'কোর্স লেংথ',
    termEn: 'Course Length',
    definitionBn:
        'কোর্স লেংথ হলো এক কোর্সে ব্যবহৃত মোট সুতার দৈর্ঘ্য; এ থেকে স্টিচ লেংথ হিসাব করা হয়।',
    definitionEn:
        'Course length is the total yarn length used in one course; stitch length is worked out from it.',
    category: 'knitting',
    relatedCalcId: 'kn-course',
  ),
  // ── Dyeing ───────────────────────────────────────────────────────────
  KbTerm(
    id: 'liquor-ratio',
    termBn: 'লিকার রেশিও',
    termEn: 'Liquor Ratio',
    definitionBn:
        'লিকার রেশিও হলো ফ্যাব্রিকের ওজনের তুলনায় ডাই বাথের পানির অনুপাত, যেমন ১:৮ মানে ১ কেজি ফ্যাব্রিকে ৮ লিটার পানি। রেশিও বেশি হলে পানি ও কেমিক্যাল বেশি লাগে।',
    definitionEn:
        'Liquor ratio is the ratio of bath water to fabric weight, for example 1:8 means 8 litres of water per kg of fabric. A higher ratio uses more water and chemicals.',
    category: 'dyeing',
    relatedCalcId: 'dy-liquor',
  ),
  KbTerm(
    id: 'owf',
    termBn: 'ওডব্লিউএফ',
    termEn: 'OWF',
    definitionBn:
        'ওডব্লিউএফ (On Weight of Fabric) হলো ফ্যাব্রিকের ওজনের শতাংশ হিসেবে ডাই বা কেমিক্যালের পরিমাণ। ২% ওডব্লিউএফ মানে ১০০ কেজি ফ্যাব্রিকে ২ কেজি ডাই।',
    definitionEn:
        'OWF (On Weight of Fabric) is dye or chemical quantity as a percentage of fabric weight. 2% OWF means 2 kg of dye per 100 kg of fabric.',
    category: 'dyeing',
    relatedCalcId: 'dy-shade',
  ),
  KbTerm(
    id: 'shade',
    termBn: 'শেড',
    termEn: 'Shade',
    definitionBn:
        'শেড হলো ডাইংয়ের পর ফ্যাব্রিকের রঙের গভীরতা ও ধরন; হালকা, মাঝারি ও গাঢ় শেডে ভাগ করা হয়।',
    definitionEn:
        'Shade is the depth and tone of colour after dyeing, described as light, medium or dark.',
    category: 'dyeing',
    relatedCalcId: 'dy-shade',
  ),];
