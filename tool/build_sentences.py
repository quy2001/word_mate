"""Dựng assets/data/sentences.tsv: câu mẫu tiếng Anh kèm bản dịch tiếng Việt.

Nguồn: Tatoeba (CC BY 2.0 FR), https://tatoeba.org
  https://downloads.tatoeba.org/exports/per_language/vie/vie_sentences.tsv.bz2
  https://downloads.tatoeba.org/exports/per_language/vie/vie-eng_links.tsv.bz2
  https://downloads.tatoeba.org/exports/per_language/eng/eng_sentences.tsv.bz2

Chạy: python3 tool/build_sentences.py <thư mục chứa 3 file đã giải nén>

Mỗi dòng: câu tiếng Anh<TAB>bản dịch, câu ngắn đứng trước.
"""
import re
import sys

OUT = 'assets/data/sentences.tsv'
MIN_WORDS, MAX_WORDS = 3, 14
PLAIN = re.compile(r"[A-Z][A-Za-z0-9 ,.'!?%$:-]*[.!?]$")
# Nội dung không hợp để đưa vào bài tập
AVOID = re.compile(
    r"\b(sex\w*|rap(e|ed|ist)|suicid\w*|kill\w*|murder\w*|naked|nude|porn\w*|prostitut\w*|whore\w*|bitch\w*|bastard\w*|"
    r"shit\w*|fuck\w*|damn|crap|hell|ass|asshole|penis|vagina|breasts?|virgin|condoms?|drugs?|cocaine|heroin|bombs?|"
    r"terroris\w*|nazis?|hitler|slut|dicks?|corpses?|slaves?|guns?|shot|stabbed|idiots?|stupid|communis\w*|"
    r"vietcong|torture\w*|execut(e|ed|ion)|hanged|strangl\w*|paracel\w*|spratly|taiwan\w*|putin|trump|gay|lesbian|homosexual\w*|god|jesus|allah|muslims?|jews?)\b", re.I)


def tidy(text):
    text = text.replace('\u2019', "'").replace('\u2018', "'").replace('\u201c', '"').replace('\u201d', '"')
    return ' '.join(text.replace('\t', ' ').split())


def main(folder):
    vi = {}
    for line in open(f'{folder}/vie_sentences.tsv', encoding='utf-8'):
        number, _, text = line.rstrip('\n').split('\t')
        vi[number] = tidy(text)
    links = [line.split() for line in open(f'{folder}/vie-eng_links.tsv', encoding='utf-8')]
    wanted = {e for _, e in links}
    en = {}
    for line in open(f'{folder}/eng_sentences.tsv', encoding='utf-8'):
        number, _, text = line.rstrip('\n').split('\t')
        if number in wanted:
            en[number] = tidy(text)
    pairs = {}
    for v, e in links:
        text, translation = en.get(e, ''), vi.get(v, '')
        words = len(text.split())
        if not (MIN_WORDS <= words <= MAX_WORDS and PLAIN.match(text)) or AVOID.search(text):
            continue
        # Một câu trọn vẹn, và bản dịch có độ dài hợp lý
        if re.search(r'[.!?] ', text) or '"' in translation or not translation:
            continue
        if not 0.5 <= len(translation) / len(text) <= 2.2 or not translation[0].isupper():
            continue
        translation = translation if translation[-1] in '.!?' else translation + text[-1]
        best = pairs.get(text.lower())
        # Nhiều bản dịch thì lấy bản dài gần bằng câu gốc nhất
        if best is None or abs(len(translation) - len(text)) < abs(len(best[1]) - len(text)):
            pairs[text.lower()] = (text, translation)
    rows = sorted(pairs.values(), key=lambda p: (len(p[0].split()), p[0]))
    with open(OUT, 'w', encoding='utf-8') as f:
        f.writelines(f'{a}\t{b}\n' for a, b in rows)
    print(len(rows), 'câu')


if __name__ == '__main__':
    main(*sys.argv[1:])
