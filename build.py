#!/usr/bin/env python3
"""Build the site.

    python3 build.py

Requires:  pip install saxonche   (Saxon-HE for Python; XSLT 3.0)

Reads XML/site.xml (generated from the spreadsheet by tools/build-manifest.py). For every
<document dir="…"> whose XML/<dir>/source.xml exists, transforms it with
XSLT/text-trans-notes.xsl into site/<dir>.html. Builds a year page for every year that has
at least one built document, and the Home page. Every page is self-contained (CSS inlined).
"""
from pathlib import Path
import xml.etree.ElementTree as ET
from saxonche import PySaxonProcessor

ROOT = Path(__file__).resolve().parent
XML = ROOT / "XML"
SITE = ROOT / "docs"
SITE_URL = "https://regnumsinense.com/"   # public address, for sitemap.xml and robots.txt
MANIFEST = XML / "site.xml"


def build():
    import subprocess, sys
    subprocess.run([sys.executable, "-I", str(ROOT / "tools" / "build-font.py"), str(SITE)], check=True)   # subset CJK font for the current texts
    manifest = ET.parse(MANIFEST).getroot()
    with PySaxonProcessor(license=False) as proc:
        page_xslt = proc.new_xslt30_processor()
        page = page_xslt.compile_stylesheet(stylesheet_file=str(ROOT / "XSLT" / "text-trans-notes.xsl"))
        if page is None:
            raise SystemExit(page_xslt.error_message)
        index_xslt = proc.new_xslt30_processor()
        index = index_xslt.compile_stylesheet(stylesheet_file=str(ROOT / "XSLT" / "index.xsl"))
        if index is None:
            raise SystemExit(index_xslt.error_message)

        built_years = []
        for year in manifest.findall("year"):
            any_built = False
            for doc in year.findall("document"):
                d = doc.get("dir")
                source = XML / d / "source.xml"
                if not source.exists():
                    continue
                any_built = True
                # one page per translated bracket: site/<dir>/<n>.html
                eng = XML / d / "english.xml"
                eng_root = ET.parse(eng).getroot() if eng.exists() else None
                TEI = "{http://www.tei-c.org/ns/1.0}"
                translated = set()
                if eng_root is not None:
                    for div in eng_root.iter(f"{TEI}div"):
                        if div.get("n") and any(div.find(f"{TEI}{t}") is not None for t in ("p", "ab", "head")):
                            translated.add(div.get("n"))
                for i, _bracket in enumerate(doc.findall("bracket"), start=1):
                    if str(i) not in translated:
                        continue
                    out = SITE / d / f"{i}.html"
                    out.parent.mkdir(parents=True, exist_ok=True)
                    depth = len(Path(d).parts)
                    page.set_parameter("root", proc.make_string_value("../" * depth))
                    page.set_parameter("year", proc.make_string_value(year.get("era", "")))
                    page.set_parameter("dir", proc.make_string_value(d))
                    page.set_parameter("bracket", proc.make_string_value(str(i)))
                    page.transform_to_file(source_file=str(source), output_file=str(out))
                    print(f"wrote {out.relative_to(ROOT)}")
                old = SITE / f"{d}.html"
                if old.exists():
                    old.unlink()
            if any_built:
                built_years.append(year)

        # video periods (XML/videos.xml): a section's <document dir="videos/<id>/<section>"> is built like a
        # year's document, one page per translated entry, <dir>/<n>.html, filed under the period's name
        vfile = XML / "videos.xml"
        if vfile.exists():
            for item in ET.parse(vfile).getroot().findall("video"):
                for section in item.findall("section"):
                    doc = section.find("document")
                    if doc is None:
                        continue
                    d = doc.get("dir")
                    source = XML / d / "source.xml"
                    eng = XML / d / "english.xml"
                    if not (source.exists() and eng.exists()):
                        continue
                    TEI = "{http://www.tei-c.org/ns/1.0}"
                    translated = {div.get("n") for div in ET.parse(eng).getroot().iter(f"{TEI}div")
                                  if div.get("n") and any(div.find(f"{TEI}{t}") is not None for t in ("p", "ab", "head"))}
                    for i, _bracket in enumerate(doc.findall("bracket"), start=1):
                        if str(i) not in translated:
                            continue
                        out = SITE / d / f"{i}.html"
                        out.parent.mkdir(parents=True, exist_ok=True)
                        depth = len(Path(d).parts)
                        page.set_parameter("root", proc.make_string_value("../" * depth))
                        page.set_parameter("year", proc.make_string_value(section.get("en", "")))
                        page.set_parameter("dir", proc.make_string_value(d))
                        page.set_parameter("bracket", proc.make_string_value(str(i)))
                        page.transform_to_file(source_file=str(source), output_file=str(out))
                        print(f"wrote {out.relative_to(ROOT)}")

        # year pages, only for years with something to show
        for year in built_years:
            year_dir = year.find("document").get("dir").split("/")[0]
            out = SITE / year_dir / "index.html"
            out.parent.mkdir(parents=True, exist_ok=True)
            index.set_parameter("year", proc.make_string_value(year.get("n")))
            index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
            print(f"wrote {out.relative_to(ROOT)}")

        # Home
        out = SITE / "index.html"
        index.set_parameter("year", proc.make_string_value(""))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # About (content in XML/about.xml)
        out = SITE / "about.html"
        index.set_parameter("page", proc.make_string_value("about"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # Atlas: the Site Atlas web output (atlas/atlas-map.html, written into the site further down) framed in a site page
        out = SITE / "atlas.html"
        index.set_parameter("page", proc.make_string_value("atlas"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # Search (client-side, over search-index.json)
        out = SITE / "search.html"
        index.set_parameter("page", proc.make_string_value("search"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # Sources by era / video (XML/site.xml side-groups and XML/videos.xml)
        out = SITE / "sources.html"
        index.set_parameter("page", proc.make_string_value("sources"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # Gazetteer: the cultural regions (XML/site.xml side-group 文化区)
        out = SITE / "gazetteer.html"
        index.set_parameter("page", proc.make_string_value("gazetteer"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # Library (XML/works.xml): the works of the scholars, by period
        out = SITE / "library.html"
        index.set_parameter("page", proc.make_string_value("library"))
        index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
        print(f"wrote {out.relative_to(ROOT)}")

        # video contents pages (XML/videos.xml, videos with an id)
        vfile = XML / "videos.xml"
        if vfile.exists():
            for item in ET.parse(vfile).getroot().findall("video"):
                if not item.get("id"):
                    continue
                out = SITE / "videos" / item.get("id") / "index.html"
                out.parent.mkdir(parents=True, exist_ok=True)
                old = SITE / "videos" / f"{item.get('id')}.html"
                if old.exists():
                    old.unlink()
                index.set_parameter("page", proc.make_string_value("video"))
                index.set_parameter("item", proc.make_string_value(item.get("id")))
                index.set_parameter("root", proc.make_string_value("../../"))
                index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
                index.set_parameter("root", proc.make_string_value(""))
                print(f"wrote {out.relative_to(ROOT)}")
            index.set_parameter("page", proc.make_string_value(""))
            index.set_parameter("item", proc.make_string_value(""))

        # newspaper pages (XML/newspapers.xml): one page per item, image beside transcription
        npfile = XML / "newspapers.xml"
        if npfile.exists():
            for item in ET.parse(npfile).getroot().findall("newspaper"):
                out = SITE / "newspapers" / f"{item.get('id')}.html"
                out.parent.mkdir(parents=True, exist_ok=True)
                index.set_parameter("page", proc.make_string_value("newspaper"))
                index.set_parameter("item", proc.make_string_value(item.get("id")))
                index.set_parameter("root", proc.make_string_value("../"))
                index.transform_to_file(source_file=str(MANIFEST), output_file=str(out))
                index.set_parameter("root", proc.make_string_value(""))
                print(f"wrote {out.relative_to(ROOT)}")
        index.set_parameter("page", proc.make_string_value(""))
        index.set_parameter("item", proc.make_string_value(""))

    write_search_index(manifest)

    # static assets (newspaper images and the like): assets/<path> -> site/<path>
    import re, shutil
    if (ROOT / "assets").is_dir():
        shutil.copytree(ROOT / "assets", SITE, dirs_exist_ok=True)

    # the Atlas map: atlas/atlas-map.html is the Site Atlas web output exactly as exported, so a new export is
    # dropped in unchanged; it is written into the site with the site's faces set at the file's own hooks
    # (HOOK 1, font links in <head>; HOOK 2, the --font-body variable). tools/build-font.py reads the same file,
    # so the Chinese web font holds its characters. The page is also set to open on its built-in outline background,
    # whatever background the export names; the visitor can still pick the others. One style rule is added for the
    # frame: with its title band hidden the page's map body sat in the grid row meant for the title, only as tall as
    # the rail's content, and left a band of page background under a short rail; the rule gives it the whole frame.
    atlas_src = ROOT / "atlas" / "atlas-map.html"
    if atlas_src.exists():
        page = atlas_src.read_text(encoding="utf-8")
        faces = "'Ysabeau Office', 'RS Serif CJK', 'Noto Serif SC', 'Noto Serif CJK SC', 'Songti SC', 'SimSun', serif"   # as body in css/style.css
        links = ('<link rel="stylesheet" href="https://fonts.googleapis.com/css?family=Ysabeau%20Office">\n'
                 '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600">\n'
                 '<style>' + (ROOT / "css" / "font-cjk.css").read_text(encoding="utf-8").replace("FONTROOT/", "").strip()
                 + '\n.framed .atlas { grid-template-rows: minmax(0, 1fr); }</style>\n')
        hook1, hook2 = re.compile(r"(<!-- HOOK 1[^\n]*-->\n)"), re.compile(r"(--font-body:)[^;]*;")
        if len(hook1.findall(page)) != 1 or len(hook2.findall(page)) != 1:
            raise SystemExit("atlas/atlas-map.html: HOOK 1 or the --font-body variable was not found")
        page = hook1.sub(lambda m: m.group(1) + links, page, count=1)
        page = hook2.sub(lambda m: m.group(1) + " " + faces + ";", page, count=1)
        data = re.search(r'<script type="application/json" id="atlas-data">.*?</script>', page, re.S)
        opened, n = re.subn(r'("basemap"\s*:\s*")[^"]*(")', r"\1outline\2", data.group(0) if data else "", count=1)
        if n != 1:
            raise SystemExit("atlas/atlas-map.html: the opening background (basemap) was not found in the data block")
        page = page[:data.start()] + opened + page[data.end():]
        (SITE / "atlas-map.html").write_text(page, encoding="utf-8")
        print("wrote atlas-map.html")

    # sitemap.xml and robots.txt for search engines
    pages = sorted(p for p in SITE.rglob("*.html") if p.name != "atlas-map.html")   # the framed map is reached through atlas.html
    urls = []
    for p in pages:
        rel = p.relative_to(SITE).as_posix()
        urls.append(SITE_URL + ("" if rel == "index.html" else rel[:-len("index.html")] if rel.endswith("/index.html") else rel))
    (SITE / "sitemap.xml").write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
        + "".join(f"  <url><loc>{u}</loc></url>\n" for u in urls) + "</urlset>\n", encoding="utf-8")
    (SITE / "robots.txt").write_text(f"User-agent: *\nAllow: /\nSitemap: {SITE_URL}sitemap.xml\n", encoding="utf-8")
    print(f"wrote sitemap.xml ({len(urls)} pages) and robots.txt")


def write_search_index(manifest):
    """site/search-index.json: every translated bracket (Chinese and English text) and every
    authority entry (persons, places, terms), with the pages each entry is tagged on."""
    import json, re
    TEI = "{http://www.tei-c.org/ns/1.0}"
    def text(el):
        return re.sub(r"\s+", " ", "".join(el.itertext())).strip().replace("\ue001", "").replace("\ue002", "")
    passages, where = [], {}
    # every document with its era: the years' documents (site.xml) and the video periods' (videos.xml)
    docs = [(year.get("era", ""), doc) for year in manifest.findall("year") for doc in year.findall("document")]
    vfile = XML / "videos.xml"
    if vfile.exists():
        for item in ET.parse(vfile).getroot().findall("video"):
            for section in item.findall("section"):
                if section.find("document") is not None:
                    docs.append((section.get("en", ""), section.find("document")))
    for era, doc in docs:
        if True:
            d = doc.get("dir")
            src, eng = XML / d / "source.xml", XML / d / "english.xml"
            if not (src.exists() and eng.exists()):
                continue
            src_divs = {dv.get("n"): dv for dv in ET.parse(src).getroot().iter(f"{TEI}div") if dv.get("n")}
            eng_divs = {dv.get("n"): dv for dv in ET.parse(eng).getroot().iter(f"{TEI}div") if dv.get("n")}
            for i, bracket in enumerate(doc.findall("bracket"), start=1):
                n = str(i)
                if n not in eng_divs or not any(eng_divs[n].find(f"{TEI}{t}") is not None for t in ("p", "ab", "head")):
                    continue
                url = f"{d}/{n}.html"
                label = f"{era} · {bracket.get('en') or bracket.text or n}"
                zh = text(src_divs[n]) if n in src_divs else ""
                en = text(eng_divs[n])
                # the page's annotations and introduction are searched too (the "no" field)
                extra = [f"{r.text or ''} {r.get('en', '')}".strip() for r in doc.findall("regnal") if r.get("n") == n]
                for fname in ("notes.xml", "intro.xml"):
                    fp = XML / d / fname
                    if fp.exists():
                        for dv in ET.parse(fp).getroot().iter(f"{TEI}div"):
                            if dv.get("n") == n:
                                extra.append(text(dv))
                passages.append({"url": url, "era": era, "title": bracket.get("en") or bracket.text or n, "zh": zh, "en": en, "no": " ".join(x for x in extra if x)})
                for dv in (src_divs.get(n), eng_divs.get(n)):
                    if dv is None:
                        continue
                    for tag, kind in (("persName", "person"), ("placeName", "place"), ("term", "term")):
                        for el in dv.iter(f"{TEI}{tag}"):
                            if el.get("n"):
                                where.setdefault((kind, el.get("n")), {})[url] = label
    entries = []
    auth = XML / "auth-files"
    # newspaper items (XML/newspapers.xml): the transcription, translation, introduction and notes of each item
    npfile = XML / "newspapers.xml"
    if npfile.exists():
        for item in ET.parse(npfile).getroot().findall("newspaper"):
            ja = " ".join(text(a.find("ja")) for a in item.findall("article") if a.find("ja") is not None)
            en = " ".join(text(a.find("en")) for a in item.findall("article") if a.find("en") is not None)
            extra = " ".join(text(x) for x in (item.find("intro"), item.find("notes")) if x is not None)
            passages.append({"url": f"newspapers/{item.get('id')}.html", "era": item.get("date-en", ""),
                             "title": f"{item.get('paper', '')} {item.get('paper-en', '')}".strip(), "zh": ja, "en": en, "no": extra})

    def notes(el):
        """(latest note, earlier versions joined): the latest is shown, the rest only matched."""
        ns = [text(nt) for nt in el.findall(f"{TEI}note") if text(nt)]
        return (ns[-1] if ns else "", " ".join(ns[:-1]))
    for p in ET.parse(auth / "persons.xml").getroot().iter(f"{TEI}person"):
        pn = p.find(f"{TEI}persName")
        name = text(pn.find(f"{TEI}name")) if pn is not None and pn.find(f"{TEI}name") is not None else ""
        alt = " ".join(text(x) for x in (pn.findall(f"{TEI}addName") + pn.findall(f"{TEI}roleName")) if text(x)) if pn is not None else ""
        alt = " ".join([alt] + [text(x) for x in p.findall(f"{TEI}persName")[1:]]).strip()   # Japanese readings and other forms
        entries.append(("person", p.get("n"), name, alt, *notes(p)))
    for pl in ET.parse(auth / "locations.xml").getroot().iter(f"{TEI}place"):
        pn = pl.find(f"{TEI}placeName")
        name = text(pn) if pn is not None else ""
        alt = " ".join(text(x) for x in pl.findall(f"{TEI}placeName")[1:])
        entries.append(("place", pl.get("n"), name, alt, *notes(pl)))
    for se in ET.parse(auth / "lexicon.xml").getroot().iter(f"{TEI}superEntry"):
        zh = en = defn = ""
        for e in se.findall(f"{TEI}entry"):
            orth = e.find(f"{TEI}form/{TEI}orth")
            if e.get("{http://www.w3.org/XML/1998/namespace}lang") == "zho":
                zh = text(orth) if orth is not None else ""
            else:
                en = text(orth) if orth is not None else ""
                defn = " ".join(text(df) for df in e.iter(f"{TEI}def") if text(df))
        entries.append(("term", se.get("n"), f"{zh} {en}".strip(), "", defn, ""))
    # traditional/simplified: a per-character map (built with OpenCC, one graph to one graph) so a search in
    # either script finds the other; the page's JS converts the query and the texts with the same map.
    chars = set()
    for ps in passages:
        chars.update(ps["zh"]); chars.update(ps["title"]); chars.update(ps.get("no", "")); chars.update(ps["en"])
    for k, n, nm, alt, note, more in entries:
        chars.update(nm); chars.update(alt); chars.update(note); chars.update(more)
    t2s = {}
    try:
        from opencc import OpenCC
        cc = OpenCC("t2s")
        for ch in chars:
            if ord(ch) < 0x2E80:
                continue
            sc = cc.convert(ch)
            if len(sc) == 1 and sc != ch:
                t2s[ch] = sc
    except ImportError:
        print("opencc not installed: traditional/simplified matching left out of the search index")
    # years: the year page, its reign label and the concurrent reign-years, so "248", "248 BC" or 魏安釐王二十九年 finds it
    years = []
    for year in manifest.findall("year"):
        docs = year.findall("document")
        if not any((XML / d.get("dir") / "source.xml").exists() for d in docs):
            continue
        years.append({"n": year.get("n"), "era": year.get("era", ""), "label": year.get("label", ""), "en": year.get("en", ""),
                      "url": docs[0].get("dir").split("/")[0] + "/index.html",
                      "also": [c.text or "" for c in year.findall("concurrent")] + [c.get("en", "") for c in year.findall("concurrent")]})
    for y in years:
        chars.update(y["label"]); chars.update("".join(y["also"]))
    try:
        for ch in chars:
            if ord(ch) >= 0x2E80 and ch not in t2s:
                sc = cc.convert(ch)
                if len(sc) == 1 and sc != ch:
                    t2s[ch] = sc
    except NameError:
        pass
    out = {"t2s": t2s, "years": years, "passages": passages, "entries": [
        {"kind": k, "name": nm, "alt": alt, "note": note, "more": more,
         "pages": [{"url": u, "label": l} for u, l in where.get((k, n), {}).items()]}   # manifest order = chronological
        for k, n, nm, alt, note, more in entries if nm]}
    (SITE / "search-index.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"wrote search-index.json ({len(passages)} passages, {len(out['entries'])} entries, {len(t2s)} t2s chars)")


if __name__ == "__main__":
    build()
