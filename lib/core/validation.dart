// Shared numeric input validation (step 3 of the bug-hunt fixes).
//
// One pure helper for the range checks every calculator page needs, so
// the generic page, the unit converter, the AQL page and the count
// converter all judge "is this number allowed here" the same way
// instead of each inlining its own tryParse.
//
// Empty text is NOT an error here: the pages treat a missing value as
// "still typing" and show the hint, not an error message.

import 'localization.dart';

/// Why a numeric input is invalid, or null when the value is fine.
enum InvalidReason {
  /// The text is not a number at all ('abc', '1.2.3').
  notANumber,

  /// The number is negative ('-5').
  negative,

  /// The number is zero where zero makes no sense.
  zero,

  /// The number is not a whole number ('1.5' where an integer is needed).
  notAnInteger,

  /// The number is above the allowed maximum (a percentage over 100).
  aboveMax,
}

/// What kind of number an input field accepts (UX Phase 1, item 2).
/// The generic page classifies each [CalcInput] with [fieldKindFor] so
/// every field gets a SPECIFIC inline error instead of the generic
/// "সঠিক সংখ্যা লিখুন".
enum FieldKind {
  /// Any positive number, decimals allowed (GSM, weight, length, ...).
  /// Zero and negatives are errors.
  positiveNumber,

  /// A positive whole number (count, lot size, ends, feeders, ...).
  positiveInteger,

  /// A whole number, 0 or more (defects found, defective pieces, ...).
  nonNegativeInteger,

  /// A number, 0 or more, decimals allowed (downtime: 0 means no stop).
  nonNegativeNumber,

  /// A percentage: 0–100 inclusive.
  percentage,
}

/// Input keys that count whole things — yarn counts, ends, feeders,
/// hooks, EPI/PPI/WPI/CPI, operators, drums and the like. A fractional
/// value here is a typo, not a measurement.
const Set<String> _integerKeys = {
  'lot', 'count', 'ne', 'ne1', 'ne2', 'warpNe', 'weftNe', 'feed', 'delivery',
  'ends', 'feeders', 'hooks', 'repeats', 'epi', 'epiA', 'epiB', 'ppi',
  'ppiA', 'ppiB', 'wpi', 'cpi', 'epd', 'ppc', 'gauge', 'hank', 'memory',
  'needles', 'workers', 'drums', 'feedSlivers', 'availOps', 'actualOps',
  'qty', 'pieces',
};

/// Input keys that count defects / pieces and may legitimately be zero.
const Set<String> _nonNegativeIntegerKeys = {
  'defects', 'found', 'defective', 'good', 'minor', 'major', 'critical',
};

/// Input keys where zero is a legitimate value (downtime: no stoppage).
const Set<String> _nonNegativeNumberKeys = {'downtime'};

/// Input keys that are percentages in form but NOT capped at 100:
/// a performance rating above 100 is normal (the SMV calculator
/// ships with a 110 default), so it is a plain positive number.
const Set<String> _uncappedPercentKeys = {'rating'};

/// Classifies an input field from its registry data ([CalcInput.key],
/// [CalcInput.unit] and its English label), so the pages never hardcode
/// a rule per calculator:
///
/// - unit '%' (or an Efficiency label) → [FieldKind.percentage] (0–100);
/// - a defect/piece-count key → [FieldKind.nonNegativeInteger] (0 ok);
/// - a whole-thing key → [FieldKind.positiveInteger];
/// - everything else → [FieldKind.positiveNumber] (decimals ok, > 0).
FieldKind fieldKindFor({
  required String key,
  required String unit,
  required String labelEn,
}) {
  if ((unit == '%' || labelEn.contains('Efficiency')) &&
      !_uncappedPercentKeys.contains(key)) {
    return FieldKind.percentage;
  }
  if (_nonNegativeIntegerKeys.contains(key)) {
    return FieldKind.nonNegativeInteger;
  }
  if (_nonNegativeNumberKeys.contains(key)) {
    return FieldKind.nonNegativeNumber;
  }
  if (_integerKeys.contains(key)) return FieldKind.positiveInteger;
  return FieldKind.positiveNumber;
}

/// Validates [text] against [kind]. Returns null when the value is
/// valid (or the field is empty — the caller decides what an empty
/// field means).
InvalidReason? validateField(String text, FieldKind kind) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null) return InvalidReason.notANumber;
  if (v < 0) return InvalidReason.negative;
  switch (kind) {
    case FieldKind.percentage:
      if (v > 100) return InvalidReason.aboveMax;
      return null;
    case FieldKind.positiveNumber:
      if (v == 0) return InvalidReason.zero;
      return null;
    case FieldKind.positiveInteger:
      if (v == 0) return InvalidReason.zero;
      if (v != v.truncateToDouble()) return InvalidReason.notAnInteger;
      return null;
    case FieldKind.nonNegativeInteger:
      if (v != v.truncateToDouble()) return InvalidReason.notAnInteger;
      return null;
    case FieldKind.nonNegativeNumber:
      return null;
  }
}

/// The SPECIFIC inline error for [reason] on a field of [kind],
/// localised. A percentage out of range always reads as the 0–100
/// rule ("Efficiency must be between 0 and 100%" in the review's
/// words) instead of a bare "negative"/"too big".
String fieldErrorMessage(InvalidReason reason, FieldKind kind, bool isBn) {
  if (kind == FieldKind.percentage &&
      (reason == InvalidReason.negative ||
          reason == InvalidReason.aboveMax)) {
    return tr('errPercentRange', isBn);
  }
  return switch (reason) {
    InvalidReason.notANumber => tr('errNotANumber', isBn),
    InvalidReason.negative => tr('errNegative', isBn),
    InvalidReason.zero => tr('errZero', isBn),
    InvalidReason.notAnInteger => tr('errNotInteger', isBn),
    InvalidReason.aboveMax => tr('errPercentRange', isBn),
  };
}

/// Parses [text] and checks it against the range rules.
///
/// - [allowZero]: false rejects 0 (quantities that cannot be zero).
/// - [integerOnly]: true rejects non-integers (e.g. AQL defects found).
///
/// Returns null when the value is valid (or the field is empty — the
/// caller decides what an empty field means).
InvalidReason? validateNumber(
  String text, {
  bool allowZero = true,
  bool integerOnly = false,
}) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null) return InvalidReason.notANumber;
  if (v < 0) return InvalidReason.negative;
  if (!allowZero && v == 0) return InvalidReason.zero;
  if (integerOnly && v != v.truncateToDouble()) {
    return InvalidReason.notAnInteger;
  }
  return null;
}

/// True when [text] parses to a number below zero.
bool isNegativeNumber(String text) {
  final v = double.tryParse(text.trim());
  return v != null && v < 0;
}

/// Parses a non-negative integer: the text must be a whole number
/// >= 0 ('0', '15'), otherwise null. Used for AQL "Defects Found"
/// (bug 1: the old `int.tryParse(...) ?? 0` turned garbage into 0
/// defects and showed a false Pass).
int? parseNonNegativeInt(String text) {
  final v = int.tryParse(text.trim());
  return (v != null && v >= 0) ? v : null;
}
