"""Generator of data/validation/<species>.ron for the flowers arc (scratchpad helper, not part of the repo)."""
import os, re

WIKI = os.path.join(os.path.dirname(__file__), '..', 'web', 'wiki')
ACC = "2026-11-29"
MS = [1, 32, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335]
ME = [31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365]
MN = ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."]


def months(a, b):
    """1-based day-of-year span of months a..b (1-12), non-leap year."""
    return float(MS[a - 1]), float(ME[b - 1])


def mconv(a, b):
    lo, hi = months(a, b)
    return f"{MN[a-1]}-{MN[b-1]} = DOY {int(lo)}-{int(hi)} (jour de l'année compté depuis 1, année non bissextile ; conversion par nous)"


def wiki_meta(lang, latin):
    fn = os.path.join(WIKI, f"{lang}_{latin.replace(' ', '_')}.txt")
    with open(fn) as f:
        title = f.readline().split(': ', 1)[1].strip()
        rev = f.readline().split(': ', 1)[1].strip()
    return title, rev[:10]


class Src:
    def __init__(self, source, url, kind, read, lang):
        self.source, self.url, self.kind, self.read, self.lang = source, url, kind, read, lang


def IF(slug, name):
    return Src(f"Info Flora 2026. {name} : fiche espèce (description, période de floraison, milieux et répartition © Flora Helvetica 2018 ; type écologique ; valeurs écologiques d'après Landolt et al. 2010). Page modifiée le 27.11.2026.",
               f"https://www.infoflora.ch/fr/flore/{slug}.html", "primary", "full", "fr")


def PL(fid, name, lang):
    return Src(f"Pladias – Database of the Czech Flora and Vegetation (www.pladias.cz ; base décrite par Chytrý M. et al. 2021, Preslia 93: 1-87, doi:10.23855/preslia.2021.001, référence vérifiée sur Crossref, article non lu). Fiche de {name}, export PDF du portail daté du 28.11.2026.",
               f"https://www.pladias.cz/factsheet/default/{fid}", "primary", "table", lang)


def WP(lang, latin):
    title, rev = wiki_meta(lang, latin)
    names = {"de": "allemand", "en": "anglais", "fr": "français", "es": "espagnol", "it": "italien"}
    return Src(f"Wikipédia en {names[lang]}, article « {title} », révision du {rev} (texte source lu en entier).",
               f"https://{lang}.wikipedia.org/wiki/{title.replace(' ', '_')}", "wikipedia", "full", lang)


def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def opt(v):
    if v is None:
        return "None"
    if isinstance(v, str):
        return f"Some({q(v)})"
    return f"Some({float(v)!r})"


class File:
    def __init__(self, subject, header):
        self.subject, self.header, self.entries, self.ids = subject, header, [], set()

    def e(self, id, qty, src, site, extra=None, value=None, min=None, max=None, unit="-", spread="range", quote=None, note=None, age=None):
        assert re.fullmatch(r'[A-Za-z0-9_]+', id), id
        assert id not in self.ids, id
        if quote is not None:
            assert len(quote.split()) < 15, (id, quote)
        self.ids.add(id)
        self.entries.append(f"""        (
            id: {q(id)},
            quantity: {q(qty)},
            conditions: (age_years: {opt(age)}, site: {opt(site)}, extra: {opt(extra)}),
            value: {opt(value)},
            min: {opt(min)},
            max: {opt(max)},
            unit: {q(unit)},
            spread_kind: {q(spread)},
            source: {q(src.source)},
            url: {opt(src.url)},
            accessed: {q(ACC)},
            source_kind: {q(src.kind)},
            read: {q(src.read)},
            language: {q(src.lang)},
            quote: {opt(quote)},
            note: {opt(note)},
        ),""")

    # ---- shortcuts -------------------------------------------------------
    def flowering(self, id, src, site, a, b, quote=None, note=None, extra_pre=""):
        lo, hi = months(a, b)
        self.e(id, "flowering_doy", src, site, (extra_pre + mconv(a, b)).strip(), None, lo, hi, "doy", "range", quote, note)

    def cat(self, id, qty, src, site, category, quote=None, note=None):
        self.e(id, qty, src, site, category, None, None, None, "category", "single", quote, note)

    def write(self, path):
        with open(path, 'w') as f:
            f.write(self.header.rstrip() + "\n(\n")
            f.write(f"    subject: {q(self.subject)},\n    entries: [\n")
            f.write("\n".join(self.entries) + "\n")
            f.write("    ],\n)\n")
        return len(self.entries)
