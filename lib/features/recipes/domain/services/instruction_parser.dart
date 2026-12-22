/// Deli tekst uputstva iz API-ja na pojedinačne korake.
///
/// TheMealDB vraća uputstvo kao jedan tekst – nekad su koraci u posebnim
/// redovima (ponekad sa oznakama "STEP 1", "1." ...), a nekad je sve jedan
/// pasus. U drugom slučaju se tekst deli po rečenicama.
class InstructionParser {
  InstructionParser._();

  static final _stepHeader = RegExp(r'^(step\s*)?\d+[.):]?$', caseSensitive: false);
  static final _leadingNumber = RegExp(r'^(step\s*)?\d+\s*[.):]\s*', caseSensitive: false);
  static final _sentenceEnd = RegExp(r'(?<=[.!?])\s+(?=[A-Z])');

  static List<String> split(String instructions) {
    final normalized = instructions.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    var steps = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !_stepHeader.hasMatch(line))
        .map((line) => line.replaceFirst(_leadingNumber, '').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (steps.length == 1) {
      steps = steps.first
          .split(_sentenceEnd)
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return steps;
  }
}
