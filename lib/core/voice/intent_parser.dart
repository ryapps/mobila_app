import 'voice_intent.dart';

class IntentParser {
  const IntentParser();

  VoiceIntent parse(String transcript) {
    final text = transcript.toLowerCase().trim();
    if (text.isEmpty) {
      return const UnknownIntent();
    }

    if (_containsAny(text, ['batalkan', 'cancel', 'stop'])) {
      return const CancelRideIntent();
    }

    if (_containsAny(text, ['ulang', 'ulangin', 'repeat'])) {
      return const RepeatIntent();
    }

    if (_containsAny(text, ['pesan', 'ke', 'tujuan'])) {
      final destination = _extractDestination(text);
      if (destination.isNotEmpty) {
        return BookRideIntent(destination);
      }
    }

    return const UnknownIntent();
  }

  String _extractDestination(String text) {
    final cleaned = text
        .replaceAll(RegExp(r'\b(pesan|ke|tujuan|tolong|mau)\b'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned;
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }
}
