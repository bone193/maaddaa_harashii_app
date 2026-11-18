import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';

/// UI fail-closed guard for media readers.
///
/// Database authorization still happens before a reader is opened. This guard
/// prevents a direct navigation path or a stale local model from rendering a
/// protected reader without the server-authorized lesson payload.
class ProtectedContentGate extends StatelessWidget {
  final String lessonTitle;

  const ProtectedContentGate({
    super.key,
    required this.lessonTitle,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(lessonTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 56),
              const SizedBox(height: 16),
              Text(
                loc.translate('contentLockedAnnualPayment'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                loc.translate('contentUnavailableMsg'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
