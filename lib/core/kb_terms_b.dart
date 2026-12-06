// Part of the Knowledge Base glossary — see knowledge_base.dart.
// Split into three files so no single file exceeds the ~128 KiB
// push limit (the full 249-term list in one file is ~145 KiB).
part of 'knowledge_base.dart';

const List<KbTerm> kbTermsB = [

  KbTerm(
    id: 'reactive-dye',
    termBn: 'রিঅ্যাকটিভ ডাই',
    termEn: 'Reactive Dye',
    definitionBn:
        'রিঅ্যাকটিভ ডাই সুতার ফাইবারের সাথে রাসায়নিক বন্ধন তৈরি করে; তুলা ডাইংয়ে সবচেয়ে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'Reactive dyes form a chemical bond with the fibre; they are the most used dyes for cotton.',
    category: 'dyeing',
    relatedCalcId: 'dy-recipe',
  ),
  KbTerm(
    id: 'disperse-dye',
    termBn: 'ডিসপার্স ডাই',
    termEn: 'Disperse Dye',
    definitionBn:
        'ডিসপার্স ডাই পলিয়েস্টারের মতো সিনথেটিক ফাইবার রং করতে ব্যবহার করা হয়; এটি পানিতে দ্রবীভূত না হয়ে ছড়িয়ে থাকে।',
    definitionEn:
        'Disperse dyes colour synthetic fibres like polyester; they stay dispersed in water rather than dissolving.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'vat-dye',
    termBn: 'ভ্যাট ডাই',
    termEn: 'Vat Dye',
    definitionBn:
        'ভ্যাট ডাই খুব পাকা রং দেয়; ডেনিমের নীল রং (ইন্ডিগো) ভ্যাট ডাইয়ের উদাহরণ।',
    definitionEn:
        'Vat dyes give very fast colours; indigo, the blue of denim, is a vat dye.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'direct-dye',
    termBn: 'ডাইরেক্ট ডাই',
    termEn: 'Direct Dye',
    definitionBn:
        'ডাইরেক্ট ডাই সরাসরি তুলায় লাগে, তবে ধোয়ার পাকাপোক্ততা কম; সস্তা রংয়ের কাজে ব্যবহার করা হয়।',
    definitionEn:
        'Direct dyes colour cotton directly but have low wash fastness; they are used for cheap dyeing.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'acid-dye',
    termBn: 'অ্যাসিড ডাই',
    termEn: 'Acid Dye',
    definitionBn:
        'অ্যাসিড ডাই উল, সিল্ক ও নাইলন রং করতে ব্যবহার করা হয়; অম্লীয় পরিবেশে ভালো কাজ করে।',
    definitionEn:
        'Acid dyes colour wool, silk and nylon; they work best in an acidic bath.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'pigment',
    termBn: 'পিগমেন্ট',
    termEn: 'Pigment',
    definitionBn:
        'পিগমেন্ট হলো ফাইবারে ঢোকে না, বরং আঠা দিয়ে ফ্যাব্রিকের ওপরে বসানো রং; প্রিন্টিংয়ে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'Pigments do not enter the fibre; they sit on the fabric held by a binder, and are mostly used in printing.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'exhaust-dyeing',
    termBn: 'এক্সহস্ট ডাইং',
    termEn: 'Exhaust Dyeing',
    definitionBn:
        'এক্সহস্ট ডাইংয়ে ফ্যাব্রিক ডাই বাথে ডুবিয়ে রাখা হয়, যতক্ষণ না ডাই পানি থেকে ফাইবারে চলে যায়।',
    definitionEn:
        'In exhaust dyeing the fabric is soaked in the dye bath until the dye moves from the water into the fibre.',
    category: 'dyeing',
    relatedCalcId: 'dy-bath',
  ),
  KbTerm(
    id: 'pad-dyeing',
    termBn: 'প্যাড ডাইং',
    termEn: 'Pad Dyeing',
    definitionBn:
        'প্যাড ডাইংয়ে ফ্যাব্রিক ডাই দ্রবণে ডুবিয়ে রোলারের চাপে অতিরিক্ত দ্রবণ চেপে বের করা হয়; ধারাবাহিক উৎপাদনে ব্যবহার করা হয়।',
    definitionEn:
        'In pad dyeing the fabric is dipped in dye liquor and squeezed between rollers; it is used for continuous production.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'dye-bath',
    termBn: 'ডাই বাথ',
    termEn: 'Dye Bath',
    definitionBn:
        'ডাই বাথ হলো ডাই, পানি ও কেমিক্যাল মেশানো দ্রবণ, যাতে ফ্যাব্রিক ডুবিয়ে রং করা হয়।',
    definitionEn:
        'A dye bath is the solution of dye, water and chemicals in which fabric is dyed.',
    category: 'dyeing',
    relatedCalcId: 'dy-bath',
  ),
  KbTerm(
    id: 'soda-ash',
    termBn: 'সোডা অ্যাশ',
    termEn: 'Soda Ash',
    definitionBn:
        'সোডা অ্যাশ রিঅ্যাকটিভ ডাইংয়ে পিএইচ বাড়িয়ে ডাইকে ফাইবারের সাথে বন্ধন করতে সাহায্য করে; সাধারণত ৫–২০ গ্রাম/লিটার ব্যবহার করা হয়।',
    definitionEn:
        'Soda ash raises the pH in reactive dyeing so the dye bonds with the fibre; it is typically used at 5-20 grams per litre.',
    category: 'dyeing',
    relatedCalcId: 'dy-chemical',
  ),
  KbTerm(
    id: 'salt',
    termBn: 'লবণ',
    termEn: 'Salt',
    definitionBn:
        'ডাইংয়ে লবণ ডাইকে পানি থেকে ফাইবারের দিকে ঠেলে দেয়; রিঅ্যাকটিভ ডাইংয়ে সাধারণত ৩০–৮০ গ্রাম/লিটার লবণ লাগে।',
    definitionEn:
        'Salt in dyeing pushes dye from the water towards the fibre; reactive dyeing typically uses 30-80 grams per litre.',
    category: 'dyeing',
    relatedCalcId: 'dy-liquor',
  ),
  KbTerm(
    id: 'fixation',
    termBn: 'ফিক্সেশন',
    termEn: 'Fixation',
    definitionBn:
        'ফিক্সেশন হলো ডাই ফাইবারের সাথে স্থায়ীভাবে বন্ধন হওয়ার প্রক্রিয়া; ভালো ফিক্সেশন না হলে রং ধোয়ার সময় উঠে যায়।',
    definitionEn:
        'Fixation is the process by which dye bonds permanently to the fibre; poor fixation means colour washes out.',
    category: 'dyeing',
    relatedCalcId: 'dy-shade',
  ),
  KbTerm(
    id: 'colour-fastness',
    termBn: 'কালার ফাস্টনেস',
    termEn: 'Colour Fastness',
    definitionBn:
        'কালার ফাস্টনেস হলো ধোয়া, ঘষা, আলো ও ঘামের বিরুদ্ধে রং কতটা টেকে, তার মাপ। ১–৫ স্কেলে মাপা হয়, ৫ সবচেয়ে ভালো।',
    definitionEn:
        'Colour fastness measures how well colour resists washing, rubbing, light and sweat. It is rated 1-5, with 5 the best.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'levelling-agent',
    termBn: 'লেভেলিং এজেন্ট',
    termEn: 'Levelling Agent',
    definitionBn:
        'লেভেলিং এজেন্ট ডাইকে ফ্যাব্রিকে সমানভাবে ছড়াতে সাহায্য করে, যাতে দাগ না পড়ে।',
    definitionEn:
        'A levelling agent helps dye spread evenly over the fabric so no patches appear.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'wetting-agent',
    termBn: 'ওয়েটিং এজেন্ট',
    termEn: 'Wetting Agent',
    definitionBn:
        'ওয়েটিং এজেন্ট ফ্যাব্রিকের পৃষ্ঠটান কমিয়ে পানি ও ডাইকে ফাইবারে দ্রুত ঢুকতে সাহায্য করে।',
    definitionEn:
        'A wetting agent lowers surface tension so water and dye enter the fibre faster.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'sequestering-agent',
    termBn: 'সিকোয়েস্টারিং এজেন্ট',
    termEn: 'Sequestering Agent',
    definitionBn:
        'সিকোয়েস্টারিং এজেন্ট পানির ধাতব আয়ন ধরে রাখে, যাতে সেগুলো ডাইংয়ে বাধা দিতে না পারে।',
    definitionEn:
        'A sequestering agent traps metal ions in the water so they cannot disturb dyeing.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'ph',
    termBn: 'পিএইচ',
    termEn: 'pH',
    definitionBn:
        'পিএইচ হলো দ্রবণের অম্লত্ব-ক্ষারত্বের মাপ, ০–১৪ স্কেলে। রিঅ্যাকটিভ ডাইংয়ে পিএইচ সাধারণত ১০–১১ রাখা হয়।',
    definitionEn:
        'pH measures how acidic or alkaline a solution is, on a 0-14 scale. Reactive dyeing usually runs at pH 10-11.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'dyeing-cost',
    termBn: 'ডাইং কস্ট',
    termEn: 'Dyeing Cost',
    definitionBn:
        'ডাইং কস্টে ডাই, কেমিক্যাল, পানি, বাষ্প ও শ্রমের খরচ ধরা হয়; প্রতি কেজি ফ্যাব্রিকে খরচ হিসাব করা হয়।',
    definitionEn:
        'Dyeing cost covers dye, chemicals, water, steam and labour, worked out per kg of fabric.',
    category: 'dyeing',
    relatedCalcId: 'dy-cost',
  ),
  KbTerm(
    id: 'recipe-scaling',
    termBn: 'রেসিপি স্কেলিং',
    termEn: 'Recipe Scaling',
    definitionBn:
        'রেসিপি স্কেলিং হলো ল্যাবের ছোট নমুনার ডাই রেসিপিকে বড় ব্যাচের ওজন অনুযায়ী বাড়ানো।',
    definitionEn:
        'Recipe scaling is enlarging a lab dip recipe in proportion to the bulk batch weight.',
    category: 'dyeing',
    relatedCalcId: 'dy-recipe',
  ),
  KbTerm(
    id: 'lab-dip',
    termBn: 'ল্যাব ডিপ',
    termEn: 'Lab Dip',
    definitionBn:
        'ল্যাব ডিপ হলো বড় উৎপাদনের আগে ছোট নমুনায় রং মিলিয়ে দেখা; শেড ঠিক হলে তবেই বাল্ক ডাইং করা হয়।',
    definitionEn:
        'A lab dip is a small trial dyeing to match the shade before bulk production; bulk dyeing starts only when the shade is approved.',
    category: 'dyeing',
    relatedCalcId: 'dy-recipe',
  ),
  KbTerm(
    id: 'bulk-dyeing',
    termBn: 'বাল্ক ডাইং',
    termEn: 'Bulk Dyeing',
    definitionBn:
        'বাল্ক ডাইং হলো ল্যাব ডিপ অনুমোদনের পর পুরো লটের ফ্যাব্রিক একসাথে রং করা।',
    definitionEn:
        'Bulk dyeing is dyeing the full fabric lot at once, after the lab dip is approved.',
    category: 'dyeing',
    relatedCalcId: 'dy-recipe',
  ),
  KbTerm(
    id: 'scouring',
    termBn: 'স্কাওয়ারিং',
    termEn: 'Scouring',
    definitionBn:
        'স্কাওয়ারিংয়ে গরম পানি ও ক্ষার দিয়ে ফ্যাব্রিক থেকে তেল, মোম ও ময়লা পরিষ্কার করা হয়; ডাইংয়ের আগের ধাপ এটি।',
    definitionEn:
        'Scouring cleans oil, wax and dirt from fabric with hot water and alkali; it is done before dyeing.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'bleaching',
    termBn: 'ব্লিচিং',
    termEn: 'Bleaching',
    definitionBn:
        'ব্লিচিংয়ে ফ্যাব্রিকের প্রাকৃতিক রং দূর করে সাদা করা হয়, যাতে হালকা শেডে রং করা যায়।',
    definitionEn:
        'Bleaching removes the natural colour of fabric to make it white, so light shades can be dyed.',
    category: 'dyeing',
  ),
  KbTerm(
    id: 'colour-matching',
    termBn: 'কালার ম্যাচিং',
    termEn: 'Colour Matching',
    definitionBn:
        'কালার ম্যাচিং হলো বায়ারের দেওয়া রঙের নমুনার সাথে ডাই করা ফ্যাব্রিকের রং মেলানো।',
    definitionEn:
        'Colour matching is making the dyed fabric match the colour standard given by the buyer.',
    category: 'dyeing',
    relatedCalcId: 'dy-shade',
  ),
  // ── Finishing ────────────────────────────────────────────────────────
  KbTerm(
    id: 'shrinkage',
    termBn: 'শ্রিংকেজ',
    termEn: 'Shrinkage',
    definitionBn:
        'শ্রিংকেজ হলো ধোয়ার পর ফ্যাব্রিকের দৈর্ঘ্য-প্রস্থের সংকোচনের শতাংশ। বেশি শ্রিংকেজ মানে পোশাক ধোয়ার পর ছোট হয়ে যাবে।',
    definitionEn:
        'Shrinkage is the percentage a fabric contracts in length and width after washing. High shrinkage means the garment will get smaller.',
    category: 'finishing',
    relatedCalcId: 'fi-shrinkage',
  ),
  KbTerm(
    id: 'stenter',
    termBn: 'স্টেনটার',
    termEn: 'Stenter',
    definitionBn:
        'স্টেনটার মেশিনে ফ্যাব্রিক টেনে প্রস্থ ঠিক করে গরমে শুকানো হয়; এতে ফ্যাব্রিকের মাপ স্থিতিশীল হয়।',
    definitionEn:
        'A stenter stretches fabric to the right width and dries it with heat, making its size stable.',
    category: 'finishing',
    relatedCalcId: 'fi-stenter',
  ),
  KbTerm(
    id: 'gsm-after-finishing',
    termBn: 'ফিনিশিংয়ের পর জিএসএম',
    termEn: 'GSM After Finishing',
    definitionBn:
        'ফিনিশিংয়ে ফ্যাব্রিকের প্রস্থ ও দৈর্ঘ্য বদলায়, তাই জিএসএমও বদলে যায়; গ্রে জিএসএম থেকে ফিনিশড জিএসএম হিসাব করা যায়।',
    definitionEn:
        'Finishing changes fabric width and length, so GSM changes too; finished GSM can be worked out from grey GSM.',
    category: 'finishing',
    relatedCalcId: 'fi-gsm-after',
  ),
  KbTerm(
    id: 'pad-pickup',
    termBn: 'প্যাড পিক-আপ',
    termEn: 'Pad Pick-up',
    definitionBn:
        'প্যাড পিক-আপ হলো প্যাডিংয়ের পর ফ্যাব্রিক নিজের ওজনের কত শতাংশ দ্রবণ ধরে রাখে। কেমিক্যাল ডোজ ঠিক করতে এটি জানা দরকার।',
    definitionEn:
        'Pad pick-up is the percentage of liquor a fabric holds after padding, relative to its own weight. It is needed to set chemical doses.',
    category: 'finishing',
    relatedCalcId: 'fi-pickup',
  ),
  KbTerm(
    id: 'calendering',
    termBn: 'ক্যালেন্ডারিং',
    termEn: 'Calendering',
    definitionBn:
        'ক্যালেন্ডারিংয়ে গরম রোলারের চাপে ফ্যাব্রিকের উপরিভাগ মসৃণ ও চকচকে করা হয়।',
    definitionEn:
        'Calendering presses fabric between hot rollers to make the surface smooth and shiny.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'singeing',
    termBn: 'সিঞ্জিং',
    termEn: 'Singeing',
    definitionBn:
        'সিঞ্জিংয়ে ফ্যাব্রিকের গায়ের বেরিয়ে থাকা ফাইবার আগুনের শিখায় পুড়িয়ে পরিষ্কার করা হয়।',
    definitionEn:
        'Singeing burns off protruding fibres from the fabric surface with a flame.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'mercerising',
    termBn: 'মার্সেরাইজিং',
    termEn: 'Mercerising',
    definitionBn:
        'মার্সেরাইজিংয়ে তুলা ফ্যাব্রিককে কস্টিক সোডায় ডুবিয়ে টানটান করা হয়; এতে ফ্যাব্রিক চকচকে হয় ও রং ভালো ধরে।',
    definitionEn:
        'Mercerising treats cotton fabric with caustic soda under tension; it adds lustre and improves dye uptake.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'sanforizing',
    termBn: 'স্যানফোরাইজিং',
    termEn: 'Sanforizing',
    definitionBn:
        'স্যানফোরাইজিং হলো ধোয়ার পরের শ্রিংকেজ কমানোর ফিনিশ; এটি ফ্যাব্রিককে আগে থেকেই সংকুচিত করে দেয়।',
    definitionEn:
        'Sanforizing is a finish that reduces wash shrinkage by pre-shrinking the fabric.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'softener',
    termBn: 'সফটেনার',
    termEn: 'Softener',
    definitionBn:
        'সফটেনার হলো কেমিক্যাল, যা ফ্যাব্রিককে নরম ও মসৃণ করে; হাতের অনুভূতি ভালো করতে ব্যবহার করা হয়।',
    definitionEn:
        'A softener is a chemical that makes fabric soft and smooth, improving the hand feel.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'resin-finishing',
    termBn: 'রেজিন ফিনিশিং',
    termEn: 'Resin Finishing',
    definitionBn:
        'রেজিন ফিনিশিংয়ে ফ্যাব্রিকে রেজিন লাগিয়ে কুঁচকে যাওয়া কমানো হয়; সহজে ইস্ত্রি করা যায় এমন ফ্যাব্রিক তৈরিতে ব্যবহার করা হয়।',
    definitionEn:
        'Resin finishing applies resin to reduce creasing; it is used for easy-iron fabrics.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'water-repellent',
    termBn: 'ওয়াটার রিপেলেন্ট',
    termEn: 'Water Repellent',
    definitionBn:
        'ওয়াটার রিপেলেন্ট ফিনিশ ফ্যাব্রিকের ওপরে পানি জমতে দেয় না; বৃষ্টির পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'A water repellent finish stops water from soaking into fabric; it is used for rainwear.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'flame-retardant',
    termBn: 'ফ্লেম রিটারড্যান্ট',
    termEn: 'Flame Retardant',
    definitionBn:
        'ফ্লেম রিটারড্যান্ট ফিনিশ ফ্যাব্রিককে আগুনে ধীরে জ্বলতে সাহায্য করে; সুরক্ষা পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'A flame retardant finish makes fabric burn slowly; it is used for protective clothing.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'heat-setting',
    termBn: 'হিট সেটিং',
    termEn: 'Heat Setting',
    definitionBn:
        'হিট সেটিংয়ে পলিয়েস্টারের মতো সিনথেটিক ফ্যাব্রিক গরমে প্রস্থ ও আকার স্থির করা হয়, যাতে পরে শ্রিংকেজ না হয়।',
    definitionEn:
        'Heat setting fixes the width and shape of synthetic fabrics like polyester with heat, so they do not shrink later.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'compacting',
    termBn: 'কমপ্যাক্টিং',
    termEn: 'Compacting',
    definitionBn:
        'কমপ্যাক্টিংয়ে নিট ফ্যাব্রিককে যান্ত্রিকভাবে সংকুচিত করে ধোয়ার পরের শ্রিংকেজ কমানো হয়।',
    definitionEn:
        'Compacting mechanically compresses knit fabric to reduce wash shrinkage.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'brushing',
    termBn: 'ব্রাশিং',
    termEn: 'Brushing',
    definitionBn:
        'ব্রাশিংয়ে ফ্যাব্রিকের গায়ে নরম লোম তোলা হয়; ফ্লিস ও ফ্ল্যানেলের নরম ভাব এভাবেই আসে।',
    definitionEn:
        'Brushing raises a soft pile on the fabric surface; that is how fleece and flannel get their softness.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'shearing',
    termBn: 'শিয়ারিং',
    termEn: 'Shearing',
    definitionBn:
        'শিয়ারিংয়ে ফ্যাব্রিকের গায়ের অতিরিক্ত লোম সমান করে কেটে ফেলা হয়, যাতে উপরিভাগ সমান দেখায়।',
    definitionEn:
        'Shearing trims raised fibres on the fabric to an even height so the surface looks uniform.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'coating',
    termBn: 'কোটিং',
    termEn: 'Coating',
    definitionBn:
        'কোটিংয়ে ফ্যাব্রিকের ওপরে প্লাস্টিক বা রাবারের স্তর দেওয়া হয়; পানি ও বাতাস ঢুকতে না দেওয়ার কাজে ব্যবহার করা হয়।',
    definitionEn:
        'Coating puts a layer of plastic or rubber on fabric; it is used to block water and wind.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'lamination',
    termBn: 'ল্যামিনেশন',
    termEn: 'Lamination',
    definitionBn:
        'ল্যামিনেশনে দুই বা ততোধিক ফ্যাব্রিক স্তর আঠা দিয়ে জোড়া দেওয়া হয়; জ্যাকেট ও কারিগরি ফ্যাব্রিকে ব্যবহার করা হয়।',
    definitionEn:
        'Lamination bonds two or more fabric layers with adhesive; it is used for jackets and technical fabrics.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'bow-skew',
    termBn: 'বো ও স্কিউ',
    termEn: 'Bow and Skew',
    definitionBn:
        'বো ও স্কিউ হলো ফ্যাব্রিকের আড়াআড়ি সুতার বাঁকা অবস্থা; বেশি বো-স্কিউ থাকলে পোশাকের সেলাই বেঁকে যায়।',
    definitionEn:
        'Bow and skew are distortions of the crosswise yarns in a fabric; too much of them makes garment seams twist.',
    category: 'finishing',
  ),
  KbTerm(
    id: 'width-control',
    termBn: 'প্রস্থ নিয়ন্ত্রণ',
    termEn: 'Width Control',
    definitionBn:
        'স্টেনটারে ফ্যাব্রিকের প্রস্থ ঠিক রাখা হয়; প্রস্থ কমলে জিএসএম বাড়ে ও কাপড়ের পরিমাণ কমে।',
    definitionEn:
        'Width is controlled on the stenter; a narrower width raises GSM and reduces the metres of cloth.',
    category: 'finishing',
    relatedCalcId: 'fi-stenter',
  ),
  // ── Printing ─────────────────────────────────────────────────────────
  KbTerm(
    id: 'print-paste',
    termBn: 'প্রিন্ট পেস্ট',
    termEn: 'Print Paste',
    definitionBn:
        'প্রিন্ট পেস্ট হলো রং, থিকেনার ও কেমিক্যালের ঘন মিশ্রণ, যা স্ক্রিন দিয়ে ফ্যাব্রিকে লাগানো হয়।',
    definitionEn:
        'Print paste is a thick mixture of colour, thickener and chemicals, applied to fabric through a screen.',
    category: 'printing',
    relatedCalcId: 'pr-paste',
  ),
  KbTerm(
    id: 'screen-printing',
    termBn: 'স্ক্রিন প্রিন্টিং',
    termEn: 'Screen Printing',
    definitionBn:
        'স্ক্রিন প্রিন্টিংয়ে জালির ওপর নকশা বানিয়ে স্কুইজি দিয়ে পেস্ট চেপে ফ্যাব্রিকে রং লাগানো হয়।',
    definitionEn:
        'In screen printing a design is made on a mesh screen and paste is pushed through it with a squeegee.',
    category: 'printing',
    relatedCalcId: 'pr-production',
  ),
  KbTerm(
    id: 'rotary-screen',
    termBn: 'রোটারি স্ক্রিন',
    termEn: 'Rotary Screen',
    definitionBn:
        'রোটারি স্ক্রিন হলো গোলাকার সিলিন্ডার আকৃতির স্ক্রিন; ধারাবাহিকভাবে ফ্যাব্রিক প্রিন্ট করতে ব্যবহার করা হয়।',
    definitionEn:
        'A rotary screen is a cylindrical screen used for continuous fabric printing.',
    category: 'printing',
    relatedCalcId: 'pr-production',
  ),
  KbTerm(
    id: 'repeat',
    termBn: 'রিপিট',
    termEn: 'Repeat',
    definitionBn:
        'রিপিট হলো প্রিন্ট নকশার একক অংশ, যা ফ্যাব্রিকজুড়ে বারবার ছাপা হয়। স্ক্রিনের আকার রিপিটের আকার দিয়ে ঠিক হয়।',
    definitionEn:
        'A repeat is the unit of a print design that is printed over and over across the fabric. Screen size is set by the repeat size.',
    category: 'printing',
    relatedCalcId: 'pr-repeat',
  ),
  KbTerm(
    id: 'pigment-printing',
    termBn: 'পিগমেন্ট প্রিন্টিং',
    termEn: 'Pigment Printing',
    definitionBn:
        'পিগমেন্ট প্রিন্টিংয়ে রং ফাইবারে না ঢুকে আঠা দিয়ে ফ্যাব্রিকের ওপরে বসে; সব ফাইবারে একই পদ্ধতি চলে।',
    definitionEn:
        'In pigment printing the colour sits on the fabric held by binder instead of entering the fibre; the same method works on all fibres.',
    category: 'printing',
  ),
  KbTerm(
    id: 'reactive-printing',
    termBn: 'রিঅ্যাকটিভ প্রিন্টিং',
    termEn: 'Reactive Printing',
    definitionBn:
        'রিঅ্যাকটিভ প্রিন্টিংয়ে ডাই তুলা ফাইবারের সাথে বন্ধন তৈরি করে; রং পাকা ও উজ্জ্বল হয়।',
    definitionEn:
        'In reactive printing the dye bonds with cotton fibre; the colours are fast and bright.',
    category: 'printing',
  ),
  KbTerm(
    id: 'discharge-printing',
    termBn: 'ডিসচার্জ প্রিন্টিং',
    termEn: 'Discharge Printing',
    definitionBn:
        'ডিসচার্জ প্রিন্টিংয়ে আগে রং করা ফ্যাব্রিকের রং নির্দিষ্ট জায়গা থেকে তুলে নতুন রং বসানো হয়।',
    definitionEn:
        'In discharge printing colour is removed from selected areas of a dyed fabric and replaced with a new colour.',
    category: 'printing',
  ),
  KbTerm(
    id: 'sublimation',
    termBn: 'সাবলিমেশন',
    termEn: 'Sublimation',
    definitionBn:
        'সাবলিমেশন প্রিন্টিংয়ে গরমে ডাই বাষ্প হয়ে পলিয়েস্টার ফাইবারে ঢোকে; স্পোর্টসওয়্যারে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'In sublimation printing heat turns dye into vapour that enters polyester fibre; it is common in sportswear.',
    category: 'printing',
  ),
  KbTerm(
    id: 'block-printing',
    termBn: 'ব্লক প্রিন্টিং',
    termEn: 'Block Printing',
    definitionBn:
        'ব্লক প্রিন্টিং হলো কাঠের ব্লকে রং লাগিয়ে হাতে ছাপ দেওয়ার পুরনো পদ্ধতি।',
    definitionEn:
        'Block printing is the old hand method of stamping designs with a carved wooden block.',
    category: 'printing',
  ),
  KbTerm(
    id: 'digital-printing',
    termBn: 'ডিজিটাল প্রিন্টিং',
    termEn: 'Digital Printing',
    definitionBn:
        'ডিজিটাল প্রিন্টিংয়ে কম্পিউটারের নকশা সরাসরি ফ্যাব্রিকে ছাপা হয়; ছোট লট ও জটিল নকশার জন্য উপযোগী।',
    definitionEn:
        'In digital printing a computer design is printed straight onto fabric; it suits small lots and complex designs.',
    category: 'printing',
  ),
  KbTerm(
    id: 'engraving',
    termBn: 'এনগ্রেভিং',
    termEn: 'Engraving',
    definitionBn:
        'এনগ্রেভিং হলো রোটারি স্ক্রিনে নকশা খোদাই করার কাজ; নকশার সূক্ষ্মতা এতে নির্ধারিত হয়।',
    definitionEn:
        'Engraving is carving the design into a rotary screen; it sets how fine the design can be.',
    category: 'printing',
  ),
  KbTerm(
    id: 'squeegee',
    termBn: 'স্কুইজি',
    termEn: 'Squeegee',
    definitionBn:
        'স্কুইজি হলো রাবারের ব্লেড, যা দিয়ে স্ক্রিনের ওপর পেস্ট চেপে ফ্যাব্রিকে লাগানো হয়।',
    definitionEn:
        'A squeegee is the rubber blade that pushes paste through a screen onto fabric.',
    category: 'printing',
  ),
  KbTerm(
    id: 'print-production',
    termBn: 'প্রিন্ট প্রডাকশন',
    termEn: 'Print Production',
    definitionBn:
        'প্রিন্ট প্রডাকশন নির্ভর করে মেশিনের গতি, রিপিটের আকার, রঙের সংখ্যা ও দক্ষতার ওপর।',
    definitionEn:
        'Print production depends on machine speed, repeat size, number of colours and efficiency.',
    category: 'printing',
    relatedCalcId: 'pr-production',
  ),
  KbTerm(
    id: 'thickener',
    termBn: 'থিকেনার',
    termEn: 'Thickener',
    definitionBn:
        'থিকেনার প্রিন্ট পেস্টকে ঘন করে, যাতে রং ফ্যাব্রিকে ছড়িয়ে না পড়ে ও নকশা স্পষ্ট থাকে।',
    definitionEn:
        'A thickener makes print paste thick so the colour does not spread and the design stays sharp.',
    category: 'printing',
    relatedCalcId: 'pr-paste',
  ),
  // ── Garments ─────────────────────────────────────────────────────────
  KbTerm(
    id: 'line-efficiency',
    termBn: 'লাইন এফিশিয়েন্সি',
    termEn: 'Line Efficiency',
    definitionBn:
        'লাইন এফিশিয়েন্সি হলো লাইনে তৈরি পোশাকের মোট মিনিটের তুলনায় উপলব্ধ মিনিটের শতাংশ। বেশি এফিশিয়েন্সি মানে লাইন ভালো চলছে।',
    definitionEn:
        'Line efficiency is the percentage of available minutes turned into produced minutes on a sewing line. Higher efficiency means the line runs well.',
    category: 'garments',
    relatedCalcId: 'gm-efficiency',
  ),
  KbTerm(
    id: 'consumption',
    termBn: 'কনসাম্পশন',
    termEn: 'Consumption',
    definitionBn:
        'কনসাম্পশন হলো এক পিস পোশাক তৈরিতে যত মিটার ফ্যাব্রিক লাগে, তা মার্কারসহ ও মার্কার ছাড়া হিসাব করা হয়।',
    definitionEn:
        'Consumption is the metres of fabric needed for one garment, worked out with and without the marker.',
    category: 'garments',
    relatedCalcId: 'gm-consumption',
  ),
  KbTerm(
    id: 'marker',
    termBn: 'মার্কার',
    termEn: 'Marker',
    definitionBn:
        'মার্কার হলো ফ্যাব্রিকের ওপর প্যাটার্নের অংশগুলো সাজানোর নকশা; ভালো মার্কারে ফ্যাব্রিকের অপচয় কম হয়।',
    definitionEn:
        'A marker is the layout of pattern pieces on fabric; a good marker wastes less fabric.',
    category: 'garments',
    relatedCalcId: 'gm-consumption',
  ),
  KbTerm(
    id: 'marker-efficiency',
    termBn: 'মার্কার এফিশিয়েন্সি',
    termEn: 'Marker Efficiency',
    definitionBn:
        'মার্কার এফিশিয়েন্সি হলো মার্কারের মোট জায়গার কত ভাগ প্যাটার্নের অংশ দিয়ে ঢাকা; বেশি হলে অপচয় কম।',
    definitionEn:
        'Marker efficiency is the percentage of the marker area covered by pattern pieces; higher means less waste.',
    category: 'garments',
    relatedCalcId: 'gm-consumption',
  ),
  KbTerm(
    id: 'target',
    termBn: 'টার্গেট',
    termEn: 'Target',
    definitionBn:
        'টার্গেট হলো এক লাইনে এক ঘণ্টায় বা এক দিনে যত পিস পোশাক তৈরি করতে হবে, তার সংখ্যা; এসএমভি ও জনবল থেকে হিসাব করা হয়।',
    definitionEn:
        'Target is the number of pieces one line must make in an hour or a day, worked out from SMV and manpower.',
    category: 'garments',
    relatedCalcId: 'gm-target',
  ),
  KbTerm(
    id: 'costing',
    termBn: 'কস্টিং',
    termEn: 'Costing',
    definitionBn:
        'কস্টিং হলো এক পিস পোশাকের মোট খরচ হিসাব; ফ্যাব্রিক, ট্রিমস, সিএম ও লাভ ধরা হয়।',
    definitionEn:
        'Costing is working out the total cost of one garment, including fabric, trims, CM and profit.',
    category: 'garments',
    relatedCalcId: 'gm-costing',
  ),
  KbTerm(
    id: 'cm-cost',
    termBn: 'সিএম',
    termEn: 'CM',
    definitionBn:
        'সিএম (Cost of Making) হলো কাটিং, সেলাই ও ফিনিশিং বাবদ প্রতি পিসের খরচ; ফ্যাব্রিকের খরচ এর মধ্যে ধরা হয় না।',
    definitionEn:
        'CM (Cost of Making) is the per-piece cost of cutting, sewing and finishing, excluding the fabric cost.',
    category: 'garments',
    relatedCalcId: 'gm-costing',
  ),
  KbTerm(
    id: 'thread-consumption',
    termBn: 'সেলাই সুতার খরচ',
    termEn: 'Sewing Thread Consumption',
    definitionBn:
        'সেলাই সুতার খরচ হলো এক পিস পোশাক সেলাই করতে যত মিটার সুতা লাগে; সিমের দৈর্ঘ্য ও সেলাইয়ের ধরন দিয়ে হিসাব করা হয়।',
    definitionEn:
        'Sewing thread consumption is the metres of thread needed to sew one garment, worked out from seam length and stitch type.',
    category: 'garments',
    relatedCalcId: 'gm-thread',
  ),
  KbTerm(
    id: 'seam',
    termBn: 'সিম',
    termEn: 'Seam',
    definitionBn:
        'সিম হলো দুটি কাপড়ের অংশ সেলাই করে জোড়া দেওয়ার জায়গা; সিমের ধরন পোশাকের শক্তি ঠিক করে।',
    definitionEn:
        'A seam is where two pieces of cloth are stitched together; the seam type sets the strength of the join.',
    category: 'garments',
  ),
  KbTerm(
    id: 'spi',
    termBn: 'এসপিআই',
    termEn: 'SPI',
    definitionBn:
        'এসপিআই হলো প্রতি ইঞ্চিতে সেলাইয়ের সংখ্যা; এসপিআই বেশি হলে সেলাই ঘন ও শক্ত হয়।',
    definitionEn:
        'SPI is the number of stitches per inch; higher SPI means a denser, stronger stitch.',
    category: 'garments',
  ),
  KbTerm(
    id: 'allowance',
    termBn: 'অ্যালাউন্স',
    termEn: 'Allowance',
    definitionBn:
        'অ্যালাউন্স হলো সেলাইয়ের জন্য প্যাটার্নে রাখা বাড়তি কাপড়; সাধারণত সিমে ১ সেমি রাখা হয়।',
    definitionEn:
        'Allowance is the extra cloth left in a pattern for sewing; usually 1 cm is kept at seams.',
    category: 'garments',
  ),
  KbTerm(
    id: 'grading',
    termBn: 'গ্রেডিং',
    termEn: 'Grading',
    definitionBn:
        'গ্রেডিং হলো একটি সাইজের প্যাটার্ন থেকে ছোট-বড় সব সাইজের প্যাটার্ন বানানো।',
    definitionEn:
        'Grading is making all sizes of a pattern from one base size.',
    category: 'garments',
  ),
  KbTerm(
    id: 'pattern',
    termBn: 'প্যাটার্ন',
    termEn: 'Pattern',
    definitionBn:
        'প্যাটার্ন হলো কাগজ বা বোর্ডে আঁকা পোশাকের অংশের আকৃতি, যার সাহায্যে ফ্যাব্রিক কাটা হয়।',
    definitionEn:
        'A pattern is the paper or board shape of a garment piece, used to cut the fabric.',
    category: 'garments',
  ),
  KbTerm(
    id: 'cutting',
    termBn: 'কাটিং',
    termEn: 'Cutting',
    definitionBn:
        'কাটিংয়ে মার্কার অনুযায়ী ফ্যাব্রিকের স্তর কেটে পোশাকের অংশ আলাদা করা হয়।',
    definitionEn:
        'Cutting slices layers of fabric along the marker to separate the garment pieces.',
    category: 'garments',
  ),
  KbTerm(
    id: 'wip',
    termBn: 'ডব্লিউআইপি',
    termEn: 'WIP',
    definitionBn:
        'ডব্লিউআইপি (Work In Progress) হলো লাইনে অর্ধেক তৈরি অবস্থায় থাকা পোশাকের সংখ্যা; বেশি ডব্লিউআইপি মানে লাইনে জট।',
    definitionEn:
        'WIP (Work In Progress) is the number of half-made garments on a line; too much WIP means a bottleneck.',
    category: 'garments',
    relatedCalcId: 'gm-line',
  ),
  KbTerm(
    id: 'line-capacity',
    termBn: 'লাইন ক্যাপাসিটি',
    termEn: 'Line Capacity',
    definitionBn:
        'লাইন ক্যাপাসিটি হলো একটি লাইন এক দিনে সর্বোচ্চ যত পিস তৈরি করতে পারে।',
    definitionEn:
        'Line capacity is the maximum number of pieces one line can make in a day.',
    category: 'garments',
    relatedCalcId: 'gm-line',
  ),
  KbTerm(
    id: 'fabric-costing-gmt',
    termBn: 'ফ্যাব্রিক কস্টিং',
    termEn: 'Fabric Costing',
    definitionBn:
        'ফ্যাব্রিক কস্টিং হলো পোশাকের জন্য ফ্যাব্রিকের মোট খরচ; কনসাম্পশন ও ফ্যাব্রিকের দামের গুণফল দিয়ে হিসাব করা হয়।',
    definitionEn:
        'Fabric costing is the total fabric cost for a garment, worked out from consumption times fabric price.',
    category: 'garments',
    relatedCalcId: 'gm-fabric-cost',
  ),
  // ── Quality / TTQC ───────────────────────────────────────────────────
  KbTerm(
    id: 'aql',
    termBn: 'একিউএল',
    termEn: 'AQL',
    definitionBn:
        'একিউএল (Acceptable Quality Level) হলো লটে গ্রহণযোগ্য সর্বোচ্চ ত্রুটির মাত্রা, শতাংশে। সাধারণত ১.০, ১.৫ বা ২.৫ ব্যবহার করা হয়।',
    definitionEn:
        'AQL (Acceptable Quality Level) is the highest defect level accepted in a lot, stated as a percentage. Common values are 1.0, 1.5 and 2.5.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),
  KbTerm(
    id: 'dhu',
    termBn: 'ডিএইচইউ',
    termEn: 'DHU',
    definitionBn:
        'ডিএইচইউ (Defects per Hundred Units) হলো প্রতি ১০০ পিসে মোট ত্রুটির সংখ্যা; মোট ত্রুটি ÷ পরীক্ষিত পিস × ১০০ দিয়ে হিসাব করা হয়।',
    definitionEn:
        'DHU (Defects per Hundred Units) is the total defects found per 100 pieces, worked out as total defects divided by pieces inspected, times 100.',
    category: 'ttqc',
    relatedCalcId: 'tt-defect',
  ),
  KbTerm(
    id: 'defect',
    termBn: 'ডিফেক্ট',
    termEn: 'Defect',
    definitionBn:
        'ডিফেক্ট হলো পণ্যের এমন ত্রুটি, যা মানের চাহিদা পূরণ করে না; ক্রিটিক্যাল, মেজর ও মাইনর — এই তিন ভাগে ভাগ করা হয়।',
    definitionEn:
        'A defect is a fault that fails the quality requirement; defects are classed as critical, major or minor.',
    category: 'ttqc',
    relatedCalcId: 'tt-defect',
  ),
  KbTerm(
    id: 'four-point-system',
    termBn: 'ফোর পয়েন্ট সিস্টেম',
    termEn: 'Four Point System',
    definitionBn:
        'ফোর পয়েন্ট সিস্টেমে ফ্যাব্রিকের ত্রুটির আকার অনুযায়ী ১–৪ পয়েন্ট দেওয়া হয়; মোট পয়েন্ট দিয়ে ফ্যাব্রিকের গ্রেড ঠিক করা হয়।',
    definitionEn:
        'In the four point system fabric faults are given 1-4 points by size; the total points set the fabric grade.',
    category: 'ttqc',
    relatedCalcId: 'tt-quality',
  ),
  KbTerm(
    id: 'inspection',
    termBn: 'ইন্সপেকশন',
    termEn: 'Inspection',
    definitionBn:
        'ইন্সপেকশন হলো পণ্যের মান যাচাই করার জন্য নমুনা পরীক্ষা করা; লট গ্রহণ বা বাতিলের সিদ্ধান্ত এখান থেকেই আসে।',
    definitionEn:
        'Inspection is checking samples of a product to judge its quality; the lot is accepted or rejected from it.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),
  KbTerm(
    id: 'sampling',
    termBn: 'স্যাম্পলিং',
    termEn: 'Sampling',
    definitionBn:
        'স্যাম্পলিং হলো পুরো লটের বদলে কিছু পিস পরীক্ষা করে পুরো লটের মান অনুমান করা।',
    definitionEn:
        'Sampling is testing a few pieces instead of the whole lot, to judge the quality of the lot.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),
  KbTerm(
    id: 'lot',
    termBn: 'লট',
    termEn: 'Lot',
    definitionBn:
        'লট হলো একই শর্তে তৈরি পণ্যের একটি ব্যাচ; ইন্সপেকশনে লট একক হিসেবে গ্রহণ বা বাতিল করা হয়।',
    definitionEn:
        'A lot is a batch of products made under the same conditions; in inspection a lot is accepted or rejected as one unit.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),
  KbTerm(
    id: 'sample-size',
    termBn: 'স্যাম্পল সাইজ',
    termEn: 'Sample Size',
    definitionBn:
        'স্যাম্পল সাইজ হলো লট থেকে পরীক্ষার জন্য নেওয়া পিসের সংখ্যা; লটের আকার ও ইন্সপেকশন লেভেল দিয়ে ঠিক হয়।',
    definitionEn:
        'Sample size is the number of pieces taken from a lot for inspection; it is set by lot size and inspection level.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),];
