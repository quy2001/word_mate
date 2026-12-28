"""Dựng assets/data/en_details.tsv: phiên âm, định nghĩa và ví dụ của từ tiếng Anh.

Nguồn:
  - CMUdict (Carnegie Mellon University): phiên âm giọng Mỹ
    https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict
  - WordNet 3.1 (Princeton University): định nghĩa, ví dụ
    https://wordnetcode.princeton.edu/wn3.1.dict.tar.gz
  - Wiktionary tiếng Việt (CC BY-SA 4.0): phiên âm và ví dụ còn thiếu, xem build_meanings.py

Chạy sau build_meanings.py:
  python3 tool/build_details.py cmudict.dict <thư mục dict của WordNet> raw-wiktextract-data.jsonl.gz

Mỗi dòng: từ<TAB>phiên âm<TAB>loại:định nghĩa|ví dụ<TAB>..., loại hay dùng đứng trước,
các dòng xếp theo thứ tự byte.
"""
import collections
import gzip
import json
import re
import sys

OUT = 'assets/data/en_details.tsv'
MEANINGS = 'assets/data/en_vi.tsv'
MAX_DEFINITION, MAX_EXAMPLE = 110, 100
WORD = re.compile(r"[a-z][a-z' .-]*$")

VOWELS = {
    'AA': 'ɑː', 'AE': 'æ', 'AH': 'ʌ', 'AO': 'ɔː', 'AW': 'aʊ', 'AY': 'aɪ', 'EH': 'e', 'ER': 'ɜːr',
    'EY': 'eɪ', 'IH': 'ɪ', 'IY': 'iː', 'OW': 'oʊ', 'OY': 'ɔɪ', 'UH': 'ʊ', 'UW': 'uː',
}
WEAK = {'AH': 'ə', 'ER': 'ər', 'IY': 'i'}
CONSONANTS = {
    'B': 'b', 'CH': 'tʃ', 'D': 'd', 'DH': 'ð', 'F': 'f', 'G': 'ɡ', 'HH': 'h', 'JH': 'dʒ', 'K': 'k', 'L': 'l',
    'M': 'm', 'N': 'n', 'NG': 'ŋ', 'P': 'p', 'R': 'r', 'S': 's', 'SH': 'ʃ', 'T': 't', 'TH': 'θ', 'V': 'v',
    'W': 'w', 'Y': 'j', 'Z': 'z', 'ZH': 'ʒ',
}
# Cụm phụ âm đứng được ở đầu âm tiết, để đặt dấu trọng âm đúng chỗ
ONSETS = {tuple(o.split()) for o in (
    'P L,P R,B L,B R,T R,T W,D R,D W,K L,K R,K W,G L,G R,G W,F L,F R,TH R,TH W,SH R,S P,S T,S K,S M,S N,S L,S W,S F,'
    'P Y,B Y,K Y,G Y,F Y,V Y,M Y,HH Y,'
    'S P L,S P R,S T R,S K R,S K W,S K Y,S P Y').split(',')}


def to_ipa(phones):
    nuclei = [i for i, p in enumerate(phones) if p[-1].isdigit()]
    marks = {}
    for n, i in enumerate(nuclei):
        start = nuclei[n - 1] + 1 if n else 0
        onset = i
        while onset > start:
            cluster = tuple(phones[onset - 1:i])
            if n and len(cluster) == 1 and cluster[0] == 'NG':
                break
            if n and len(cluster) > 1 and cluster not in ONSETS:
                break
            onset -= 1
        if len(nuclei) > 1 and phones[i][-1] in '12':
            marks[onset] = 'ˈ' if phones[i][-1] == '1' else 'ˌ'
    out = ''
    for i, p in enumerate(phones):
        out += marks.get(i, '')
        if p[-1].isdigit():
            base, stress = p[:-1], p[-1]
            out += WEAK[base] if stress == '0' and base in WEAK else VOWELS[base]
        else:
            out += CONSONANTS[p]
    return f'/{out}/'


def read_cmu(path):
    ipa = {}
    for line in open(path, encoding='utf-8'):
        word, *phones = line.split('#')[0].split()
        if '(' not in word and WORD.match(word):
            ipa[word] = to_ipa(phones)
    return ipa


def tidy(s):
    return ' '.join(s.replace('|', ' ').replace('\t', ' ').split()).strip(' ;')


def shorten(definition):
    kept = ''
    for part in definition.split(';'):
        joined = f'{kept};{part}' if kept else part
        if len(joined) > MAX_DEFINITION and kept:
            break
        kept = joined
    if len(kept) > MAX_DEFINITION:
        kept = kept[:MAX_DEFINITION].rsplit(' ', 1)[0].rstrip(' ,') + '…'
    return tidy(kept)


