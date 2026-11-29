<?xml version="1.0" encoding="UTF-8"?>
<!--
  Navigator pages, generated from XML/site.xml.

  Without the $year parameter: the Home page — the chronology, one line per year   →  site/index.html
  With $year = "-256":          that year's page — its concurrent regnal years and its sources  →  site/256bce/index.html

  A source page is linked only when its XML/<dir>/source.xml exists (doc-available), so the
  whole corpus can be listed while translations fill in one bracket at a time.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="xs tei"
    xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">

    <xsl:output method="xhtml" html-version="5" encoding="utf-8" indent="yes" omit-xml-declaration="yes" suppress-indentation="p ruby rt rb h3 h4 span a li"/>

    <xsl:param name="year" select="''"/>
    <xsl:param name="page" select="''"/>   <!-- '' = Home or a year page; 'about', 'search', 'sources' = those pages -->
    <xsl:variable name="about" select="document('about.xml', /)/about"/>
    <xsl:variable name="videos" select="document('videos.xml', /)/videos"/>
    <xsl:variable name="site" select="/site"/>
    <xsl:param name="item" select="''"/>   <!-- newspaper id for page='newspaper' -->
    <xsl:variable name="newspapers" select="document('newspapers.xml', /)/newspapers"/>
    <xsl:variable name="np" select="$newspapers/newspaper[@id = $item]"/>
    <xsl:variable name="works" select="document('works.xml', /)/works"/>
    <!-- the newest page (XML/newest.xml, written by tools/newest.py), for the Home page's button -->
    <xsl:variable name="newest" select="if (doc-available(resolve-uri('newest.xml', base-uri(/)))) then document('newest.xml', /)/newest else ()"/>
    <xsl:variable name="vid" select="$videos/video[@id = $item]"/>
    <xsl:variable name="pers" select="document('auth-files/persons.xml', /)"/>
    <xsl:variable name="places" select="document('auth-files/locations.xml', /)"/>
    <xsl:variable name="lex" select="document('auth-files/lexicon.xml', /)"/>

    <xsl:variable name="site-name" select="string(/site/name)"/>
    <xsl:variable name="css" select="unparsed-text('../css/style.css')"/>
    <!-- relative path to the site root: year pages and newspaper pages sit one level down, a video's page two (videos/<id>/index.html) -->
    <xsl:variable name="root" select="if ($page = 'video') then '../../' else if ($year = '' and $page != 'newspaper') then '' else '../'"/>
    <xsl:variable name="this-year" select="/site/year[@n = $year]"/>

    <!-- is a source page built yet? -->
    <xsl:function name="tei:built" as="xs:boolean">
        <xsl:param name="dir" as="xs:string"/>
        <xsl:sequence select="doc-available(resolve-uri(concat('../XML/', $dir, '/source.xml'), static-base-uri()))"/>
    </xsl:function>
    <!-- the folder a year's pages live in: 256bce, 210bce -->
    <xsl:function name="tei:year-dir" as="xs:string">
        <xsl:param name="y" as="element()"/>
        <xsl:sequence select="tokenize($y/document[1]/@dir, '/')[1]"/>
    </xsl:function>

    <!-- the reign a year label belongs to: 周赧王五十九年 → 周赧王 -->
    <xsl:function name="tei:reign" as="xs:string">
        <xsl:param name="label" as="xs:string"/>
        <!-- a double label (秦王政二十六年 / 秦始皇帝元年) is grouped under the new reign, its last part -->
        <xsl:sequence select="replace(normalize-space(tokenize($label, '/')[last()]), '[元一二三四五六七八九十百]+年$', '')"/>
    </xsl:function>

    <!-- compact chronology for the sidebar; $current = the year being shown, if any -->
    <xsl:template name="year-list">
        <xsl:param name="current" select="''"/>
        <nav class="chrono" aria-label="Chronology">
            <!-- sources that belong to an era rather than a single year; listed above the chronology,
                 grouped by the same reign headings so the two align. Entries are added later. -->
            <div class="era-sources">
                <h2>Sources by era / video</h2>
                <ul>
                    <li><xsl:if test="$page = 'sources'"><xsl:attribute name="class">current</xsl:attribute></xsl:if><a href="{$root}sources.html">Catalogue</a></li>
                    <li><xsl:if test="$page = 'gazetteer'"><xsl:attribute name="class">current</xsl:attribute></xsl:if><a href="{$root}gazetteer.html">Gazetteer</a></li>
                    <li><xsl:if test="$page = 'library'"><xsl:attribute name="class">current</xsl:attribute></xsl:if><a href="{$root}library.html">Library</a></li>
                </ul>
            </div>
            <h2>Chronology</h2>
            <xsl:for-each-group select="/site/year" group-adjacent="tei:reign(@label)">
                <xsl:sort select="xs:integer(@n)"/>
                <h3><span lang="zh"><xsl:value-of select="current-grouping-key()"/></span><xsl:if test="current-group()[1]/@reign-en != ''"><span class="gloss"><xsl:value-of select="current-group()[1]/@reign-en"/></span></xsl:if></h3>
                <ul>
                    <xsl:for-each select="current-group()">
                        <xsl:variable name="any-built" select="some $d in document satisfies tei:built($d/@dir)"/>
                        <li>
                            <xsl:if test="@n = $current"><xsl:attribute name="class">current</xsl:attribute></xsl:if>
                            <xsl:choose>
                                <xsl:when test="$any-built">
                                    <a href="{$root}{tei:year-dir(.)}/index.html"><span class="era"><xsl:value-of select="@era"/></span><xsl:text> </xsl:text><span lang="zh"><xsl:value-of select="@label"/></span></a>
                                </xsl:when>
                                <xsl:otherwise>
                                    <span class="unbuilt"><span class="era"><xsl:value-of select="@era"/></span><xsl:text> </xsl:text><span lang="zh"><xsl:value-of select="@label"/></span></span>
                                </xsl:otherwise>
                            </xsl:choose>
                            <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:for-each-group>
        </nav>
    </xsl:template>

    <!-- newspaper transcription / translation -->
    <xsl:template match="ja | en" mode="np"><div class="article"><xsl:apply-templates mode="np"/></div></xsl:template>
    <xsl:template match="head" mode="np"><h3><xsl:apply-templates mode="np"/></h3></xsl:template>
    <xsl:template match="subhead" mode="np"><h4><xsl:apply-templates mode="np"/></h4></xsl:template>
    <xsl:template match="p" mode="np"><p><xsl:apply-templates mode="np"/></p></xsl:template>
    <xsl:template match="dateline" mode="np"><span class="dateline">【<xsl:apply-templates mode="np"/>】</span></xsl:template>
    <xsl:template match="i | b | a" mode="np"><xsl:element name="{local-name()}"><xsl:copy-of select="@*"/><xsl:apply-templates mode="np"/></xsl:element></xsl:template>
    <xsl:template match="ruby" mode="np"><ruby><xsl:apply-templates mode="np"/></ruby></xsl:template>
    <xsl:template match="rt" mode="np"><rt><xsl:apply-templates mode="np"/></rt></xsl:template>
    <xsl:template match="persName" mode="np"><span class="pers"><xsl:apply-templates mode="np"/></span></xsl:template>
    <xsl:template match="placeName" mode="np"><span class="place"><xsl:apply-templates mode="np"/></span></xsl:template>
    <xsl:template match="term" mode="np"><span class="term"><xsl:apply-templates mode="np"/></span></xsl:template>
    <xsl:template match="span[@corresp]" mode="np">
        <xsl:variable name="all" select="ancestor::newspaper//en//span[@corresp]"/>
        <xsl:variable name="me" select="."/>
        <xsl:apply-templates mode="np"/><sup><xsl:value-of select="count($all[. &lt;&lt; $me]) + 1"/></sup>
    </xsl:template>

    <!-- the annotation panel of a newspaper item, in the form of the year pages' -->
    <xsl:template name="np-annotations">
        <xsl:param name="scope"/>
        <xsl:param name="notes"/>
        <xsl:if test="$scope//term">
            <h3><b>Terms</b></h3>
            <xsl:for-each-group select="$scope//term" group-by="data(@n)">
                <xsl:variable name="id" select="current-grouping-key()"/>
                <xsl:variable name="entry-src" select="$lex//tei:superEntry[data(@n) = $id]/tei:entry[not(@xml:lang = 'eng')]"/>
                <xsl:variable name="entry-eng" select="$lex//tei:superEntry[data(@n) = $id]/tei:entry[@xml:lang = 'eng']"/>
                <details>
                    <summary><b><span class="term"><xsl:value-of select="if ($entry-eng/tei:form[@type = 'ja-reading']) then $entry-eng/tei:form[@type = 'ja-reading']/tei:orth else string-join($entry-eng/tei:form[not(@type)]/tei:orth, '; ')"/><xsl:text> / </xsl:text><i lang="ja"><xsl:value-of select="string-join($entry-src/tei:form/tei:orth, '; ')"/></i></span></b></summary>
                    <xsl:variable name="pos" select="($entry-eng/tei:gramGrp/tei:pos)[normalize-space(.) != ''][1]"/>
                    <xsl:if test="$pos"><i><xsl:value-of select="$pos"/></i><xsl:text>. </xsl:text></xsl:if>
                    <xsl:value-of select="$entry-eng/tei:sense[1]/tei:def"/>
                    <br/>
                </details>
            </xsl:for-each-group>
        </xsl:if>
        <xsl:if test="$scope//persName">
            <h3><b>Persons</b></h3>
            <xsl:for-each-group select="$scope//persName" group-by="data(@n)">
                <xsl:variable name="p" select="$pers//tei:person[data(@n) = current-grouping-key()]"/>
                <details>
                    <summary><b><span class="pers"><xsl:value-of select="($p/tei:persName[@xml:lang = 'ja']/tei:name, $p/tei:persName[not(@xml:lang)]/tei:name)[1]"/></span></b></summary>
                    <xsl:value-of select="$p/tei:note[@xml:lang = 'eng'][last()]/tei:p"/>
                    <br/>
                </details>
            </xsl:for-each-group>
        </xsl:if>
        <xsl:if test="$scope//placeName">
            <h3><b>Places</b></h3>
            <xsl:for-each-group select="$scope//placeName" group-by="data(@n)">
                <xsl:variable name="pl" select="$places//tei:place[data(@n) = current-grouping-key()]"/>
                <details>
                    <summary><b><span class="place"><xsl:value-of select="($pl/tei:placeName[@xml:lang = 'ja'], $pl/tei:placeName[not(@xml:lang)]/*[1], $pl/tei:placeName[not(@xml:lang)])[1]"/></span></b></summary>
                    <xsl:value-of select="$pl/tei:note[@xml:lang = 'eng'][last()]"/>
                    <br/>
                </details>
            </xsl:for-each-group>
        </xsl:if>
        <xsl:if test="$scope//span[@corresp]">
            <h3><b>Notes</b></h3>
            <xsl:for-each select="$scope//span[@corresp]">
                <xsl:variable name="key" select="data(@corresp)"/>
                <details>
                    <summary><b><span class="note"><sup><xsl:value-of select="position()"/></sup><xsl:text> </xsl:text><xsl:value-of select="replace($key, '_', ' ')"/></span></b></summary>
                    <xsl:value-of select="$notes/interp[data(@corresp) = $key]"/>
                    <br/>
                </details>
            </xsl:for-each>
        </xsl:if>
    </xsl:template>

    <xsl:template match="/">
        <html lang="en" class="notranslate" translate="no">
            <head>
                <meta charset="utf-8"/>
                <meta name="google" content="notranslate"/>
                <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                <link rel="icon" href="{$root}favicon.ico" sizes="any"/>
                <link rel="icon" type="image/png" sizes="32x32" href="{$root}favicon-32.png"/>
                <link rel="icon" type="image/png" sizes="192x192" href="{$root}favicon-192.png"/>
                <link rel="apple-touch-icon" href="{$root}apple-touch-icon.png"/>
                <meta name="description">
                    <xsl:attribute name="content">
                        <xsl:choose>
                            <xsl:when test="$page = 'about'">About Regnum Sinense: the sources behind Atrium Concordiae's historical atlases of China, year by year, in Chinese and English.</xsl:when>
                            <xsl:when test="$page = 'search'">Search Regnum Sinense: the texts, translations, persons, places and terms.</xsl:when>
                            <xsl:when test="$page = 'atlas'">Regnum Sinense atlas: a map of sites, by category and era. The Atlas section is in perpetual development.</xsl:when>
                            <xsl:when test="$page = 'sources'">Regnum Sinense sources by era and by video: the Zhanguo Zonghengjia Shu, the cultural-region essays, and the videos of Atrium Concordiae with the years they cover.</xsl:when>
                            <xsl:when test="$page = 'video'"><xsl:value-of select="$vid/@title"/>: the sources behind the video, by period.</xsl:when>
                            <xsl:when test="$page = 'gazetteer'">Regnum Sinense gazetteer: the cultural-region essays, Qinghai–Tibet, the Western Regions, the Northeast and Inner Mongolia, by region.</xsl:when>
                            <xsl:when test="$page = 'library'">Regnum Sinense library: the works of the scholars, the later records and compilations drawn on beside the primary sources, by period.</xsl:when>
                            <xsl:when test="$page = 'newspaper'"><xsl:value-of select="$np/@paper"/><xsl:text> (</xsl:text><xsl:value-of select="$np/@paper-en"/><xsl:text>), </xsl:text><xsl:value-of select="$np/@date-en"/><xsl:text>: the clipping with its transcription — </xsl:text><xsl:value-of select="$np/@topic"/><xsl:text>.</xsl:text></xsl:when>
                            <xsl:when test="$year != ''"><xsl:value-of select="$this-year/@era"/><xsl:text> (</xsl:text><xsl:value-of select="$this-year/@label"/><xsl:if test="$this-year/@en != ''"><xsl:text>, </xsl:text><xsl:value-of select="$this-year/@en"/></xsl:if><xsl:text>): the sources for the year — </xsl:text><xsl:value-of select="string-join($this-year/document/@label, ', ')"/><xsl:text> — with English translation and notes.</xsl:text></xsl:when>
                            <xsl:otherwise>Regnum Sinense: the sources behind Atrium Concordiae's historical atlases of China, year by year from 256 BC — Chinese text, English translation and notes, side by side.</xsl:otherwise>
                        </xsl:choose>
                    </xsl:attribute>
                </meta>
                <title><xsl:value-of select="$site-name"/><xsl:choose><xsl:when test="$page = 'about'">: About</xsl:when><xsl:when test="$page = 'atlas'">: Atlas</xsl:when><xsl:when test="$page = 'search'">: Search</xsl:when><xsl:when test="$page = 'sources'">: Sources by era and video</xsl:when><xsl:when test="$page = 'library'">: Library</xsl:when><xsl:when test="$page = 'gazetteer'">: Gazetteer</xsl:when><xsl:when test="$page = 'video'"><xsl:text>: </xsl:text><xsl:value-of select="$vid/@title"/></xsl:when><xsl:when test="$page = 'newspaper'"><xsl:text>: </xsl:text><xsl:value-of select="$np/@paper"/><xsl:text> · </xsl:text><xsl:value-of select="$np/@date-en"/></xsl:when><xsl:when test="$year != ''"><xsl:text>: </xsl:text><xsl:value-of select="$this-year/@era"/></xsl:when></xsl:choose></title>
                <style><xsl:value-of select="$css" disable-output-escaping="yes"/><xsl:value-of select="replace(unparsed-text('../css/font-cjk.css'), 'FONTROOT/', $root)" disable-output-escaping="yes"/></style>
            </head>
            <body>
                <div class="header">
                    <div class="figure"><a class="wordmark" href="{$root}index.html"><xsl:value-of select="$site-name"/></a></div>
                </div>
                <div id="navbar">
                    <div class="navbar">
                        <a href="{$root}index.html">Home</a>
                        <a href="{$root}about.html">About</a>
                        <a href="{$root}atlas.html">Atlas</a>
                        <xsl:if test="$year != ''"><a href="index.html"><xsl:value-of select="$this-year/@era"/></a></xsl:if>
                        <form class="search" action="{$root}search.html" method="get" role="search"><input type="search" name="q" placeholder="Search" aria-label="Search the site"/><label class="whole" title="Match English by whole word only"><input type="checkbox" name="w" value="1"/> Whole words</label></form>
                    </div>
                    <div class="footer"></div>
                </div>

                <div class="content">
                    <div class="indent">
                        <xsl:choose>

                            <!-- ===== Search ===== -->
                            <xsl:when test="$page = 'search'">
                                <div class="about search-page">
                                    <h1>Search</h1>
                                    <hr/>
                                    <form class="search big" action="search.html" method="get" role="search"><input type="search" name="q" id="q" placeholder="A name, a place, a term, a phrase — in Chinese or English" aria-label="Search the site"/><button type="submit">Search</button><label class="whole"><input type="checkbox" name="w" id="w" value="1"/> Whole words only</label></form>
                                    <p class="hint" id="status">Searches the years (248, 248 BC or 秦庄襄王二年; a year beside a word, "248 蒙骜", searches that year alone), the Chinese texts, the English translations, the annotations and introductions, the newspaper items, and the entries for persons, places and terms. Traditional and simplified characters find each other. Unticked, Lu also finds Luoyang; ticked, English is matched by whole word.</p>
                                    <div id="results"></div>
                                    <script><xsl:text disable-output-escaping="yes">
