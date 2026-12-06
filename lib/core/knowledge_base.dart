// Offline textile glossary — Knowledge Base (v1.0.31).
//
// ~249 original concise definitions in Bangla and English, written for
// this app. Nothing here is copied from any other site: texcalc.com
// inspired only the idea of a glossary, not a single sentence.
// Definitions stay consistent with the app's own calculators (GSM,
// Ne count, twist factor, liquor ratio, AQL, DHU, SMV and friends);
// where a term matches an existing calculator, [KbTerm.relatedCalcId]
// links to it so the KB page can offer "Open calculator".
//
// The 249 terms live in three part files (kb_terms_a/b/c.dart) so no
// single file exceeds the ~128 KiB push limit.
part 'kb_terms_a.dart';
part 'kb_terms_b.dart';
part 'kb_terms_c.dart';

/// One glossary entry.
class KbTerm {
  const KbTerm({
    required this.id,
    required this.termBn,
    required this.termEn,
    required this.definitionBn,
    required this.definitionEn,
    required this.category,
    this.relatedCalcId = '',
  });

  /// Stable slug, e.g. 'gsm'.
  final String id;
  final String termBn;
  final String termEn;
  final String definitionBn;
  final String definitionEn;

  /// One of [kbCategories] ids.
  final String category;

  /// Id of an existing calculator in lib/core/calculators.dart, or ''
  /// when no calculator matches this term.
  final String relatedCalcId;

  String term(bool isBn) => isBn ? termBn : termEn;
  String definition(bool isBn) => isBn ? definitionBn : definitionEn;
}

/// One Knowledge Base category (a subset of the app's 12 calculator
/// categories, plus 'fibres', 'fabric' and 'general').
class KbCategory {
  const KbCategory({
    required this.id,
    required this.titleBn,
    required this.titleEn,
  });
  final String id;
  final String titleBn;
  final String titleEn;
  String title(bool isBn) => isBn ? titleBn : titleEn;
}

const List<KbCategory> kbCategories = [
  KbCategory(id: 'spinning', titleBn: 'স্পিনিং', titleEn: 'Spinning'),
  KbCategory(id: 'weaving', titleBn: 'উইভিং', titleEn: 'Weaving'),
  KbCategory(id: 'knitting', titleBn: 'নিটিং', titleEn: 'Knitting'),
  KbCategory(id: 'dyeing', titleBn: 'ডাইং', titleEn: 'Dyeing'),
  KbCategory(id: 'finishing', titleBn: 'ফিনিশিং', titleEn: 'Finishing'),
  KbCategory(id: 'printing', titleBn: 'প্রিন্টিং', titleEn: 'Printing'),
  KbCategory(id: 'garments', titleBn: 'গার্মেন্টস', titleEn: 'Garments'),
  KbCategory(id: 'ttqc', titleBn: 'কোয়ালিটি', titleEn: 'Quality (TTQC)'),
  KbCategory(id: 'ie', titleBn: 'আই.ই.', titleEn: 'IE'),
  KbCategory(id: 'fibres', titleBn: 'ফাইবার ও সুতা', titleEn: 'Fibres & Yarns'),
  KbCategory(id: 'fabric', titleBn: 'ফ্যাব্রিকের ধরন', titleEn: 'Fabric Types'),
  KbCategory(id: 'general', titleBn: 'সাধারণ', titleEn: 'General'),
];

/// The full glossary: the three part files above, in order (by
/// category, then roughly from basic to advanced inside each category).
const List<KbTerm> knowledgeBaseTerms = [
  ...kbTermsA,
  ...kbTermsB,
  ...kbTermsC,
];


/// Case-insensitive substring search over term + definition in BOTH
/// languages: a Bangla query finds Bangla terms, an English query
/// English ones, and a word inside a definition matches too.
/// [category] narrows to one [kbCategories] id; null means all.
List<KbTerm> searchKbTerms(String query, {String? category}) {
  final q = query.trim().toLowerCase();
  return knowledgeBaseTerms.where((t) {
    if (category != null && t.category != category) return false;
    if (q.isEmpty) return true;
    return t.termBn.toLowerCase().contains(q) ||
        t.termEn.toLowerCase().contains(q) ||
        t.definitionBn.toLowerCase().contains(q) ||
        t.definitionEn.toLowerCase().contains(q);
  }).toList();
}

/// Look up one term by its stable id; null when unknown.
KbTerm? kbTermById(String id) {
  for (final t in knowledgeBaseTerms) {
    if (t.id == id) return t;
  }
  return null;
}
