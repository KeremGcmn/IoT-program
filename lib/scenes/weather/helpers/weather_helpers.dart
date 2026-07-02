num extractNumber(String input) {
  if (input.isEmpty) return 0;
  String cleanInput = input.replaceAll(RegExp(r'[^\d.]'), '').trim();
  if (cleanInput.isEmpty) return 0;
  final match = RegExp(r'[\d.]+').firstMatch(cleanInput);
  if (match != null) {
    try {
      return num.parse(match.group(0)!);
    } catch (e) {
      return 0;
    }
  }
  return 0;
}