def mentions(example, word):
    stem = word.split(' ')[0]
    return stem[:max(3, len(stem) - 2)] in example.lower()


def best_example(examples):
    """Câu đầu tiên đủ dài để hiểu, không có thì lấy cụm đầu tiên."""
    return next((e for e in examples if len(e.split()) >= 4), examples[0] if examples else '')


def read_wordnet(folder):
    """từ -> {loại: (số lần dùng, định nghĩa, ví dụ)}"""
    used = collections.Counter()
    for line in open(f'{folder}/index.sense', encoding='utf-8'):
        key, _, _, count = line.split()
        lemma, rest = key.split('%')
        used[lemma, {'1': 'noun', '2': 'verb', '3': 'adj', '4': 'adv', '5': 'adj'}[rest[0]]] += int(count)
    found = collections.defaultdict(dict)
    for kind in ('noun', 'verb', 'adj', 'adv'):
        glosses = {}
        for line in open(f'{folder}/data.{kind}', encoding='utf-8'):
            if line.startswith(' '):
                continue
            head, gloss = line.split(' | ', 1)
            fields = head.split()
            forms = [re.sub(r'\(.*\)', '', fields[4 + 2 * i]) for i in range(int(fields[3], 16))]
            glosses[fields[0]] = (forms, gloss.strip())
        for line in open(f'{folder}/index.{kind}', encoding='utf-8'):
            if line.startswith(' '):
                continue
            fields = line.split()
            lemma, word = fields[0], fields[0].replace('_', ' ')
            if not WORD.match(word):
                continue
            definition, examples = '', []
            for offset in fields[-int(fields[2]):]:
                forms, gloss = glosses[offset]
                if lemma not in forms:  # chỉ có dạng viết hoa: tên riêng
                    continue
                if not definition:
                    definition = shorten(re.split(r';?\s*"', gloss)[0])
                examples += [tidy(e) for e in re.findall(r'"([^"]+)"', gloss)
                             if len(e) <= MAX_EXAMPLE and mentions(e, word)]
            if definition:
                found[word][kind] = (used[lemma, kind], definition, best_example(examples))
    return found


def read_wiktionary(path):
    """Phiên âm và ví dụ của Wiktionary tiếng Việt, dùng khi hai nguồn kia thiếu."""
    ipa, examples = {}, {}
    for line in gzip.open(path, 'rt', encoding='utf-8'):
        if '"lang_code": "en"' not in line:
            continue
        o = json.loads(line)
        word = ' '.join(o['word'].lower().split())
        for sound in o.get('sounds') or []:
            text = re.split(r'[/\[\],;]', (sound.get('ipa') or '').strip('/[] '))[0].strip()
            if text and word not in ipa and not text.startswith('-'):
                ipa[word] = f'/{tidy(text)}/'
        for sense in o.get('senses', []):
            for e in sense.get('examples') or []:
                text = tidy(e.get('text') or '')
                if 8 <= len(text) <= MAX_EXAMPLE and ' ' in text and mentions(text, word):
                    examples.setdefault((word, o.get('pos')), text)
    return ipa, examples


def main(cmu_path, wordnet_folder, wiktionary_path):
    ipa = read_cmu(cmu_path)
    wordnet = read_wordnet(wordnet_folder)
    more_ipa, more_examples = read_wiktionary(wiktionary_path)
    known = {line.split('\t', 1)[0] for line in open(MEANINGS, encoding='utf-8')}
    lines = {}
    for word in known | set(wordnet):
        groups = wordnet.get(word, {})
        # Thuật ngữ nhiều chữ hiếm gặp, không có nghĩa tiếng Việt thì bỏ cho nhẹ
        if word not in known and ' ' in word and not any(g[0] for g in groups.values()):
            continue
        sound = ipa.get(word) or more_ipa.get(word, '')
        if not sound and not groups:
            continue
        cells = [word, sound]
        for kind, (_, definition, example) in sorted(groups.items(), key=lambda g: -g[1][0]):
            example = best_example([e for e in (example, more_examples.get((word, kind))) if e])
            cells.append(f'{kind}:{definition}|{example}')
        lines[word] = '\t'.join(cells)
    # Từ chỉ có phiên âm: dạng biến đổi và các chữ để ghép phiên âm cho cụm từ
    for word, sound in ipa.items():
        if word not in lines and (word in known or word.rstrip("'s") in known):
            lines[word] = f'{word}\t{sound}'
    data = '\n'.join(lines[w] for w in sorted(lines, key=lambda w: w.encode())) + '\n'
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write(data)
    print(len(lines), 'từ,', len(data.encode()) // 1024, 'KB;', sum('\t/' in l for l in lines.values()), 'có phiên âm')


if __name__ == '__main__':
    main(*sys.argv[1:])