(function () {
  var params = new URLSearchParams(location.search);
  var q = params.get('q') || '';
  var whole = params.get('w') === '1';
  var box = document.getElementById('q'); box.value = q;
  document.getElementById('w').checked = whole;
  var status = document.getElementById('status'), out = document.getElementById('results');
  if (!q.trim()) { box.focus(); return; }
  var needle = q.trim();
  // "248 蒙骜", "蒙骜 248 BC", "前248 Meng Ao": a year beside other words restricts the search to that year
  var inYear = null;
  var ytok = /(^|\s)(?:前|-)?(\d{1,4})\s*(?:bc|b\.c\.)?(?=\s|$)/i.exec(needle);
  if (ytok &amp;&amp; needle.replace(ytok[0], ' ').trim()) { inYear = ytok[2] + ' BC'; needle = needle.replace(ytok[0], ' ').trim(); }
  var lower = needle.toLowerCase();
  var t2s = {};
  function simp(s) { var o = ''; for (var i = 0; i &lt; s.length; i++) { var c = s.charAt(i); o += (t2s[c] || c); } return o; }
  function esc(s) { return s.replace(/[&amp;&lt;&gt;]/g, function (c) { return {'&amp;':'&amp;amp;','&lt;':'&amp;lt;','&gt;':'&amp;gt;'}[c]; }); }
  function key(text) { return simp(text).toLowerCase(); }
  // With "Whole words only" ticked, English is matched as whole words (Lu does not find Luoyang); otherwise as a
  // substring, as Chinese always is. The regex is built once the index (and its character map) has loaded.
  var latin = /[A-Za-z\u00C0-\u024F]/.test(needle);
  var L = 'A-Za-z\u00C0-\u024F';
  var rx;
  function buildRx() {
    var body = lower.replace(/[.*+?^${}()|[\]\\]/g, '\\$&amp;');
    rx = (latin &amp;&amp; whole) ? new RegExp('(^|[^' + L + '])(' + body + ')(?![' + L + '])', 'gi') : new RegExp('()(' + body + ')', 'gi');
  }
  function find(k, from) { rx.lastIndex = from || 0; var m = rx.exec(k); return m ? m.index + m[1].length : -1; }
  function has(text) { return find(key(text)) &gt;= 0; }
  // year names are matched by whole word in English whatever the tick, so "Lu" does not find Zhuangxiang
  var wrx;
  function hasWord(text) {
    if (!latin) return has(text);
    if (!wrx) wrx = new RegExp('(^|[^' + L + '])' + lower.replace(/[.*+?^${}()|[\]\\]/g, '\\$&amp;') + '(?![' + L + '])', 'i');
    return wrx.test(key(text));
  }
  function mark(text) {
    var k = key(text), i = find(k); if (i &lt; 0) return esc(text);
    var out = '', pos = 0;
    while (i &gt;= 0) { out += esc(text.slice(pos, i)) + '&lt;mark&gt;' + esc(text.slice(i, i + needle.length)) + '&lt;/mark&gt;'; pos = i + needle.length; i = find(k, pos); }
    return out + esc(text.slice(pos));
  }
  function snippet(text) {
    var i = find(key(text)); if (i &lt; 0) return '';
    var a = Math.max(0, i - 70), b = Math.min(text.length, i + needle.length + 110);
    return (a &gt; 0 ? '… ' : '') + mark(text.slice(a, b)) + (b &lt; text.length ? ' …' : '');
  }
  fetch('search-index.json').then(function (r) { return r.json(); }).then(function (ix) {
    t2s = ix.t2s || {};
    lower = simp(needle).toLowerCase();
    buildRx();
    var hits = { years: [], entries: [], passages: [] };
    // a year: "248", "248 BC", "248bc", "-248", "前248", or any of its reign-year names
    var ym = /^\s*(?:前|-)?\s*(\d{1,4})\s*(?:bc|b\.c\.|年)?\s*$/i.exec(needle);
    (ix.years || []).forEach(function (y) {
      if (inYear) { if (y.era === inYear) hits.years.push(y); return; }
      if (ym ? (String(-parseInt(y.n, 10)) === ym[1]) : (hasWord(y.label) || hasWord(y.en) || y.also.some(function (a) { return a &amp;&amp; hasWord(a); }))) hits.years.push(y);
    });
    ix.entries.forEach(function (e) {
      if (!has(e.name + ' ' + e.alt + ' ' + e.note + ' ' + e.more)) return;
      if (inYear) { var pgs = e.pages.filter(function (pg) { return pg.label.indexOf(inYear + ' ') === 0; }); if (!pgs.length) return; e = { kind: e.kind, name: e.name, alt: e.alt, note: e.note, more: e.more, pages: pgs }; }
      hits.entries.push(e);
    });
    ix.passages.forEach(function (p) {
      if (inYear &amp;&amp; p.era !== inYear) return;
      var inZh = has(p.zh), inEn = has(p.en), inNo = has(p.no || '');
      if (inZh || inEn || inNo || has(p.title)) hits.passages.push({ p: p, zh: inZh, en: inEn, no: inNo });
    });
    var n = hits.years.length + hits.entries.length + hits.passages.length;
    status.textContent = (n ? n + (n === 1 ? ' result for ' : ' results for ') + '“' + needle + '”' : 'Nothing found for “' + needle + '”') + (inYear ? ' in ' + inYear : '') + (n ? '' : '.');
    var html = '';
    if (hits.years.length) {
      html += '&lt;h2&gt;Years&lt;/h2&gt;&lt;ul class="hits"&gt;';
      hits.years.forEach(function (y) {
        html += '&lt;li&gt;&lt;a href="' + y.url + '"&gt;&lt;b&gt;' + esc(y.era) + '&lt;/b&gt; &lt;span lang="zh"&gt;' + esc(y.label) + '&lt;/span&gt;&lt;/a&gt;';
        if (y.en) html += ' &lt;span class="where"&gt;' + esc(y.en) + '&lt;/span&gt;';
        var also = y.also.filter(function (a) { return a &amp;&amp; /[\u2E80-\uFFFF]/.test(a); });
        if (also.length) html += '&lt;br/&gt;&lt;span class="where" lang="zh"&gt;' + also.map(esc).join(' · ') + '&lt;/span&gt;';
        html += '&lt;/li&gt;';
      });
      html += '&lt;/ul&gt;';
    }
    if (hits.entries.length) {
      html += '&lt;h2&gt;Entries&lt;/h2&gt;&lt;ul class="hits"&gt;';
      hits.entries.forEach(function (e) {
        html += '&lt;li&gt;&lt;span class="kind"&gt;' + e.kind + '&lt;/span&gt; &lt;b&gt;' + mark(e.name) + '&lt;/b&gt;' + (e.alt ? ' &lt;span class="alt"&gt;' + mark(e.alt) + '&lt;/span&gt;' : '') + '&lt;br/&gt;&lt;span class="snip"&gt;' + mark(e.note) + '&lt;/span&gt;';
        if (e.pages.length) { html += '&lt;br/&gt;&lt;span class="where"&gt;on: '; html += e.pages.map(function (pg) { return '&lt;a href="' + pg.url + '"&gt;' + esc(pg.label) + '&lt;/a&gt;'; }).join(' · '); html += '&lt;/span&gt;'; }
        html += '&lt;/li&gt;';
      });
      html += '&lt;/ul&gt;';
    }
    if (hits.passages.length) {
      html += '&lt;h2&gt;Passages&lt;/h2&gt;&lt;ul class="hits"&gt;';
      hits.passages.forEach(function (h) {
        var p = h.p;
        html += '&lt;li&gt;&lt;a href="' + p.url + '"&gt;&lt;b&gt;' + esc(p.era) + '&lt;/b&gt; · ' + esc(p.title) + '&lt;/a&gt;';
        if (h.zh) html += '&lt;br/&gt;&lt;span class="snip" lang="zh"&gt;' + snippet(p.zh) + '&lt;/span&gt;';
        if (h.en) html += '&lt;br/&gt;&lt;span class="snip"&gt;' + snippet(p.en) + '&lt;/span&gt;';
        if (h.no &amp;&amp; !h.zh &amp;&amp; !h.en) html += '&lt;br/&gt;&lt;span class="snip"&gt;&lt;span class="kind"&gt;notes&lt;/span&gt; ' + snippet(p.no) + '&lt;/span&gt;';
        html += '&lt;/li&gt;';
      });
      html += '&lt;/ul&gt;';
    }
    out.innerHTML = html;
  }).catch(function () { status.textContent = 'The search index could not be loaded.'; });
})();
</xsl:text></script>
                                </div>
                            </xsl:when>

                            <!-- ===== a video's contents page ===== -->
                            <xsl:when test="$page = 'video'">
                                <div class="nav-grid">
                                <xsl:call-template name="year-list"/>
                                <div class="overview sources-page video-page">
                                    <h1><xsl:value-of select="$vid/@title"/></h1>
                                    <xsl:if test="$vid/@label"><p class="era-line"><span lang="zh"><xsl:value-of select="$vid/@label"/></span><xsl:if test="$vid/@url"><xsl:text> · </xsl:text><a href="{$vid/@url}">watch</a></xsl:if></p></xsl:if>
                                    <hr/>
                                    <p>The sources behind the video, by period. Before 770 BC the dating is approximate, so the Shang and Western Zhou sources are given by period rather than by year; from 770 BC the record is read year by year, as in the <a href="{$root}index.html">chronology</a>.</p>
                                    <div class="sources-grid one">
                                        <section>
                                            <h2>By period</h2>
                                            <ul>
                                                <xsl:for-each select="$vid/section">
                                                    <!-- a period is built when its document (videos.xml) has translated entries; each entry is a page, <dir>/<n>.html -->
                                                    <xsl:variable name="sdoc" select="document"/>
                                                    <xsl:variable name="eng" select="if ($sdoc and doc-available(resolve-uri(concat('../XML/', $sdoc/@dir, '/english.xml'), static-base-uri()))) then document(concat('../XML/', $sdoc/@dir, '/english.xml')) else ()"/>
                                                    <xsl:variable name="built" as="xs:string*">
                                                        <xsl:for-each select="$sdoc/bracket"><xsl:variable name="i" select="position()"/><xsl:if test="$eng//tei:div[@n = string($i)]/tei:p"><xsl:sequence select="string($i)"/></xsl:if></xsl:for-each>
                                                    </xsl:variable>
                                                    <li>
                                                        <xsl:if test="exists($built)"><xsl:attribute name="class">period</xsl:attribute></xsl:if>
                                                        <xsl:choose>
                                                            <xsl:when test="exists($built)"><span lang="zh"><xsl:value-of select="@label"/></span></xsl:when>
                                                            <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="@label"/></span></xsl:otherwise>
                                                        </xsl:choose>
                                                        <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                                                        <xsl:if test="$sdoc/bracket">
                                                            <ul class="entries">
                                                                <xsl:for-each select="$sdoc/bracket">
                                                                    <xsl:variable name="i" select="position()"/>
                                                                    <li>
                                                                        <xsl:choose>
                                                                            <xsl:when test="string($i) = $built"><a href="{tokenize($sdoc/@dir, '/')[last()]}/{$i}.html" lang="zh"><xsl:value-of select="normalize-space(.)"/></a></xsl:when>
                                                                            <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="normalize-space(.)"/></span></xsl:otherwise>
                                                                        </xsl:choose>
                                                                        <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                                                                        <xsl:for-each select="$sdoc/regnal[@n = string($i)]"><span class="gloss"><span lang="zh"><xsl:value-of select="normalize-space(.)"/></span><xsl:if test="@en != ''"><xsl:text> · </xsl:text><xsl:value-of select="@en"/></xsl:if></span></xsl:for-each>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </xsl:if>
                                                    </li>
                                                </xsl:for-each>
                                            </ul>
                                            <xsl:for-each select="$vid/years">
                                                <hr/>
                                                <h3><span class="unbuilt"><xsl:value-of select="@en"/></span></h3>
                                                <p class="hint">To be built year by year, in the chronology's form.</p>
                                            </xsl:for-each>
                                            <p class="hint">Sources in grey are not yet on the site.</p>
                                        </section>
                                    </div>
                                </div>
                                </div>
                            </xsl:when>

                            <!-- ===== Gazetteer: the cultural regions ===== -->
                            <xsl:when test="$page = 'gazetteer'">
                                <div class="nav-grid">
                                <xsl:call-template name="year-list"/>
                                <div class="overview sources-page gazetteer">
                                    <h1>Gazetteer</h1>
                                    <p class="era-line">Cultural regions <span lang="zh">文化区</span></p>
                                    <hr/>
                                    <p>The regions beyond the states of the chronology, each with its own account across the years: the essays of the cultural-region sheets, indexed here by region.</p>
                                    <div class="sources-grid two">
                                        <xsl:for-each select="('home', 'foreign')">
                                            <xsl:variable name="kind" select="."/>
                                            <section>
                                                <h2><xsl:value-of select="if ($kind = 'foreign') then 'By region (foreign)' else 'By region'"/></h2>
                                                <ul>
                                                    <xsl:for-each select="$site/side-group[@label = '文化区']/side-source[($kind = 'foreign') = (@foreign = 'yes')]">
                                                        <xsl:variable name="built" select="doc-available(resolve-uri(concat('../XML/', @id, '/source.xml'), static-base-uri()))"/>
                                                        <li>
                                                            <xsl:choose>
                                                                <xsl:when test="$built"><a href="{$root}{@id}.html" lang="zh"><xsl:value-of select="@label"/></a></xsl:when>
                                                                <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="@label"/></span></xsl:otherwise>
                                                            </xsl:choose>
                                                            <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                                                        </li>
                                                    </xsl:for-each>
                                                </ul>
                                                <xsl:if test="$kind = 'home'"><p class="hint">Regions in grey are not yet on the site.</p></xsl:if>
                                            </section>
                                        </xsl:for-each>
                                    </div>
                                </div>
                                </div>
                            </xsl:when>

                            <!-- ===== Library: works of the scholars ===== -->
                            <xsl:when test="$page = 'library'">
                                <div class="nav-grid">
                                <xsl:call-template name="year-list"/>
                                <div class="overview sources-page library">
                                    <h1>Library</h1>
                                    <p class="era-line"><xsl:value-of select="$works/@en"/><xsl:text> </xsl:text><span lang="zh"><xsl:value-of select="$works/@label"/></span></p>
                                    <hr/>
                                    <p>The works of the scholars: later records and compilations, not themselves primary sources, drawn on beside the <a href="sources.html">sources</a> of the chronology. Each is listed in the edition used, with its author as the editor gives him.</p>
                                    <div class="sources-grid one">
                                        <section>
                                            <h2>By period</h2>
                                            <xsl:for-each select="$works/group">
                                                <h3 id="{@id}"><span lang="zh"><xsl:value-of select="@label"/></span><xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if></h3>
                                                <xsl:for-each-group select="work | break" group-starting-with="break">
                                                    <ul class="works">
                                                        <xsl:for-each select="current-group()[self::work]">
                                                            <xsl:variable name="built" select="@id and doc-available(resolve-uri(concat('../XML/', @id, '/source.xml'), static-base-uri()))"/>
                                                            <li>
                                                                <xsl:choose>
                                                                    <xsl:when test="$built"><a href="{$root}{@id}.html" lang="zh"><xsl:value-of select="@title"/>（<xsl:value-of select="@edition"/>）<xsl:if test="@author != ''">——<xsl:value-of select="@author"/></xsl:if></a></xsl:when>
                                                                    <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="@title"/>（<xsl:value-of select="@edition"/>）<xsl:if test="@author != ''">——<xsl:value-of select="@author"/></xsl:if></span></xsl:otherwise>
                                                                </xsl:choose>
                                                                <span class="gloss"><i><xsl:value-of select="@roman"/></i><xsl:text>, </xsl:text><xsl:value-of select="@edition-en"/><xsl:if test="@author-en != ''"><xsl:text> — </xsl:text><xsl:value-of select="@author-en"/></xsl:if><xsl:text>: </xsl:text><xsl:value-of select="@en"/></span>
                                                            </li>
                                                        </xsl:for-each>
                                                    </ul>
                                                </xsl:for-each-group>
                                            </xsl:for-each>
                                            <p class="hint">Works in grey are not yet on the site.</p>
                                        </section>
                                    </div>
                                </div>
                                </div>
                            </xsl:when>

                            <!-- ===== Sources by era / video ===== -->
                            <xsl:when test="$page = 'sources'">
                                <div class="nav-grid">
                                <xsl:call-template name="year-list"/>
                                <div class="overview sources-page">
                                    <h1>Sources by era and by video</h1>
                                    <hr/>
                                    <p>Besides the year pages of the <a href="index.html">chronology</a>, the site holds sources that belong to a whole era rather than to one year, and it accompanies the videos of Atrium Concordiae. Both are indexed here.</p>
                                    <div class="sources-grid">
                                        <section>
                                            <h2>By era</h2>
                                            <xsl:for-each select="/site/side-group[not(@label = '文化区')]">
                                                <h3><span lang="zh"><xsl:value-of select="@label"/></span><xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if></h3>
                                                <ul>
                                                    <xsl:if test="not(side-source)"><li><span class="unbuilt">to be added</span></li></xsl:if>
                                                    <xsl:for-each select="side-source">
                                                        <xsl:variable name="built" select="doc-available(resolve-uri(concat('../XML/', @id, '/source.xml'), static-base-uri()))"/>
                                                        <li>
                                                            <xsl:choose>
                                                                <xsl:when test="$built"><a href="{$root}{@id}.html" lang="zh"><xsl:value-of select="@label"/></a></xsl:when>
                                                                <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="@label"/></span></xsl:otherwise>
                                                            </xsl:choose>
                                                            <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                                                        </li>
                                                    </xsl:for-each>
                                                </ul>
                                            </xsl:for-each>
                                            <p class="hint">Sources in grey are not yet on the site.</p>
                                        </section>
                                        <section>
                                            <h2>By newspaper</h2>
                                            <p class="hint">A trial column.</p>
                                            <ul class="newspapers">
                                                <xsl:for-each select="$newspapers/newspaper">
                                                    <li>
                                                        <a href="{$root}newspapers/{@id}.html"><span lang="ja"><xsl:value-of select="@paper"/></span><xsl:text> · </xsl:text><xsl:value-of select="@date-en"/></a>
                                                        <span class="gloss"><xsl:value-of select="@paper-en"/><xsl:text> (</xsl:text><xsl:value-of select="@place"/><xsl:text>) · </xsl:text><xsl:value-of select="@era"/><xsl:text>: </xsl:text><xsl:value-of select="@topic"/></span>
                                                    </li>
                                                </xsl:for-each>
                                            </ul>
                                        </section>
                                        <section>
                                            <h2>By video</h2>
                                            <xsl:choose>
                                                <xsl:when test="$videos/video">
                                                    <ul class="videos">
                                                        <xsl:for-each select="$videos/video">
                                                            <li>
                                                                <xsl:choose>
                                                                    <xsl:when test="@id"><a href="{$root}videos/{@id}/index.html"><xsl:value-of select="@title"/></a></xsl:when>
                                                                    <xsl:when test="@url"><a href="{@url}"><xsl:value-of select="@title"/></a></xsl:when>
                                                                    <xsl:otherwise><span class="unbuilt"><xsl:value-of select="@title"/></span></xsl:otherwise>
                                                                </xsl:choose>
                                                                <xsl:variable name="from" select="if (@from) then xs:integer(@from) else 1"/>
                                                                <xsl:variable name="to" select="if (@to) then xs:integer(@to) else 0"/>
                                                                <span class="years">
                                                                    <xsl:for-each select="$site/year[xs:integer(@n) ge $from and xs:integer(@n) le $to]">
                                                                        <xsl:sort select="xs:integer(@n)"/>
                                                                        <xsl:variable name="any-built" select="some $d in document satisfies tei:built($d/@dir)"/>
                                                                        <xsl:if test="position() gt 1"> · </xsl:if>
                                                                        <xsl:choose>
                                                                            <xsl:when test="$any-built"><a href="{$root}{tei:year-dir(.)}/index.html"><xsl:value-of select="@era"/></a></xsl:when>
                                                                            <xsl:otherwise><span class="unbuilt"><xsl:value-of select="@era"/></span></xsl:otherwise>
                                                                        </xsl:choose>
                                                                    </xsl:for-each>
                                                                </span>
                                                                <xsl:if test="normalize-space(string-join(text(), '')) != ''"><span class="gloss"><xsl:value-of select="normalize-space(string-join(text(), ''))"/></span></xsl:if>
                                                            </li>
                                                        </xsl:for-each>
                                                    </ul>
                                                </xsl:when>
                                                <xsl:otherwise>
                                                    <p>Videos are listed here as they are released, each with the years of the chronology it covers. Until then, the studio's channels: <a href="https://www.youtube.com/@AtriumConcordiae">YouTube</a> · <a href="https://space.bilibili.com/3546780023131053">Bilibili</a>.</p>
                                                </xsl:otherwise>
                                            </xsl:choose>
                                        </section>
                                    </div>
                                </div>
                                </div>
                            </xsl:when>

                            <!-- ===== a newspaper item: clipping above, then transcription, translation, annotations ===== -->
                            <xsl:when test="$page = 'newspaper'">
                                <div class="newspaper">
                                    <h1><span lang="ja"><xsl:value-of select="$np/@paper"/></span></h1>
                                    <p class="era-line"><xsl:value-of select="$np/@paper-en"/><xsl:text> (</xsl:text><xsl:value-of select="$np/@place"/><xsl:text>), </xsl:text><xsl:value-of select="$np/@date-en"/></p>
                                    <p class="era-line">Newspaper · <a href="{$root}sources.html">Catalogue</a> · <xsl:value-of select="$np/@era"/><xsl:text> </xsl:text><span lang="zh"><xsl:value-of select="$np/@era-zh"/></span> · <xsl:value-of select="$np/@topic"/></p>
                                    <hr/>
                                    <figure class="clipping">
                                        <img src="{$root}{$np/@image}" alt="{$np/@paper} {$np/@date-en}" title="Click to enlarge; click again or press Esc to close"/>
                                        <figcaption>Source: <a href="{$np/@source}"><xsl:value-of select="$np/@source-label"/></a>. Click the clipping to enlarge it; click again, or press Esc, to close.</figcaption>
                                    </figure>
                                    <div class="lightbox" hidden="hidden"><img src="{$root}{$np/@image}" alt=""/></div>
                                    <hr/>
                                    <h2 id="introduction">Introduction</h2>
                                    <div class="intro"><xsl:apply-templates select="$np/intro/node()" mode="np"/></div>
                                    <hr/>
                                    <h2 id="text">Text and Translation</h2>
                                    <div id="document" class="responsive-three-column-grid newspaper-columns">
                                        <div><h2>Text: Japanese source</h2></div>
                                        <div><h2>Text: English Translation</h2></div>
                                        <div><h2>Annotations</h2></div>
                                        <!-- the articles as a subgrid of the first two columns: one row for each heading, one for each
                                             paragraph, so the Japanese and the English stay level with each other -->
                                        <div class="bracket-text">
                                            <xsl:for-each select="$np/article">
                                                <xsl:variable name="ja" select="ja"/>
                                                <xsl:variable name="en" select="en"/>
                                                <div class="cell-src bracket-head" lang="ja"><p class="bracket"><b><xsl:apply-templates select="$ja/head/node()" mode="np"/></b></p><xsl:if test="$ja/subhead"><p class="bracket subhead"><xsl:apply-templates select="$ja/subhead/node()" mode="np"/></p></xsl:if></div>
                                                <div class="cell-eng bracket-head" lang="en"><p class="bracket"><b><xsl:apply-templates select="$en/head/node()" mode="np"/></b></p><xsl:if test="$en/subhead"><p class="bracket subhead"><xsl:apply-templates select="$en/subhead/node()" mode="np"/></p></xsl:if></div>
                                                <xsl:for-each select="1 to max((count($ja/p), count($en/p)))">
                                                    <xsl:variable name="i" select="."/>
                                                    <div class="cell-src para" lang="ja"><p><xsl:apply-templates select="$ja/p[$i]/node()" mode="np"/></p></div>
                                                    <div class="cell-eng para" lang="en"><p><xsl:apply-templates select="$en/p[$i]/node()" mode="np"/></p></div>
                                                </xsl:for-each>
                                            </xsl:for-each>
                                        </div>
                                        <div class="notes cell-notes">
                                            <p><i>Click each triangle to expand/collapse note</i><br/><a href="#">Top of page</a><xsl:text> | </xsl:text><a href="#document">Top of text</a></p>
                                            <xsl:call-template name="np-annotations"><xsl:with-param name="scope" select="$np/article/en"/><xsl:with-param name="notes" select="$np/notes"/></xsl:call-template>
                                        </div>
                                    </div>
                                    <script><xsl:text disable-output-escaping="yes">
