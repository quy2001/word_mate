"""Dựng assets/data/en_vi.tsv: nghĩa tiếng Việt ngắn gọn của từ tiếng Anh.

Nguồn (CC BY-SA 4.0, trích bằng wiktextract):
  - Wiktionary tiếng Việt: https://kaikki.org/viwiktionary/raw-wiktextract-data.jsonl.gz
  - Mục tiếng Việt của Wiktionary tiếng Anh, tra ngược để xếp nghĩa thông dụng lên
    trước và bổ sung cụm từ còn thiếu:
    https://kaikki.org/dictionary/Vietnamese/kaikki.org-dictionary-Vietnamese.jsonl

Dùng: python3 tool/build_meanings.py raw-wiktextract-data.jsonl.gz kaikki.org-dictionary-Vietnamese.jsonl

Mỗi dòng: từ<TAB>loại:nghĩa|nghĩa<TAB>loại:nghĩa. Dạng biến đổi: từ<TAB>=từ gốc.
Các dòng xếp theo thứ tự byte để app tìm nhị phân, không phải đọc cả file.
"""
import collections
import gzip
import json
import math
import re
import sys

OUT = 'assets/data/en_vi.tsv'
MAX_PER_TYPE = 6
MAX_LENGTH = 36
TYPES = {'noun': 'noun', 'verb': 'verb', 'adj': 'adj', 'adv': 'adv'}
SKIPPED_POS = {'name', 'prefix', 'suffix', 'character', 'romanization', 'unknown', 'proverb'}
SKIPPED_TAGS = {'obsolete', 'archaic', 'no-gloss', 'alt-of', 'vulgar', 'error-lua-exec'}
SKIPPED_REVERSE_TAGS = SKIPPED_TAGS | {'form-of', 'rare', 'dated', 'slang', 'historical', 'dialectal'}
WORD = re.compile(r"[a-z][a-z' .-]*$")
LETTERS = 'a-zà-ãè-êìíò-õùúýăđĩũơưạ-ỹ'
VIETNAMESE = re.compile(rf"[{LETTERS}][{LETTERS}0-9 ,.'/-]*$", re.I)
MIN_COMMON = 5  # xuất hiện ít hơn mức này trong các định nghĩa thì coi là từ hiếm
FORM = re.compile(
    r"(?:quá khứ|số nhiều|phân từ|hiện tại|ngôi thứ|so sánh|cấp hơn|cấp nhất|bậc nhất|dạng)[^.;]*?"
    r"(?:của|của từ|:)\s+([a-z][a-z' -]*)\W*$", re.I)


def lower_first(s):
    first = s.split(' ')[0]
    if first.isupper() and len(first) > 1:
        return s
    if re.match(r'\w+ [A-ZĐ]', s):  # tên riêng: Việt Nam
        return s
    return s[:1].lower() + s[1:]


def clean(gloss):
    s = re.sub(r'\[[^\]]*\]', ' ', gloss)
    while True:
        t = re.sub(r'\([^()]*\)', ' ', s)
        if t == s:
            break
        s = t
    if '(' in s:
        s = s[:s.index('(')]
    s = s.replace(')', ' ').replace('|', ' ')
    s = re.sub(r'\s+', ' ', s)
    s = re.sub(r'\s+([,;.:])', r'\1', s)
    return s.strip(' .,;:…-–\'"')


def shorten(s):
    """Các cách nói gần nhau cách nhau bằng dấu phẩy: giữ những cách đầu còn vừa."""
    for part in s.split(';'):
        kept = ''
        for piece in (p.strip(' .,:') for p in part.split(',')):
            joined = f'{kept}, {piece}' if kept else piece
            if len(joined) > MAX_LENGTH:
                break
            kept = joined
        if len(kept) > 1 and VIETNAMESE.match(kept) and not kept.lower().startswith('xem '):
            return lower_first(kept)
    return ''


def key_of(phrase):
    """Bỏ qua khác biệt i/y (hiếu kì, hiếu kỳ) và chữ dẫn đầu."""
    s = re.sub(r'^(?:sự|việc|cái|con|quả|một cách) ', '', phrase.strip().lower())
    return s.translate(str.maketrans('yýỳỷỹỵ', 'iíìỉĩị'))


def pieces(meaning):
    return {key_of(p) for p in meaning.split(',')}


