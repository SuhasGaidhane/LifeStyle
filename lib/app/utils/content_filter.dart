/// Blocks objectionable words in posts and comments before they are sent
/// (App Store Guideline 1.2: "a method for filtering objectionable material
/// from being posted"). Reports, blocking and admin review handle the rest.
///
/// Matching is on whole words after lower-casing and undoing common
/// character swaps (0→o, 1→i, @→a, $→s …), so "sh1t" and "B@stard" match but
/// "Scunthorpe" or "class" don't.
class ContentFilter {
  ContentFilter._();

  static const _blocked = <String>{
    // English profanity, slurs and sexual terms
    'fuck', 'fucker', 'fucking', 'fucked', 'motherfucker', 'shit', 'bullshit',
    'bitch', 'bastard', 'asshole', 'dick', 'dickhead', 'cock', 'cunt', 'pussy',
    'slut', 'whore', 'porn', 'porno', 'xxx', 'rape',
    'rapist', 'nigger', 'nigga', 'faggot', 'fag', 'retard', 'wanker', 'twat',
    'prick', 'boobs', 'tits', 'blowjob', 'handjob', 'dildo', 'horny',
    // Hindi / Marathi abuse (romanised)
    'madarchod', 'maderchod', 'behenchod', 'bhenchod', 'bhosdi',
    'bhosdike', 'bhosdiwale', 'chutiya', 'chutiye', 'chut', 'lund', 'lauda',
    'lavda', 'loda', 'gaand', 'gand', 'gandu', 'randi', 'harami', 'haramkhor',
    'kamina', 'kuttiya', 'jhatu', 'jhaat',
    'zavadya', 'zhavadya', 'aighala', 'bhadwa', 'bhadve', 'chinal', 'raand',
    // Hindi abuse (Devanagari)
    'मादरचोद', 'बहनचोद', 'भोसडी', 'चूतिया', 'चुतिया', 'लंड', 'गांडू', 'रंडी',
    'हरामी', 'कमीना', 'भड़वा',
  };

  static const _swaps = {
    '0': 'o', '1': 'i', '!': 'i', '3': 'e', '4': 'a', '@': 'a',
    '5': 's', r'$': 's', '7': 't', '8': 'b',
  };

  /// True when [text] contains a blocked word.
  static bool isObjectionable(String text) {
    var t = text.toLowerCase();
    _swaps.forEach((k, v) => t = t.replaceAll(k, v));
    // Split on anything that isn't a letter (Latin or Devanagari).
    final words = t.split(RegExp(r'[^a-zऀ-ॿ]+'));
    for (final w in words) {
      if (w.isEmpty) continue;
      if (_blocked.contains(w)) return true;
      // Collapse stretched letters: "fuuuck" → "fuck".
      final squeezed = w.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
      if (_blocked.contains(squeezed)) return true;
    }
    return false;
  }

  static const message =
      'This contains words that break our Terms of Use. Please edit it and try again.';
}
