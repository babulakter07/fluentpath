/// Finds the dictionary form behind a word as it appears in a text. The only
/// dictionary is the app's own vocabulary, so many words will not be found.
library;

/// Base forms to try for [word], most likely first. Covers regular English
/// endings only.
List<String> baseForms(String word) {
  final text = word
      .toLowerCase()
      .replaceAll(RegExp('[‘’]'), "'")
      .replaceAll(RegExp(r'^[^a-z]+|[^a-z]+$'), '')
      .replaceAll(RegExp(r"'s$"), '');
  if (text.isEmpty) return const [];
  final forms = <String>{text};

  void strip(String suffix, [String add = '']) {
    if (text.length > suffix.length + 1 && text.endsWith(suffix)) {
      forms.add(text.substring(0, text.length - suffix.length) + add);
    }
  }

  strip('ies', 'y');
  strip('es');
  strip('s');
  strip('ied', 'y');
  strip('ed');
  strip('d');
  strip('ing');
  strip('ing', 'e');
  strip('est');
  strip('er');
  strip('ly');
  // "stopped" and "running" double the final consonant.
  for (final suffix in ['ed', 'ing']) {
    if (!text.endsWith(suffix)) continue;
    final stem = text.substring(0, text.length - suffix.length);
    if (stem.length > 2 && stem[stem.length - 1] == stem[stem.length - 2]) {
      forms.add(stem.substring(0, stem.length - 1));
    }
  }
  return forms.toList();
}
