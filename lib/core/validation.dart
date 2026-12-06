// Shared numeric input validation (step 3 of the bug-hunt fixes).
//
// One pure helper for the range checks every calculator page needs, so
// the generic page, the unit converter, the AQL page and the count
// converter all judge "is this number allowed here" the same way
// instead of each inlining its own tryParse.
//
// Empty text is NOT an error here: the pages treat a missing value as
// "still typing" and show the hint, not an error message.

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
