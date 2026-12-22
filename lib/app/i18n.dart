/// English source text is the key. A translation is a map from that text, so a
/// new language only needs `assets/data/i18n/<code>.json` and an entry below.
const supportedLanguages = {'en': 'English'};

Map<String, String> _active = const {};
void useTranslations(Map<String, String> t) => _active = t;

String tr(String text, [Map<String, Object> args = const {}]) {
  var out = _active[text] ?? text;
  args.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
  return out;
}
