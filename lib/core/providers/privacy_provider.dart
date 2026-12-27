import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global Privacy Mode flag (true = mask all monetary figures across the app).
class PrivacyModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final privacyModeProvider = NotifierProvider<PrivacyModeNotifier, bool>(
  PrivacyModeNotifier.new,
);