(function () {
  var fig = document.querySelector('figure.clipping'), box = document.querySelector('.lightbox');
  if (!fig || !box) return;
  function close() { box.hidden = true; document.body.classList.remove('has-lightbox'); }
  fig.querySelector('img').addEventListener('click', function () { box.hidden = false; document.body.classList.add('has-lightbox'); });
  box.addEventListener('click', close);
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') close(); });
})();
</xsl:text></script>
                                </div>
                            </xsl:when>

                            <!-- ===== About ===== -->
                            <xsl:when test="$page = 'about'">
                                <div class="about">
                                    <h1>About</h1>
                                    <hr/>
                                    <xsl:apply-templates select="$about/section"/>
                                </div>
                            </xsl:when>

                            <!-- ===== Atlas: the Site Atlas web output (atlas/atlas-map.html) in a frame, under the site's own
                                 header and navigation; a notice is shown over the page each time it is opened ===== -->
                            <xsl:when test="$page = 'atlas'">
                                <div class="atlas-page">
                                    <h1>Atlas</h1>
                                    <hr/>
                                    <div class="atlas-wrap"><iframe src="atlas-map.html" title="Map of sites"></iframe></div>
                                    <dialog id="atlas-notice" class="notice" aria-labelledby="atlas-notice-title">
                                        <div class="notice-body">
                                            <h2 id="atlas-notice-title">Disclaimer</h2>
                                            <p>The Atlas section is in perpetual development.</p>
                                            <button type="button" id="atlas-notice-ok">Continue</button>
                                        </div>
                                    </dialog>
                                    <script><xsl:text disable-output-escaping="yes">
