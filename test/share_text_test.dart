import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/share_text.dart';

void main() {
  group('buildShareText', () {
    test('formats a calculation in English', () {
      final text = buildShareText(
        title: 'Twist (TPI & TF)',
        inputs: const [
          ('Twist Factor', '4.5'),
          ('Count (Ne)', '30'),
        ],
        results: const [
          ('TPI', '24.65'),
          ('Twist Multiplier', '4.5'),
        ],
        formula: 'TPI = TF × √Ne',
        isBn: false,
      );
      expect(
        text,
        'Twist (TPI & TF)\n'
        '\n'
        'Inputs:\n'
        '• Twist Factor: 4.5\n'
        '• Count (Ne): 30\n'
        '\n'
        'Results:\n'
        '• TPI: 24.65\n'
        '• Twist Multiplier: 4.5\n'
        '\n'
        'Formula: TPI = TF × √Ne\n'
        '\n'
        '— TexCalc',
      );
    });

    test('formats a calculation in Bangla', () {
      final text = buildShareText(
        title: 'টুইস্ট (TPI ও TF)',
        inputs: const [
          ('টুইস্ট ফ্যাক্টর', '4.5'),
        ],
        results: const [
          ('TPI', '24.65'),
        ],
        formula: 'TPI = TF × √Ne',
        isBn: true,
      );
      expect(text, contains('ইনপুট:'));
      expect(text, contains('ফলাফল:'));
      expect(text, contains('সূত্র: TPI = TF × √Ne'));
      expect(text, endsWith('— TexCalc'));
    });
  });
}
