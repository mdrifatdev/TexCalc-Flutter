// Part of the Knowledge Base glossary — see knowledge_base.dart.
// Split into three files so no single file exceeds the ~128 KiB
// push limit (the full 249-term list in one file is ~145 KiB).
part of 'knowledge_base.dart';

const List<KbTerm> kbTermsC = [

  KbTerm(
    id: 'accept-reject',
    termBn: 'অ্যাকসেপ্ট ও রিজেক্ট',
    termEn: 'Accept and Reject',
    definitionBn:
        'অ্যাকসেপ্ট সংখ্যা হলো সর্বোচ্চ যত ত্রুটি থাকলে লট গ্রহণ করা যায়; এর বেশি হলে লট বাতিল হয়।',
    definitionEn:
        'The accept number is the most defects a lot may have and still be accepted; more than that means rejection.',
    category: 'ttqc',
    relatedCalcId: 'tt-aql',
  ),
  KbTerm(
    id: 'critical-defect',
    termBn: 'ক্রিটিক্যাল ডিফেক্ট',
    termEn: 'Critical Defect',
    definitionBn:
        'ক্রিটিক্যাল ডিফেক্ট হলো এমন ত্রুটি, যা ব্যবহারকারীর নিরাপত্তার জন্য বিপজ্জনক; একটি ক্রিটিক্যাল ডিফেক্টেই লট বাতিল হতে পারে।',
    definitionEn:
        'A critical defect is a fault that is dangerous for the user; one critical defect can reject a lot.',
    category: 'ttqc',
    relatedCalcId: 'tt-defect',
  ),
  KbTerm(
    id: 'major-defect',
    termBn: 'মেজর ডিফেক্ট',
    termEn: 'Major Defect',
    definitionBn:
        'মেজর ডিফেক্ট হলো পণ্যের কাজ বা চেহারায় স্পষ্ট সমস্যা; একিউএল সীমার বেশি মেজর ডিফেক্ট থাকলে লট বাতিল হয়।',
    definitionEn:
        'A major defect is a clear fault in how a product works or looks; too many major defects reject a lot.',
    category: 'ttqc',
    relatedCalcId: 'tt-defect',
  ),
  KbTerm(
    id: 'minor-defect',
    termBn: 'মাইনর ডিফেক্ট',
    termEn: 'Minor Defect',
    definitionBn:
        'মাইনর ডিফেক্ট হলো ছোটখাটো ত্রুটি, যা পণ্যের ব্যবহারে বাধা দেয় না; নির্দিষ্ট সীমার মধ্যে গ্রহণযোগ্য।',
    definitionEn:
        'A minor defect is a small fault that does not stop the product being used; it is accepted within limits.',
    category: 'ttqc',
    relatedCalcId: 'tt-defect',
  ),
  KbTerm(
    id: 'shade-variation',
    termBn: 'শেড ভ্যারিয়েশন',
    termEn: 'Shade Variation',
    definitionBn:
        'শেড ভ্যারিয়েশন হলো একই লটের ফ্যাব্রিকে রঙের পার্থক্য; বেশি পার্থক্য থাকলে পোশাকে দাগের মতো দেখায়।',
    definitionEn:
        'Shade variation is colour difference within one lot of fabric; too much of it shows as patches in garments.',
    category: 'ttqc',
    relatedCalcId: 'tt-fabric',
  ),
  KbTerm(
    id: 'fabric-inspection',
    termBn: 'ফ্যাব্রিক ইন্সপেকশন',
    termEn: 'Fabric Inspection',
    definitionBn:
        'ফ্যাব্রিক ইন্সপেকশনে আলোর নিচে কাপড় খুলে ত্রুটি খোঁজা হয়; ফোর পয়েন্ট সিস্টেমে পয়েন্ট দিয়ে গ্রেড দেওয়া হয়।',
    definitionEn:
        'In fabric inspection cloth is unrolled under light and checked for faults; points are given by the four point system.',
    category: 'ttqc',
    relatedCalcId: 'tt-fabric',
  ),
  KbTerm(
    id: 'sample-gsm',
    termBn: 'স্যাম্পল জিএসএম',
    termEn: 'Sample GSM',
    definitionBn:
        'স্যাম্পল জিএসএম হলো ফ্যাব্রিকের ছোট টুকরো কেটে ওজন করে জিএসএম বের করার পদ্ধতি।',
    definitionEn:
        'Sample GSM is the method of cutting a small piece of fabric, weighing it and working out the GSM.',
    category: 'ttqc',
    relatedCalcId: 'tt-sample-gsm',
  ),
  KbTerm(
    id: 'tensile-strength',
    termBn: 'টেনসাইল স্ট্রেনথ',
    termEn: 'Tensile Strength',
    definitionBn:
        'টেনসাইল স্ট্রেনথ হলো ফ্যাব্রিক ছিঁড়তে যত টান লাগে; নিট ও ওভেন ফ্যাব্রিকের মান যাচাইয়ে ব্যবহার করা হয়।',
    definitionEn:
        'Tensile strength is the pulling force needed to tear a fabric; it is used to judge woven and knit fabric quality.',
    category: 'ttqc',
    relatedCalcId: 'tt-fabric',
  ),
  KbTerm(
    id: 'tearing-strength',
    termBn: 'টিয়ারিং স্ট্রেনথ',
    termEn: 'Tearing Strength',
    definitionBn:
        'টিয়ারিং স্ট্রেনথ হলো ফ্যাব্রিকে ছেঁড়া শুরু হয়ে তা বাড়তে যত বল লাগে; পোশাকের টেকসই ভাব বোঝায়।',
    definitionEn:
        'Tearing strength is the force needed to keep a tear growing in fabric; it shows how durable a garment is.',
    category: 'ttqc',
    relatedCalcId: 'tt-fabric',
  ),
  KbTerm(
    id: 'pilling',
    termBn: 'পিলিং',
    termEn: 'Pilling',
    definitionBn:
        'পিলিং হলো ফ্যাব্রিকের গায়ে ঘষায় ছোট ছোট গুটি তৈরি হওয়া; হেয়ারিনেস বেশি সুতায় পিলিং বেশি হয়।',
    definitionEn:
        'Pilling is the formation of small balls on a fabric surface from rubbing; yarns with high hairiness pill more.',
    category: 'ttqc',
    relatedCalcId: 'tt-fabric',
  ),
  KbTerm(
    id: 'dimensional-stability',
    termBn: 'ডাইমেনশনাল স্টেবিলিটি',
    termEn: 'Dimensional Stability',
    definitionBn:
        'ডাইমেনশনাল স্টেবিলিটি হলো ধোয়ার পর ফ্যাব্রিকের মাপ কতটা ঠিক থাকে; ভালো স্টেবিলিটি মানে শ্রিংকেজ কম।',
    definitionEn:
        'Dimensional stability is how well a fabric keeps its size after washing; good stability means low shrinkage.',
    category: 'ttqc',
    relatedCalcId: 'fi-shrinkage',
  ),
  KbTerm(
    id: 'quality-control',
    termBn: 'কোয়ালিটি কন্ট্রোল',
    termEn: 'Quality Control',
    definitionBn:
        'কোয়ালিটি কন্ট্রোল হলো উৎপাদনের সময় ত্রুটি ধরে তা ঠিক করা; আর কোয়ালিটি অ্যাশিওরেন্স হলো ত্রুটি যাতে না হয়, তার ব্যবস্থা করা।',
    definitionEn:
        'Quality control is finding and fixing faults during production; quality assurance is arranging the process so faults do not happen.',
    category: 'ttqc',
    relatedCalcId: 'tt-quality',
  ),
  // ── IE / Production ──────────────────────────────────────────────────
  KbTerm(
    id: 'smv',
    termBn: 'এসএমভি',
    termEn: 'SMV',
    definitionBn:
        'এসএমভি (Standard Minute Value) হলো একটি কাজ স্বাভাবিক গতিতে করতে যত মিনিট লাগে; লাইন টার্গেট ও কস্টিংয়ে ব্যবহার করা হয়।',
    definitionEn:
        'SMV (Standard Minute Value) is the minutes a job takes at a normal pace; it is used for line targets and costing.',
    category: 'ie',
    relatedCalcId: 'ie-smv',
  ),
  KbTerm(
    id: 'sam',
    termBn: 'এসএএম',
    termEn: 'SAM',
    definitionBn:
        'এসএএম (Standard Allowed Minute) এসএমভিরই আরেক নাম; এক পিস পোশাক তৈরিতে বরাদ্দ মোট মিনিট বোঝায়।',
    definitionEn:
        'SAM (Standard Allowed Minute) is another name for SMV; it is the total minutes allowed to make one garment.',
    category: 'ie',
    relatedCalcId: 'ie-smv',
  ),
  KbTerm(
    id: 'cycle-time',
    termBn: 'সাইকেল টাইম',
    termEn: 'Cycle Time',
    definitionBn:
        'সাইকেল টাইম হলো একটি অপারেশন শেষ করতে যত সময় লাগে; লাইনের সবচেয়ে ধীর অপারেশনই লাইনের গতি ঠিক করে।',
    definitionEn:
        'Cycle time is the time one operation takes; the slowest operation sets the speed of the whole line.',
    category: 'ie',
    relatedCalcId: 'ie-line-balance',
  ),
  KbTerm(
    id: 'bottleneck',
    termBn: 'বটলনেক',
    termEn: 'Bottleneck',
    definitionBn:
        'বটলনেক হলো লাইনের সবচেয়ে ধীর কাজ, যেখানে পোশাক জমে যায়; বটলনেক দূর করলে লাইনের উৎপাদন বাড়ে।',
    definitionEn:
        'A bottleneck is the slowest job on a line, where garments pile up; removing it raises line output.',
    category: 'ie',
    relatedCalcId: 'ie-line-balance',
  ),
  KbTerm(
    id: 'takt-time',
    termBn: 'ট্যাক্ট টাইম',
    termEn: 'Takt Time',
    definitionBn:
        'ট্যাক্ট টাইম হলো বায়ারের চাহিদা মেটাতে প্রতি পিস তৈরিতে সর্বোচ্চ যত সময় পাওয়া যায়।',
    definitionEn:
        'Takt time is the most time allowed per piece to meet the buyer demand.',
    category: 'ie',
    relatedCalcId: 'ie-line-balance',
  ),
  KbTerm(
    id: 'oee',
    termBn: 'ওইই',
    termEn: 'OEE',
    definitionBn:
        'ওইই (Overall Equipment Effectiveness) হলো মেশিনের প্রাপ্যতা, গতি ও মানের গুণফল; মেশিন কতটা কার্যকরভাবে চলছে, তা বোঝায়।',
    definitionEn:
        'OEE (Overall Equipment Effectiveness) is availability times speed times quality; it shows how effectively a machine runs.',
    category: 'ie',
    relatedCalcId: 'ie-oee',
  ),
  KbTerm(
    id: 'productivity',
    termBn: 'প্রোডাক্টিভিটি',
    termEn: 'Productivity',
    definitionBn:
        'প্রোডাক্টিভিটি হলো একই জনবল ও সময়ে কত বেশি উৎপাদন হলো; আউটপুট ÷ ইনপুট দিয়ে মাপা হয়।',
    definitionEn:
        'Productivity is how much output comes from the same labour and time, measured as output divided by input.',
    category: 'ie',
    relatedCalcId: 'gm-efficiency',
  ),
  KbTerm(
    id: 'efficiency',
    termBn: 'এফিশিয়েন্সি',
    termEn: 'Efficiency',
    definitionBn:
        'এফিশিয়েন্সি হলো লক্ষ্য বা ক্ষমতার তুলনায় আসল উৎপাদনের শতাংশ; অপারেটর ও লাইন দুই ক্ষেত্রেই ব্যবহার করা হয়।',
    definitionEn:
        'Efficiency is actual output as a percentage of target or capacity; it is used for operators and lines alike.',
    category: 'ie',
    relatedCalcId: 'gm-efficiency',
  ),
  KbTerm(
    id: 'fuel-consumption',
    termBn: 'ফুয়েল কনসাম্পশন',
    termEn: 'Fuel Consumption',
    definitionBn:
        'ফুয়েল কনসাম্পশন হলো বয়লার বা জেনারেটরে যত জ্বালানি পোড়ে; প্রতি কেজি ফ্যাব্রিকে খরচ হিসাব করা যায়।',
    definitionEn:
        'Fuel consumption is how much fuel a boiler or generator burns; it can be worked out per kg of fabric.',
    category: 'ie',
    relatedCalcId: 'ie-fuel',
  ),
  KbTerm(
    id: 'carbon-emission',
    termBn: 'কার্বন এমিশন',
    termEn: 'Carbon Emission',
    definitionBn:
        'কার্বন এমিশন হলো জ্বালানি পোড়ালে বাতাসে যত কার্বন ডাই-অক্সাইড ছাড়ে; বায়াররা এখন এই হিসাব চায়।',
    definitionEn:
        'Carbon emission is the carbon dioxide released when fuel is burned; buyers now ask for this figure.',
    category: 'ie',
    relatedCalcId: 'ie-fuel',
  ),
  KbTerm(
    id: 'capacity',
    termBn: 'ক্যাপাসিটি',
    termEn: 'Capacity',
    definitionBn:
        'ক্যাপাসিটি হলো কারখানা বা লাইনের সর্বোচ্চ উৎপাদন ক্ষমতা, নির্দিষ্ট সময়ে যত পিস তৈরি করা যায়।',
    definitionEn:
        'Capacity is the most a factory or line can produce in a set time, in pieces.',
    category: 'ie',
    relatedCalcId: 'ie-manpower',
  ),
  KbTerm(
    id: 'lead-time',
    termBn: 'লিড টাইম',
    termEn: 'Lead Time',
    definitionBn:
        'লিড টাইম হলো অর্ডার পাওয়া থেকে পণ্য পাঠানো পর্যন্ত মোট সময়; কাঁচামাল, উৎপাদন ও শিপমেন্ট সব ধরা হয়।',
    definitionEn:
        'Lead time is the total time from receiving an order to shipping it, covering materials, production and shipment.',
    category: 'ie',
  ),
  KbTerm(
    id: 'work-study',
    termBn: 'ওয়ার্ক স্টাডি',
    termEn: 'Work Study',
    definitionBn:
        'ওয়ার্ক স্টাডি হলো কাজের পদ্ধতি ও সময় মেপে উৎপাদন বাড়ানোর বিজ্ঞান; মেথড স্টাডি ও টাইম স্টাডি এর দুটি অংশ।',
    definitionEn:
        'Work study is the science of improving production by measuring work methods and times; it has method study and time study.',
    category: 'ie',
  ),
  KbTerm(
    id: 'method-study',
    termBn: 'মেথড স্টাডি',
    termEn: 'Method Study',
    definitionBn:
        'মেথড স্টাডিতে কাজের পদ্ধতি বিশ্লেষণ করে অপ্রয়োজনীয় ধাপ বাদ দিয়ে কাজ সহজ করা হয়।',
    definitionEn:
        'Method study analyses how a job is done and removes needless steps to make it simpler.',
    category: 'ie',
  ),
  KbTerm(
    id: 'time-study',
    termBn: 'টাইম স্টাডি',
    termEn: 'Time Study',
    definitionBn:
        'টাইম স্টাডিতে স্টপওয়াচ দিয়ে প্রতিটি কাজের সময় মেপে এসএমভি ঠিক করা হয়।',
    definitionEn:
        'Time study measures each job with a stopwatch to set the SMV.',
    category: 'ie',
  ),
  // ── Fibres & Yarns ───────────────────────────────────────────────────
  KbTerm(
    id: 'cotton',
    termBn: 'তুলা',
    termEn: 'Cotton',
    definitionBn:
        'তুলা হলো প্রাকৃতিক সেলুলোজ ফাইবার; নরম, শোষণক্ষম ও আরামদায়ক বলে সবচেয়ে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'Cotton is a natural cellulose fibre; soft, absorbent and comfortable, it is the most used fibre.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'polyester',
    termBn: 'পলিয়েস্টার',
    termEn: 'Polyester',
    definitionBn:
        'পলিয়েস্টার হলো সিনথেটিক ফাইবার; শক্ত, কুঁচকে যায় না ও দ্রুত শুকায়, তবে গরমে অস্বস্তি হয়।',
    definitionEn:
        'Polyester is a synthetic fibre; strong, crease-resistant and quick-drying, though less comfortable in heat.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'viscose',
    termBn: 'ভিসকস',
    termEn: 'Viscose',
    definitionBn:
        'ভিসকস হলো কাঠের সেলুলোজ থেকে তৈরি কৃত্রিম ফাইবার; নরম ও চকচকে, তবে ভিজলে দুর্বল হয়।',
    definitionEn:
        'Viscose is a man-made fibre from wood cellulose; soft and shiny, but weaker when wet.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'nylon',
    termBn: 'নাইলন',
    termEn: 'Nylon',
    definitionBn:
        'নাইলন হলো খুব শক্ত সিনথেটিক ফাইবার; মোজা, দড়ি ও সাঁতারের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Nylon is a very strong synthetic fibre; it is used for socks, ropes and swimwear.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'acrylic',
    termBn: 'অ্যাক্রিলিক',
    termEn: 'Acrylic',
    definitionBn:
        'অ্যাক্রিলিক হলো উলের মতো দেখতে সিনথেটিক ফাইবার; হালকা ও গরম, সোয়েটারে ব্যবহার করা হয়।',
    definitionEn:
        'Acrylic is a synthetic fibre that looks like wool; light and warm, it is used in sweaters.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'wool',
    termBn: 'উল',
    termEn: 'Wool',
    definitionBn:
        'উল হলো ভেড়ার লোম থেকে পাওয়া প্রাকৃতিক ফাইবার; গরম ও প্রসারণক্ষম।',
    definitionEn: 'Wool is a natural fibre from sheep; warm and springy.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'silk',
    termBn: 'সিল্ক',
    termEn: 'Silk',
    definitionBn:
        'সিল্ক হলো রেশম পোকার গুটি থেকে পাওয়া প্রাকৃতিক ফাইবার; মসৃণ, চকচকে ও দামি।',
    definitionEn:
        'Silk is a natural fibre from silkworm cocoons; smooth, shiny and costly.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'linen',
    termBn: 'লিনেন',
    termEn: 'Linen',
    definitionBn:
        'লিনেন হলো ফ্ল্যাক্স গাছ থেকে পাওয়া প্রাকৃতিক ফাইবার; ঠান্ডা ও শক্ত, গ্রীষ্মের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Linen is a natural fibre from the flax plant; cool and strong, it is used for summer clothing.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'jute',
    termBn: 'পাট',
    termEn: 'Jute',
    definitionBn:
        'পাট হলো বাংলাদেশের সোনালি আঁশ; বস্তা, দড়ি ও কার্পেটের ব্যাকিংয়ে ব্যবহার করা হয়।',
    definitionEn:
        'Jute is the golden fibre of Bangladesh; it is used for sacks, ropes and carpet backing.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'spandex',
    termBn: 'স্প্যানডেক্স',
    termEn: 'Spandex',
    definitionBn:
        'স্প্যানডেক্স হলো ইলাস্টিক ফাইবার, যা নিজের দৈর্ঘ্যের কয়েক গুণ প্রসারিত হয়ে আবার ফিরে আসে; খেলার পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Spandex is an elastic fibre that stretches several times its length and springs back; it is used in sportswear.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'fibre',
    termBn: 'ফাইবার',
    termEn: 'Fibre',
    definitionBn:
        'ফাইবার হলো সুতার সবচেয়ে ছোট একক; প্রাকৃতিক বা কৃত্রিম হতে পারে।',
    definitionEn:
        'A fibre is the smallest unit of a yarn; it may be natural or man-made.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'filament',
    termBn: 'ফিলামেন্ট',
    termEn: 'Filament',
    definitionBn:
        'ফিলামেন্ট হলো লম্বা একটানা ফাইবার; সিল্ক প্রাকৃতিক ফিলামেন্ট, আর পলিয়েস্টার কৃত্রিম ফিলামেন্ট।',
    definitionEn:
        'A filament is a long continuous fibre; silk is a natural filament and polyester is a man-made one.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'staple-fibre',
    termBn: 'স্ট্যাপল ফাইবার',
    termEn: 'Staple Fibre',
    definitionBn:
        'স্ট্যাপল ফাইবার হলো ছোট ছোট ফাইবার, যেমন তুলা ও উল; এগুলোকে পাক দিয়ে সুতা বানানো হয়।',
    definitionEn:
        'Staple fibres are short fibres, like cotton and wool; they are spun into yarn.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'yarn',
    termBn: 'সুতা',
    termEn: 'Yarn',
    definitionBn:
        'সুতা হলো ফাইবারগুলোকে পাক দিয়ে তৈরি লম্বা সুতো, যা দিয়ে ফ্যাব্রিক বোনা বা নিট করা হয়।',
    definitionEn:
        'Yarn is a long strand made by twisting fibres together; fabric is woven or knitted from it.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'single-yarn',
    termBn: 'সিঙ্গেল সুতা',
    termEn: 'Single Yarn',
    definitionBn:
        'সিঙ্গেল সুতা হলো একটি মাত্র সুতার পাক; ডাবলিং ছাড়াই সরাসরি ব্যবহার করা হয়।',
    definitionEn:
        'A single yarn is one twisted strand, used directly without doubling.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'plied-yarn',
    termBn: 'প্লাইড সুতা',
    termEn: 'Plied Yarn',
    definitionBn:
        'প্লাইড সুতা হলো দুই বা ততোধিক সিঙ্গেল সুতাকে একসাথে পাক দিয়ে তৈরি সুতা; শক্ত ও সমান হয়।',
    definitionEn:
        'A plied yarn is made by twisting two or more single yarns together; it is stronger and more even.',
    category: 'fibres',
    relatedCalcId: 'sp-doubling',
  ),
  KbTerm(
    id: 'slub-yarn',
    termBn: 'স্লাব সুতা',
    termEn: 'Slub Yarn',
    definitionBn:
        'স্লাব সুতায় ইচ্ছাকৃতভাবে মোটা-পাতলা অংশ রাখা হয়; ডেনিম ও ফ্যাশন ফ্যাব্রিকে নকশার জন্য ব্যবহার করা হয়।',
    definitionEn:
        'Slub yarn is made with deliberate thick and thin sections; it is used for texture in denim and fashion fabrics.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'core-spun-yarn',
    termBn: 'কোর স্পান সুতা',
    termEn: 'Core-Spun Yarn',
    definitionBn:
        'কোর স্পান সুতায় মাঝখানে ইলাস্টিক ফিলামেন্ট থাকে, বাইরে তুলা; প্রসারণক্ষম ডেনিমে ব্যবহার করা হয়।',
    definitionEn:
        'In core-spun yarn an elastic filament sits in the middle with cotton outside; it is used for stretch denim.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'compact-yarn',
    termBn: 'কমপ্যাক্ট সুতা',
    termEn: 'Compact Yarn',
    definitionBn:
        'কমপ্যাক্ট সুতায় হেয়ারিনেস কম থাকে, কারণ স্পিনিংয়ে ফাইবারগুলোকে চেপে ধরা হয়; সুতা মসৃণ ও শক্ত হয়।',
    definitionEn:
        'Compact yarn has low hairiness because fibres are held tightly in spinning; the yarn is smooth and strong.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'open-end-yarn',
    termBn: 'ওপেন এন্ড সুতা',
    termEn: 'Open-End Yarn',
    definitionBn:
        'ওপেন এন্ড সুতা রোটর স্পিনিংয়ে তৈরি হয়; রিং সুতার চেয়ে সস্তা, তবে কম শক্ত।',
    definitionEn:
        'Open-end yarn is made by rotor spinning; it is cheaper than ring yarn but less strong.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'ring-spun-yarn',
    termBn: 'রিং স্পান সুতা',
    termEn: 'Ring-Spun Yarn',
    definitionBn:
        'রিং স্পান সুতা রিং ফ্রেমে তৈরি হয়; মসৃণ, শক্ত ও ভালো মানের সুতা।',
    definitionEn:
        'Ring-spun yarn is made on a ring frame; it is smooth, strong and high quality.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'moisture-regain',
    termBn: 'ময়েশ্চার রিগেইন',
    termEn: 'Moisture Regain',
    definitionBn:
        'ময়েশ্চার রিগেইন হলো ফাইবার শুকনো ওজনের তুলনায় বাতাস থেকে কত শতাংশ পানি শোষণ করে। তুলার রিগেইন প্রায় ৮.৫%।',
    definitionEn:
        'Moisture regain is the percentage of water a fibre absorbs from the air, relative to its dry weight. Cotton regains about 8.5%.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'micronaire',
    termBn: 'মাইক্রোনেয়ার',
    termEn: 'Micronaire',
    definitionBn:
        'মাইক্রোনেয়ার হলো তুলার ফাইবারের সূক্ষ্মতা ও পরিপক্বতার মাপ; ভালো তুলার মান সাধারণত ৩.৫–৪.৯ থাকে।',
    definitionEn:
        'Micronaire measures the fineness and maturity of cotton fibre; good cotton usually reads 3.5-4.9.',
    category: 'fibres',
  ),
  KbTerm(
    id: 'staple-length',
    termBn: 'স্ট্যাপল লেংথ',
    termEn: 'Staple Length',
    definitionBn:
        'স্ট্যাপল লেংথ হলো তুলা বা উলের ফাইবারের গড় দৈর্ঘ্য; লম্বা ফাইবারে সূক্ষ্ম ও শক্ত সুতা হয়।',
    definitionEn:
        'Staple length is the average length of cotton or wool fibres; longer fibres make finer, stronger yarn.',
    category: 'fibres',
  ),
  // ── Fabric Types ─────────────────────────────────────────────────────
  KbTerm(
    id: 'poplin',
    termBn: 'পপলিন',
    termEn: 'Poplin',
    definitionBn:
        'পপলিন হলো মসৃণ প্লেইন উইভ ফ্যাব্রিক; শার্টে বেশি ব্যবহার করা হয়।',
    definitionEn:
        'Poplin is a smooth plain-weave fabric; it is mostly used for shirts.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'denim',
    termBn: 'ডেনিম',
    termEn: 'Denim',
    definitionBn:
        'ডেনিম হলো টুইল উইভের মোটা তুলা ফ্যাব্রিক; জিন্স তৈরিতে ব্যবহার করা হয়।',
    definitionEn:
        'Denim is a thick twill-weave cotton fabric; it is used for jeans.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'twill-fabric',
    termBn: 'টুইল ফ্যাব্রিক',
    termEn: 'Twill Fabric',
    definitionBn:
        'টুইল ফ্যাব্রিকের উপরিভাগে তির্যক রেখা দেখা যায়; ডেনিম ও গ্যাবার্ডিন এর উদাহরণ।',
    definitionEn:
        'Twill fabric shows a diagonal line on its surface; denim and gabardine are examples.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'canvas',
    termBn: 'ক্যানভাস',
    termEn: 'Canvas',
    definitionBn:
        'ক্যানভাস হলো ভারী প্লেইন উইভ ফ্যাব্রিক; ব্যাগ, তাঁবু ও জুতায় ব্যবহার করা হয়।',
    definitionEn:
        'Canvas is a heavy plain-weave fabric; it is used for bags, tents and shoes.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'lawn',
    termBn: 'লন',
    termEn: 'Lawn',
    definitionBn:
        'লন হলো হালকা, মসৃণ তুলা ফ্যাব্রিক; গ্রীষ্মের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Lawn is a light, smooth cotton fabric; it is used for summer clothing.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'voile',
    termBn: 'ভয়েল',
    termEn: 'Voile',
    definitionBn:
        'ভয়েল হলো খুব হালকা ও স্বচ্ছ ফ্যাব্রিক; ওড়না ও পর্দায় ব্যবহার করা হয়।',
    definitionEn:
        'Voile is a very light, sheer fabric; it is used for scarves and curtains.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'cambric',
    termBn: 'ক্যামব্রিক',
    termEn: 'Cambric',
    definitionBn:
        'ক্যামব্রিক হলো মসৃণ ও হালকা তুলা ফ্যাব্রিক; শার্ট ও রুমালের কাজে ব্যবহার করা হয়।',
    definitionEn:
        'Cambric is a smooth, light cotton fabric; it is used for shirts and handkerchiefs.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'flannel',
    termBn: 'ফ্ল্যানেল',
    termEn: 'Flannel',
    definitionBn:
        'ফ্ল্যানেল হলো এক বা দুই পাশে নরম লোমযুক্ত ফ্যাব্রিক; শীতের শার্টে ব্যবহার করা হয়।',
    definitionEn:
        'Flannel is a fabric with a soft nap on one or both sides; it is used for winter shirts.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'corduroy',
    termBn: 'কর্ডুরয়',
    termEn: 'Corduroy',
    definitionBn:
        'কর্ডুরয় হলো লম্বা উঁচু দাগযুক্ত ফ্যাব্রিক; প্যান্ট ও জ্যাকেটে ব্যবহার করা হয়।',
    definitionEn:
        'Corduroy is a fabric with lengthwise ridges; it is used for trousers and jackets.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'velvet',
    termBn: 'ভেলভেট',
    termEn: 'Velvet',
    definitionBn:
        'ভেলভেট হলো ঘন ছোট লোমযুক্ত মসৃণ ফ্যাব্রিক; উৎসবের পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Velvet is a smooth fabric with a dense short pile; it is used for festive clothing.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'satin-fabric',
    termBn: 'সাটিন ফ্যাব্রিক',
    termEn: 'Satin Fabric',
    definitionBn:
        'সাটিন ফ্যাব্রিকের উপরিভাগ চকচকে ও মসৃণ; শাড়ি ও গাউনে ব্যবহার করা হয়।',
    definitionEn:
        'Satin fabric has a glossy, smooth surface; it is used for sarees and gowns.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'georgette',
    termBn: 'জর্জেট',
    termEn: 'Georgette',
    definitionBn:
        'জর্জেট হলো হালকা, সামান্য খসখসে ফ্যাব্রিক; সালোয়ার-কামিজ ও শাড়িতে ব্যবহার করা হয়।',
    definitionEn:
        'Georgette is a light, slightly crinkled fabric; it is used for salwar-kameez and sarees.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'chiffon',
    termBn: 'শিফন',
    termEn: 'Chiffon',
    definitionBn:
        'শিফন হলো খুব হালকা ও স্বচ্ছ ফ্যাব্রিক; ওড়না ও পার্টি পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Chiffon is a very light, sheer fabric; it is used for scarves and party wear.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'muslin',
    termBn: 'মসলিন',
    termEn: 'Muslin',
    definitionBn:
        'মসলিন হলো ঢাকার বিখ্যাত সূক্ষ্ম তুলা ফ্যাব্রিক; হালকা ও স্বচ্ছ।',
    definitionEn:
        'Muslin is the famous fine cotton fabric of Dhaka; light and sheer.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'jersey-fabric',
    termBn: 'জার্সি ফ্যাব্রিক',
    termEn: 'Jersey Fabric',
    definitionBn:
        'জার্সি ফ্যাব্রিক হলো নিট করা কাপড়; প্রসারিত হয় বলে টি-শার্ট ও খেলার পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Jersey fabric is knitted cloth; it stretches, so it is used for T-shirts and sportswear.',
    category: 'fabric',
    relatedCalcId: 'kn-single-jersey',
  ),
  KbTerm(
    id: 'fleece-fabric',
    termBn: 'ফ্লিস ফ্যাব্রিক',
    termEn: 'Fleece Fabric',
    definitionBn:
        'ফ্লিস ফ্যাব্রিকের এক পাশে নরম লোম থাকে; শীতের সোয়েটশার্টে ব্যবহার করা হয়।',
    definitionEn:
        'Fleece fabric has a soft pile on one side; it is used for winter sweatshirts.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'terry-fabric',
    termBn: 'টেরি ফ্যাব্রিক',
    termEn: 'Terry Fabric',
    definitionBn:
        'টেরি ফ্যাব্রিকের গায়ে লুপ থাকে, যা পানি শোষণ করে; তোয়ালেতে ব্যবহার করা হয়।',
    definitionEn:
        'Terry fabric has loops that absorb water; it is used for towels.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'interlock-fabric',
    termBn: 'ইন্টারলক ফ্যাব্রিক',
    termEn: 'Interlock Fabric',
    definitionBn:
        'ইন্টারলক ফ্যাব্রিক মসৃণ, মোটা ও দুই পাশেই এক রকম দেখায়; পোলো শার্টে ব্যবহার করা হয়।',
    definitionEn:
        'Interlock fabric is smooth, thick and looks the same on both sides; it is used for polo shirts.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'rib-fabric',
    termBn: 'রিব ফ্যাব্রিক',
    termEn: 'Rib Fabric',
    definitionBn:
        'রিব ফ্যাব্রিকের গায়ে লম্বা দাগ থাকে ও প্রসারিত হয়; কলার ও কাফে ব্যবহার করা হয়।',
    definitionEn:
        'Rib fabric has lengthwise ridges and stretches; it is used for collars and cuffs.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'mesh',
    termBn: 'মেশ',
    termEn: 'Mesh',
    definitionBn:
        'মেশ হলো জালের মতো ছিদ্রযুক্ত ফ্যাব্রিক; বাতাস চলাচল করে বলে খেলার পোশাকে ব্যবহার করা হয়।',
    definitionEn:
        'Mesh is a net-like fabric with holes; air passes through it, so it is used in sportswear.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'organza',
    termBn: 'অরগানজা',
    termEn: 'Organza',
    definitionBn:
        'অরগানজা হলো শক্ত, স্বচ্ছ ও চকচকে ফ্যাব্রিক; শাড়ি ও গাউনের ওড়নায় ব্যবহার করা হয়।',
    definitionEn:
        'Organza is a stiff, sheer and shiny fabric; it is used for saree and gown overlays.',
    category: 'fabric',
  ),
  KbTerm(
    id: 'crepe',
    termBn: 'ক্রেপ',
    termEn: 'Crepe',
    definitionBn:
        'ক্রেপ হলো সামান্য কুঁচকানো উপরিভাগের ফ্যাব্রিক; সালোয়ার-কামিজে ব্যবহার করা হয়।',
    definitionEn:
        'Crepe is a fabric with a slightly crinkled surface; it is used for salwar-kameez.',
    category: 'fabric',
  ),
  // ── General ──────────────────────────────────────────────────────────
  KbTerm(
    id: 'textile',
    termBn: 'টেক্সটাইল',
    termEn: 'Textile',
    definitionBn:
        'টেক্সটাইল বলতে ফাইবার, সুতা, ফ্যাব্রিক ও পোশাক তৈরির পুরো শিল্পকে বোঝায়।',
    definitionEn:
        'Textile covers the whole industry of making fibres, yarns, fabrics and garments.',
    category: 'general',
  ),
  KbTerm(
    id: 'apparel',
    termBn: 'অ্যাপারেল',
    termEn: 'Apparel',
    definitionBn:
        'অ্যাপারেল হলো তৈরি পোশাকের সাধারণ নাম; শার্ট, প্যান্ট ও জ্যাকেট সবই অ্যাপারেল।',
    definitionEn:
        'Apparel is the general name for ready-made clothing; shirts, trousers and jackets are all apparel.',
    category: 'general',
  ),
  KbTerm(
    id: 'batch',
    termBn: 'ব্যাচ',
    termEn: 'Batch',
    definitionBn:
        'ব্যাচ হলো একসাথে প্রক্রিয়াকরণ করা ফ্যাব্রিকের পরিমাণ; ডাইংয়ে এক ব্যাচের রং এক রকম হয়।',
    definitionEn:
        'A batch is the amount of fabric processed together; in dyeing one batch has one shade.',
    category: 'general',
    relatedCalcId: 'dy-recipe',
  ),
  KbTerm(
    id: 'grey-fabric',
    termBn: 'গ্রে ফ্যাব্রিক',
    termEn: 'Grey Fabric',
    definitionBn:
        'গ্রে ফ্যাব্রিক হলো বোনা বা নিট করার পর, কিন্তু ডাইং ও ফিনিশিংয়ের আগের কাঁচা ফ্যাব্রিক।',
    definitionEn:
        'Grey fabric is cloth straight off the loom or knitting machine, before dyeing and finishing.',
    category: 'general',
  ),
  KbTerm(
    id: 'finished-fabric',
    termBn: 'ফিনিশড ফ্যাব্রিক',
    termEn: 'Finished Fabric',
    definitionBn:
        'ফিনিশড ফ্যাব্রিক হলো ডাইং ও ফিনিশিং শেষে পোশাক তৈরির জন্য প্রস্তুত ফ্যাব্রিক।',
    definitionEn:
        'Finished fabric is cloth after dyeing and finishing, ready for garment making.',
    category: 'general',
  ),
  KbTerm(
    id: 'dyehouse',
    termBn: 'ডাইহাউস',
    termEn: 'Dyehouse',
    definitionBn:
        'ডাইহাউস হলো কারখানার সেই অংশ, যেখানে ফ্যাব্রিক ডাইং ও ফিনিশিং করা হয়।',
    definitionEn:
        'A dyehouse is the part of a factory where fabric is dyed and finished.',
    category: 'general',
  ),
  KbTerm(
    id: 'shade-lot',
    termBn: 'শেড লট',
    termEn: 'Shade Lot',
    definitionBn:
        'শেড লট হলো একই রংয়ের ফ্যাব্রিকের একটি ব্যাচ; এক পোশাকে একই শেড লটের ফ্যাব্রিক ব্যবহার করা উচিত।',
    definitionEn:
        'A shade lot is a batch of fabric of one shade; one garment should use a single shade lot.',
    category: 'general',
  ),
  KbTerm(
    id: 'count-system',
    termBn: 'কাউন্ট সিস্টেম',
    termEn: 'Count System',
    definitionBn:
        'কাউন্ট সিস্টেম হলো সুতার সূক্ষ্মতা মাপার পদ্ধতি; সরাসরি (টেক্স, ডেনিয়ার) ও পরোক্ষ (Ne, Nm) — দুই ধরনের।',
    definitionEn:
        'A count system measures yarn fineness; there are direct systems (tex, denier) and indirect systems (Ne, Nm).',
    category: 'general',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'metric-count',
    termBn: 'মেট্রিক কাউন্ট',
    termEn: 'Metric Count (Nm)',
    definitionBn:
        'মেট্রিক কাউন্টে এক গ্রাম সুতায় যত মিটার থাকে, সেটাই Nm। Nm বেশি হলে সুতা তত সূক্ষ্ম।',
    definitionEn:
        'In metric count, Nm is the metres of yarn in one gram. Higher Nm means finer yarn.',
    category: 'general',
    relatedCalcId: 'sp-count',
  ),
  KbTerm(
    id: 'trims',
    termBn: 'ট্রিমস',
    termEn: 'Trims',
    definitionBn:
        'ট্রিমস হলো পোশাকে ফ্যাব্রিক ছাড়া বাকি সব উপকরণ, যেমন বোতাম, জিপার, লেবেল ও সুতা।',
    definitionEn:
        'Trims are all garment materials except fabric, such as buttons, zippers, labels and thread.',
    category: 'general',
  ),];