def read_reverse(path):
    """Từ tiếng Anh -> [((loại, từ tiếng Việt), độ xa nghĩa chính)], gần nhất đứng trước."""
    found = collections.defaultdict(dict)
    for line in open(path, encoding='utf-8'):
        o = json.loads(line)
        pos, vi = o.get('pos'), o['word']
        if pos in SKIPPED_POS or len(vi) > MAX_LENGTH or not re.match(r'[^\W\d_][^\W\d_ ]*(?: [^\W\d_]+)*$', vi):
            continue
        for i, sense in enumerate(o.get('senses', [])):
            if SKIPPED_REVERSE_TAGS & set(sense.get('tags') or []):
                continue
            for gloss in (sense.get('glosses') or [])[-1:]:
                gloss = re.sub(r'\([^()]*\)', ' ', gloss)
                for j, en in enumerate(re.split(r'[,;/]', gloss)):
                    en = ' '.join(en.strip(' .').lower().split())
                    en = re.sub(r'^(?:to be|to|an|a|the) ', '', en)
                    if not WORD.match(en) or len(en.split()) > 4:
                        continue
                    key, cost = (TYPES.get(pos, 'other'), vi), i * 2 + j
                    old = found[en].get(key)
                    if old is None or cost < old:
                        found[en][key] = cost
    return {en: sorted(v.items(), key=lambda e: e[1]) for en, v in found.items()}


def main(vi_path, en_path):
    reverse = read_reverse(en_path)
    words = collections.defaultdict(lambda: collections.defaultdict(list))
    counts = collections.Counter()
    bases = {}
    for line in gzip.open(vi_path, 'rt', encoding='utf-8'):
        if '"lang_code": "en"' not in line:
            continue
        o = json.loads(line)
        word, pos = ' '.join(o['word'].lower().split()), o.get('pos')
        if not WORD.match(word) or pos in SKIPPED_POS:
            continue
        for sense in o.get('senses', []):
            tags = set(sense.get('tags') or [])
            gloss = (sense.get('glosses') or [''])[-1]
            form = FORM.search(gloss)
            base = (sense.get('form_of') or [{}])[0].get('word') or (form and form.group(1))
            if base:
                bases.setdefault(word, base.strip().lower())
                continue
            if tags & (SKIPPED_TAGS | {'form-of'}):
                continue
            meaning = shorten(clean(gloss))
            for phrase in re.split(r'[^\w ]+', gloss.lower()):
                tokens = phrase.split()
                for size in range(1, 5):
                    counts.update(' '.join(tokens[i:i + size]) for i in range(len(tokens) - size + 1))
            group = words[word][TYPES.get(pos, 'other')]
            if meaning and meaning not in group and not (len(word) > 3 and word[:6] in meaning.lower()):
                group.append(meaning)

    def score(item):
        """Nhỏ là tốt: gần nghĩa chính và là từ hay dùng."""
        (_, vi), cost = item
        # Từ một tiếng hay là yếu tố Hán Việt (ái, đại), ít khi đứng một mình
        return cost - 1.5 * math.log10(counts[vi.lower()] + 0.1) + (0 if ' ' in vi else 1)

    reverse = {
        en: sorted((e for e in found if VIETNAMESE.match(e[0][1])), key=score) for en, found in reverse.items()
    }
    for word, found in reverse.items():
        if word in words or (' ' not in word and word in bases):
            continue
        usual = [e for e in found if counts[e[0][1].lower()] >= MIN_COMMON] or found[:1]
        for (kind, vi), _ in usual[:MAX_PER_TYPE]:
            words[word][kind].append(vi)

    lines = {}
    for word, groups in words.items():
        common = {}
        for i, item in enumerate(reverse.get(word, [])):
            (kind, vi), cost = item
            common.setdefault(key_of(vi), i)
            known = set().union(*map(pieces, groups[kind])) if kind in groups else set()
            if ' ' not in vi and any(key_of(v) in known for (_, v), _ in reverse[word]):
                continue
            if cost < 2 and i < 2 and counts[vi.lower()] >= MIN_COMMON and kind in groups and key_of(vi) not in known:
                groups[kind].append(vi)
        ranked = []
        for kind, meanings in groups.items():
            def rank(item):
                index, meaning = item
                hits = [common[p] for p in pieces(meaning) if p in common]
                return (min(hits), index) if hits else (1000, index)
            order = sorted(enumerate(meanings), key=rank)
            if order:
                ranked.append((rank(order[0])[0], len(ranked), kind, [m for _, m in order[:MAX_PER_TYPE]]))
        ranked.sort()
        if ranked:
            lines[word] = '\t'.join([word] + [f'{kind}:{"|".join(m)}' for _, _, kind, m in ranked])
    with_meaning = set(lines)
    for word, base in bases.items():
        for _ in range(3):  # better -> good, qua vài bước trung gian
            if base not in with_meaning:
                base = bases.get(base, base)
        if word not in with_meaning and base in with_meaning:
            lines[word] = f'{word}\t={base}'

    data = '\n'.join(lines[w] for w in sorted(lines, key=lambda w: w.encode())) + '\n'
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write(data)
    print(len(lines), 'từ,', len(data.encode()) // 1024, 'KB')


if __name__ == '__main__':
    main(*sys.argv[1:])
