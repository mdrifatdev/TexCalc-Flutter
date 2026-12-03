/// Builds the plain-text body for sharing one calculation result
/// (system share sheet — WhatsApp, Messenger, SMS, email, ...).
/// Pure function (no Flutter dependency) so it is unit-testable.
///
/// Layout:
///   <Calculator name>
///
///   Inputs:
///   • <input label>: <value> <unit>
///   ...
///
///   Results:
///   • <result label>: <value> <unit>
///   ...
///
///   Formula: <formula>
///
///   — TexCalc
String buildShareText({
  required String title,
  required List<(String label, String value)> inputs,
  required List<(String label, String value)> results,
  required String formula,
  required bool isBn,
}) {
  final b = StringBuffer();
  b.writeln(title);
  b.writeln();
  b.writeln(isBn ? 'ইনপুট:' : 'Inputs:');
  for (final (label, value) in inputs) {
    b.writeln('• $label: $value');
  }
  b.writeln();
  b.writeln(isBn ? 'ফলাফল:' : 'Results:');
  for (final (label, value) in results) {
    b.writeln('• $label: $value');
  }
  b.writeln();
  b.writeln('${isBn ? 'সূত্র' : 'Formula'}: $formula');
  b.writeln();
  b.write('— TexCalc');
  return b.toString();
}
