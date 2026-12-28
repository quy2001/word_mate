/// Nhận ra một từ trong câu dù nó đã biến đổi: "achieve" trong "achieved".
class WordForms {
  /// Từ gốc, đã bỏ "to " đứng trước động từ.
  final String base;
  final RegExp _pattern;

  WordForms._(this.base, this._pattern);

  factory WordForms(String word) {
    final base = normalize(word);
    final words = base.split(' ');
    // Cụm từ thì chữ đầu biến đổi ("looked after"), hoặc chữ cuối ("bus stops")
    final alternatives = {
      for (final form in _formsOf(words.first)) [form, ...words.skip(1)].join(' '),
      if (words.length > 1)
        for (final form in _formsOf(words.last)) [...words.take(words.length - 1), form].join(' '),
    }.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return WordForms._(
      base,
      RegExp(
        "(?<![A-Za-z'-])(?:${alternatives.map((f) => RegExp.escape(f).replaceAll(' ', '[ -]')).join('|')})(?![A-Za-z-])",
        caseSensitive: false,
      ),
    );
  }

  static String normalize(String word) {
    final text = word.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return text.startsWith('to ') && text.length > 3 ? text.substring(3) : text;
  }

  /// Vị trí của từ trong [sentence], null nếu câu không dùng từ này.
  ({int start, int end})? find(String sentence) {
    if (base.isEmpty) return null;
    final match = _pattern.firstMatch(sentence);
    return match == null ? null : (start: match.start, end: match.end);
  }

  static Set<String> _formsOf(String word) {
    if (word.isEmpty) return {word};
    final last = word[word.length - 1];
    final stem = word.substring(0, word.length - 1);
    final beforeLast = word.length > 1 ? word[word.length - 2] : '';
    bool isVowel(String c) => c.isNotEmpty && 'aeiou'.contains(c);
    return {
      word,
      '${word}s',
      ...?_irregular[word],
      if (RegExp(r'(s|x|z|ch|sh|o)$').hasMatch(word)) '${word}es',
      if (last == 'y' && !isVowel(beforeLast)) ...['${stem}ies', '${stem}ied'],
      if (last == 'e') ...['${word}d', '${stem}ing'] else '${word}ed',
      if (word.endsWith('ie')) '${word.substring(0, word.length - 2)}ying',
      '${word}ing',
      // stop -> stopped, stopping
      if (word.length > 2 && isVowel(beforeLast) && !isVowel(last) && !'wxy'.contains(last) && !isVowel(word[word.length - 3]))
        ...['$word${last}ed', '$word${last}ing'],
    };
  }

  static final Map<String, List<String>> _irregular = {
    for (final row in _irregularRows.split(','))
      if (row.trim().split(' ') case [final base, ...final forms]) base: forms,
  };

  static const _irregularRows =
      'be am is are was were been,have has had,do does did done,go went gone,say said,get got gotten,make made,know knew known,'
      'think thought,take took taken,see saw seen,come came,give gave given,find found,tell told,feel felt,become became,'
      'leave left,mean meant,keep kept,begin began begun,show shown,hear heard,run ran,hold held,bring brought,write wrote written,'
      'sit sat,stand stood,lose lost,pay paid,meet met,lead led,understand understood,speak spoke spoken,spend spent,'
      'grow grew grown,win won,teach taught,buy bought,send sent,build built,fall fell fallen,draw drew drawn,break broke broken,'
      'sell sold,wear wore worn,rise rose risen,arise arose arisen,drive drove driven,eat ate eaten,choose chose chosen,'
      'catch caught,fly flew flown,fight fought,throw threw thrown,sing sang sung,sleep slept,swim swam swum,ride rode ridden,'
      'ring rang rung,drink drank drunk,forget forgot forgotten,forgive forgave forgiven,hide hid hidden,bite bit bitten,'
      'blow blew blown,feed fed,freeze froze frozen,hang hung,lay laid,lie lay lain,lend lent,light lit,seek sought,shake shook shaken,'
      'shine shone,shoot shot,sink sank sunk,steal stole stolen,stick stuck,strike struck,swear swore sworn,sweep swept,'
      'tear tore torn,wake woke woken,weep wept,wind wound,bend bent,bind bound,bleed bled,breed bred,deal dealt,dig dug,'
      'flee fled,overcome overcame,withdraw withdrew withdrawn,undergo underwent undergone,undertake undertook undertaken,'
      'mistake mistook mistaken,bear bore born borne,spring sprang sprung,spin spun,learn learnt,dream dreamt,burn burnt,smell smelt,'
      'spell spelt,spill spilt,prove proven,child children,man men,woman women,person people,foot feet,tooth teeth,mouse mice,goose geese,'
      'life lives,wife wives,knife knives,leaf leaves,half halves,shelf shelves,wolf wolves,thief thieves,loaf loaves,self selves,'
      'good better best,bad worse worst,far further farther';
}