(function () {
  var d = document.getElementById('atlas-notice');
  if (!d) return;
  function shut() { if (typeof d.close === 'function') d.close(); else d.removeAttribute('open'); }
  if (typeof d.showModal === 'function') d.showModal(); else d.setAttribute('open', '');
  document.getElementById('atlas-notice-ok').addEventListener('click', shut);
  d.addEventListener('click', function (e) { if (e.target === d) shut(); });   // a click outside the box
})();
</xsl:text></script>
                                </div>
                            </xsl:when>

                            <!-- ===== Home: chronology sidebar + overview ===== -->
                            <xsl:when test="$year = ''">
                                <div class="nav-grid">
                                    <xsl:call-template name="year-list"/>
                                    <div class="overview">
                                        <h1>Regnum Sinense</h1>
                                        <hr/>
                                        <p>A year-by-year reading of the sources, from <span lang="zh"><xsl:value-of select="/site/year[1]/@label"/></span> (<xsl:value-of select="/site/year[1]/@era"/>) onward. Each year lists its sources; each source page gives the Chinese text, an English translation, and notes on the terms, persons and places.</p>
                                        <p>The site accompanies the historical atlases and videomaps of <a href="https://www.youtube.com/@AtriumConcordiae">Atrium Concordiae</a>; see <a href="about.html">About</a>.</p>
                                        <xsl:if test="$newest">
                                            <p class="newest"><a class="button" href="{$newest/@href}">Newest page</a><span class="where"><xsl:value-of select="$newest/@era"/><xsl:text> · </xsl:text><span lang="zh"><xsl:value-of select="$newest/@label"/></span><xsl:if test="$newest/@en != ''"><xsl:text> · </xsl:text><xsl:value-of select="$newest/@en"/></xsl:if><xsl:if test="$newest/@source != ''"><xsl:text> · </xsl:text><xsl:value-of select="$newest/@source"/></xsl:if></span></p>
                                        </xsl:if>
                                        <p class="hint">Years in grey have no translated sources yet.</p>
                                        <p class="hint"><xsl:value-of select="count(/site/year)"/> years · <xsl:value-of select="count(/site/year/document)"/> source pages · <xsl:value-of select="count(/site/year/document/bracket)"/> brackets</p>
                                    </div>
                                </div>
                            </xsl:when>

                            <!-- ===== one year ===== -->
                            <xsl:otherwise>
                                <div class="nav-grid">
                                <xsl:call-template name="year-list"><xsl:with-param name="current" select="$year"/></xsl:call-template>
                                <div class="overview">
                                <h1><span lang="zh"><xsl:value-of select="$this-year/@label"/></span></h1>
                                <p class="era-line"><xsl:value-of select="$this-year/@era"/><xsl:if test="$this-year/@en != ''"> · <xsl:value-of select="$this-year/@en"/></xsl:if></p>
                                <hr/>
                                <div class="responsive-two-column-grid">
                                    <div>
                                        <h2>Sources</h2>
                                        <ul class="documents">
                                            <xsl:for-each select="$this-year/document">
                                                <xsl:variable name="built" select="tei:built(@dir)"/>
                                                <xsl:variable name="total" select="count(bracket)"/>
                                                <!-- brackets translated so far = numbered divs with content in the document's english.xml -->
                                                <xsl:variable name="eng-uri" select="resolve-uri(concat('../XML/', @dir, '/english.xml'), static-base-uri())"/>
                                                <xsl:variable name="done" select="if ($built and doc-available($eng-uri)) then count(doc($eng-uri)//tei:body/tei:div[@n][tei:p or tei:ab or tei:head]) else 0"/>
                                                <li>
                                                    <xsl:choose>
                                                        <xsl:when test="$built"><span class="src-label"><xsl:value-of select="@label"/></span></xsl:when>
                                                        <xsl:otherwise><span class="unbuilt"><xsl:value-of select="@label"/></span></xsl:otherwise>
                                                    </xsl:choose>
                                                    <xsl:choose>
                                                        <xsl:when test="$done &gt;= $total"/>
                                                        <xsl:when test="$done = 0"><xsl:text> </xsl:text><span class="count">not yet translated · <xsl:value-of select="$total"/><xsl:text> </xsl:text><xsl:value-of select="if ($total = 1) then 'bracket' else 'brackets'"/></span></xsl:when>
                                                        <xsl:otherwise><xsl:text> </xsl:text><span class="count"><xsl:value-of select="$done"/> of <xsl:value-of select="$total"/> brackets translated</span></xsl:otherwise>
                                                    </xsl:choose>
                                                    <!-- the brackets, as subcategories of the source; a link once that bracket is translated -->
                                                    <xsl:variable name="page" select="tokenize(@dir, '/')[last()]"/>
                                                    <xsl:variable name="eng" select="if ($built and doc-available($eng-uri)) then doc($eng-uri) else ()"/>
                                                    <ul class="brackets">
                                                        <xsl:for-each select="bracket">
                                                            <xsl:variable name="i" select="position()"/>
                                                            <xsl:variable name="translated" select="exists($eng//tei:body/tei:div[@n = string($i)][tei:p or tei:ab or tei:head])"/>
                                                            <li>
                                                                <span class="sect">§<xsl:value-of select="$i"/></span>
                                                                <xsl:text> </xsl:text>
                                                                <xsl:choose>
                                                                    <xsl:when test="$translated"><a href="{$page}/{$i}.html" lang="zh"><xsl:value-of select="normalize-space(.)"/></a></xsl:when>
                                                                    <xsl:otherwise><span class="unbuilt" lang="zh"><xsl:value-of select="normalize-space(.)"/></span></xsl:otherwise>
                                                                </xsl:choose>
                                                                <xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if>
                                                            </li>
                                                        </xsl:for-each>
                                                    </ul>
                                                </li>
                                            </xsl:for-each>
                                        </ul>
                                    </div>
                                    <div>
                                        <h2>Concurrent regnal years</h2>
                                        <ul class="concurrent">
                                            <xsl:for-each select="$this-year/concurrent">
                                                <li><span lang="zh"><xsl:value-of select="."/></span><xsl:if test="@en != ''"><span class="gloss"><xsl:value-of select="@en"/></span></xsl:if></li>
                                            </xsl:for-each>
                                        </ul>
                                    </div>
                                </div>
                                </div>
                                </div>
                            </xsl:otherwise>

                        </xsl:choose>
                    </div>
                </div>

                <div id="footer">
                    <div class="copyright">
                        <ul class="menu">
                            <li>&#169; <xsl:value-of select="$site-name"/>. All rights reserved</li>
                            <li>Page structure and stylesheet adapted from the <a href="https://parlamentos.pitt.edu/">Parlamentos</a> project (CC BY-NC-SA 4.0).</li>
                        </ul>
                    </div>
                </div>
            </body>
        </html>
    </xsl:template>

    <!-- ===== About page content (XML/about.xml) ===== -->
    <xsl:template match="section">
        <h2><xsl:apply-templates select="head/node()"/></h2>
        <xsl:apply-templates select="* except head"/>
    </xsl:template>
    <xsl:template match="p"><p><xsl:apply-templates/></p></xsl:template>
    <xsl:template match="ul"><ul class="{@class}"><xsl:apply-templates/></ul></xsl:template>
    <xsl:template match="li"><li><xsl:apply-templates/></li></xsl:template>
    <xsl:template match="a"><a href="{@href}"><xsl:apply-templates/></a></xsl:template>
    <xsl:template match="i"><i><xsl:apply-templates/></i></xsl:template>
    <xsl:template match="zh"><span lang="zh"><xsl:apply-templates/></span></xsl:template>

</xsl:stylesheet>
