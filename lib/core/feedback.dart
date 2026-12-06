// In-app feedback: opens the device mail app with a prefilled mail to
// the developer (mdrifatdevs@gmail.com). The per-calculator link prefills
// the calculator name (and its inputs) so a wrong formula can be reported
// in one tap. If no mail app can open it, a snackbar shows the address
// instead of failing silently.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'localization.dart';

const String texcalcFeedbackEmail = 'mdrifatdevs@gmail.com';

/// Pure, unit-testable: builds the mailto: link. The subject carries the
/// calculator name for error reports, or is a plain feedback subject.
/// Bug 16: the subject follows [isBn] — it used to be Bangla for every
/// user. Defaults to English (the probe and the generic-feedback test
/// call it without a language).
Uri feedbackUri({String? calculatorName, String? details, bool isBn = false}) {
  final subject = calculatorName == null
      ? tr('feedbackSubject', isBn)
      : tr('feedbackSubjectReport', isBn)
          .replaceAll('{name}', calculatorName);
  final body = [
    if (calculatorName != null) 'Calculator: $calculatorName',
    if (details != null && details.isNotEmpty) 'Inputs: $details',
    '',
    'আপনার মন্তব্য / Your feedback:',
    '',
  ].join('\n');
  return Uri(
    scheme: 'mailto',
    path: texcalcFeedbackEmail,
    queryParameters: {'subject': subject, 'body': body},
  );
}

/// Opens the mail app; on failure shows a snackbar with the address.
Future<void> openFeedback(
  BuildContext context, {
  required bool isBn,
  String? calculatorName,
  String? details,
}) async {
  final uri = feedbackUri(
      calculatorName: calculatorName, details: details, isBn: isBn);
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('feedbackNoMail', isBn))),
    );
  }
}

/// Small "ভুল রিপোর্ট করুন" link for the bottom of every calculator page:
/// at least 48px tall, opens the mail app with the calculator name
/// prefilled. [details] is the current input values (if any).
class ReportErrorButton extends StatelessWidget {
  const ReportErrorButton({
    super.key,
    required this.calculatorName,
    required this.isBn,
    this.details,
  });
  final String calculatorName;
  final bool isBn;
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
        onPressed: () => openFeedback(
          context,
          isBn: isBn,
          calculatorName: calculatorName,
          details: details,
        ),
        icon: const Icon(Icons.bug_report_outlined, size: 20),
        label: Text(tr('reportError', isBn)),
      ),
    );
  }
}
