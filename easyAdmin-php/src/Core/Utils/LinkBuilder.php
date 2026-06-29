<?php

namespace App\Core\Utils;

class LinkBuilder
{
    /**
     * Rimuove caratteri invisibili Unicode più comuni (come in ASP).
     */
    public static function remove_invisible_chars(string $s): string
    {
        // zero-width + bidi + BOM ecc.
        $invis = [
            "\u{200B}",
            "\u{200C}",
            "\u{200D}",
            "\u{200E}",
            "\u{200F}",
            "\u{FEFF}",
            "\u{202C}",
            "\u{202D}",
            "\u{202E}",
        ];
        return str_replace($invis, '', $s);
    }

    /**
     * Rimuove tag HTML (equivalente concettuale di RemoveHtmlTag()).
     * Se hai già la tua implementazione, usa quella.
     */
    public static function remove_html_tag(string $s): string
    {
        return trim(strip_tags($s));
    }

    /**
     * Normalizza trattini multipli e bordi.
     */
    public static function normalize_dashes(string $s): string
    {
        $s = preg_replace('/-+/', '-', $s) ?? $s;
        $s = trim($s, '-');
        return $s;
    }

    /**
     * Clean “per slug”: produce solo [a-z0-9-], separatore '-'.
     * Non usa logiche da URL-encoding (%20, %), perché dovrebbe ricevere testo.
     */
    public static function clean_string_dash(string $s): string
    {
        $s = remove_html_tag($s);
        $s = remove_invisible_chars($s);
        $s = trim($s);
        if ($s === '') return '';

        // minuscolo (UTF-8 safe)
        $s = mb_strtolower($s, 'UTF-8');

        // sostituzioni “dirette” (coerenti con ASP)
        $repl = [
            "´" => "",
            "'" => "",
            '"' => "",
            "”" => "",
            "“" => "",
            "&#8220;" => "",
            "&#8221;" => "",
            "&#8217;" => "",
            "#" => "",
            "&" => " e ",   // spazi per evitare parole appiccicate
            "«" => "",
            "»" => "",
            "/" => "-",
            "€" => " euro ",
            "–" => "-",     // trattino lungo -> trattino
            "ï؟½" => "",
            "¡" => "",
            // accenti/lettere
            "à" => "a",
            "è" => "e",
            "é" => "e",
            "ì" => "i",
            "í" => "i",
            "ù" => "u",
            "ú" => "u",
            "ü" => "ue",
            "û" => "u",
            "ò" => "o",
            "ó" => "o",
            "ñ" => "n",
            "â" => "a",
            "ä" => "ae",
            "ö" => "oe",
            "ß" => "ss",
            "ç" => "c",
            "ć" => "c",
            "Ö" => "o",
            "É" => "e",
        ];
        $s = strtr($s, $repl);

        // elimina alcuni simboli decorativi
        $s = preg_replace('/[®™©⌀ø]/u', '', $s) ?? $s;

        // punteggiatura/spazi/controllo -> '-'
        $s = preg_replace('/[+\@\\\\|;:!?*"°<>\'’“”\x00-\x1F\x7F\s,\.]+/u', '-', $s) ?? $s;

        // qualsiasi carattere non alfanumerico/dash -> '-'
        $s = preg_replace('/[^a-z0-9-]+/u', '-', $s) ?? $s;

        // consolidamento + trim
        $s = normalize_dashes($s);

        return $s;
    }

    /**
     * CreaSlug: rimuove (...) + clean_string_dash + limite lunghezza (default 50).
     */
    public static function crea_slug(string $text, int $maxLen = 50): string
    {
        $t = trim($text);
        if ($t === '') return '';

        $t = remove_invisible_chars($t);

        // rimuovi contenuti tra parentesi tonde
        $t = preg_replace('/\([^()]*\)/u', '', $t) ?? $t;

        $slug = clean_string_dash($t);
        if ($slug === '') return '';

        if ($maxLen > 0 && strlen($slug) > $maxLen) {
            $slug = substr($slug, 0, $maxLen);
            $slug = rtrim($slug, '-'); // evita dash finale dopo taglio
        }

        return $slug;
    }

    /**
     * CreaLink: usa la stessa pipeline di slug e limita a N "parole" (token separati da '-').
     * Di default 8 come nel tuo ASP.
     */
    public static function crea_link(string $text, string $fallbackTitoloPagina = '', int $maxWords = 8): string
    {
        $t = trim($text);
        if ($t === '') $t = trim($fallbackTitoloPagina);
        if ($t === '') return '';

        $s = clean_string_dash($t);
        if ($s === '') return '';

        if ($maxWords <= 0) return $s;

        $parts = array_values(array_filter(explode('-', $s), fn($x) => $x !== ''));
        $parts = array_slice($parts, 0, $maxWords);
        return implode('-', $parts);
    }


    public static function creaLinkShort(string $text, string $TitoloPagina): string
    {
        $maxWords = 8;
        $t = trim($text);
        if ($t === '') $t = $TitoloPagina;

        $t = str_replace('-', ' ', $t);
        $parts = array_values(array_filter(explode(' ', $t), fn($x) => trim($x) !== ''));
        $parts = array_slice($parts, 0, $maxWords + 1);

        $out = implode('-', $parts);
        $out = cleanstring($out);
        $out = str_replace('.', '', $out);
        return normalize_dashes($out);
    }

    // !!!!!!!!!!!!! INTEGRARE !!!!!!!!!!!!!

    // Assumo che queste variabili/config arrivino dal tuo init:
    // $CDSN, $ModHttpsAttivo, $ModURLRewrite, $ModMultilingua, $LangMax, ecc.
    // e che tu abbia funzioni equivalenti: l($n), fixNumInt($v,$def), creaSlug($s), cleanstring($s), crealink($s)

    public static function link_is_absolute(string $url): bool
    {
        $u = strtolower(trim($url));
        return str_starts_with($u, 'http');
    }

    public static function link_domain(string $CDSN): string
    {
        $parts = explode('.', $CDSN);
        return (count($parts) > 2 || count($parts) === 2) ? $CDSN : ('www.' . $CDSN);
    }

    public static function link_scheme(bool $ModHttpsAttivo): string
    {
        return $ModHttpsAttivo ? 'https' : 'http';
    }

    public static function link_base_url(string $CDSN, bool $ModHttpsAttivo): string
    {
        return link_scheme($ModHttpsAttivo) . '://' . link_domain($CDSN);
    }

    public static function creaLinkCompleto(string $strLocalURL, string $CDSN, bool $ModHttpsAttivo): string
    {
        $u = trim($strLocalURL);
        if ($u === '') return '';
        if (link_is_absolute($u)) return $u;
        if ($u[0] !== '/') $u = '/' . $u;
        return link_base_url($CDSN, $ModHttpsAttivo) . $u;
    }

    public static function link_use_lang(bool $ModMultilingua, int $LangMax): bool
    {
        return $ModMultilingua && $LangMax > 1;
    }

    public static function link_lang_prefix(int $nLang, bool $ModURLRewrite, bool $ModMultilingua, int $LangMax): string
    {
        return ($ModURLRewrite && link_use_lang($ModMultilingua, $LangMax)) ? '/' . l($nLang) : '';
    }

    public static function normalize_slug_part(string $s): string
    {
        $x = trim($s);
        if ($x === '') return '';
        $x = strtolower($x);
        $x = cleanstring(self::crealink($x));
        while (str_contains($x, '--')) $x = str_replace('--', '-', $x);
        return $x;
    }

    public static function build_rewrite_index(string $prefix, string $baseFolder, string $tail): string
    {
        $p = $prefix !== '' ? $prefix : '';
        return strtolower($p . '/' . strtolower($baseFolder) . '/' . $tail);
    }

    public static function creaLinkHome(int $nLang, bool $ModURLRewrite, bool $ModMultilingua, int $LangMax): string
    {
        if ($ModURLRewrite) {
            return link_use_lang($ModMultilingua, $LangMax) ? '/' . l($nLang) . '/index.html' : '/index.html';
        }
        return link_use_lang($ModMultilingua, $LangMax) ? '/index.asp?lang=' . fixNumInt($nLang, 1) : '/index.asp';
    }

    public static function creaLinkStoreIndex(int $nLang, bool $ModURLRewrite, bool $ModMultilingua, int $LangMax, string $EtiStoreUrl): string
    {
        if ($ModURLRewrite) {
            return link_lang_prefix($nLang, $ModURLRewrite, $ModMultilingua, $LangMax) . '/' . strtolower($EtiStoreUrl);
        }
        $u = '/easyStore/index.asp';
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '?lang=' . fixNumInt($nLang, 1);
        return $u;
    }

    public static function creaLinkEventsIndex(int $nLang, bool $ModURLRewrite, bool $ModMultilingua, int $LangMax, string $etiEventiUrl): string
    {
        if ($ModURLRewrite) {
            return link_lang_prefix($nLang, $ModURLRewrite, $ModMultilingua, $LangMax) . '/' . strtolower($etiEventiUrl) . '/index.html';
        }
        $u = '/easyEvents/index.asp';
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '?lang=' . fixNumInt($nLang, 1);
        return $u;
    }

    public static function creaLinkGalleryIndex(int $nLang, bool $ModURLRewrite, bool $ModMultilingua, int $LangMax, int $egTipo, string $etiGalleryUrl, string $etiVideo): string
    {
        $etiIndex = ($egTipo === 0) ? $etiGalleryUrl : $etiVideo;

        if ($ModURLRewrite) {
            return link_use_lang($ModMultilingua, $LangMax)
                ? '/' . l($nLang) . '/' . $etiIndex . '/index.html'
                : '/' . $etiIndex . '/index.html';
        }

        $u = '/easyGallery/index.asp';
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '?lang=' . fixNumInt($nLang, 1);
        return $u;
    }

    public static function creaLinkNews(string $tit, int $nID, int $nLang, bool $ModURLRewrite, string $etiNewsUrl, int $pagNewsHome, int $currentLang): string
    {
        $id = fixNumInt($nID, 0);
        if ($id === $pagNewsHome) return '';

        if ($ModURLRewrite && trim($tit) !== '') {
            $slug = creaSlug($tit);
            return strtolower('/' . l($nLang) . '/' . $etiNewsUrl . '-' . $id . '/' . $slug);
        }

        $u = '/easyPages/Page.asp?PageID=' . $id;
        if ($currentLang !== $nLang) $u .= '&amp;lang=' . fixNumInt($nLang, 1);
        return strtolower($u);
    }

    public static function creaLinkEventi(string $tit, int $nID, int $nLang, bool $ModURLRewrite, string $etiEventiUrl, string $TitoloPagina, bool $ModMultilingua, int $LangMax): string
    {
        $id = fixNumInt($nID, 0);
        if (trim($tit) === '') $tit = $TitoloPagina;

        if ($ModURLRewrite && trim($tit) !== '') {
            $slug = creaSlug($tit);
            return strtolower('/' . l($nLang) . '/' . $etiEventiUrl . '-' . $id . '/' . $slug);
        }

        $u = '/easyEvents/EventiLeggi.asp?EventiID=' . $id;
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '&amp;lang=' . fixNumInt($nLang, 1);
        return $u;
    }

    public static function creaLinkCategoria(
        int $nModuloID,
        string $settore,
        string $categoria,
        string $subcat,
        string $cod,
        int $nLang,
        int $nPg,
        bool $ModURLRewrite,
        bool $ModMultilingua,
        int $LangMax,
        string $etiNewsUrl,
        string $etiStoreUrl,
        string $etiGallery,
        string $etiEventiUrl
    ): string {
        $map = [
            1 => ['/easyPages',  $etiNewsUrl],
            2 => ['/easyStore',  $etiStoreUrl],
            4 => ['/easyGallery', $etiGallery],
            6 => ['/easyEvents', $etiEventiUrl],
        ];
        [$percModulo, $etiURLbase] = $map[$nModuloID] ?? ['', ''];

        $codx = trim($cod);
        $pg = fixNumInt($nPg, 1);

        if ($ModURLRewrite && $codx !== '' && $etiURLbase !== '') {
            $s1 = normalize_slug_part($settore);
            $s2 = normalize_slug_part($categoria);
            $s3 = normalize_slug_part($subcat);

            $part = '';
            if ($s1 !== '') $part = $s1;
            if ($s2 !== '' && $s2 !== $s1) $part .= ($part !== '' ? '-' : '') . $s2;
            if ($s3 !== '' && $s3 !== $s2) $part .= ($part !== '' ? '-' : '') . $s3;
            if ($part === '') $part = 'cat';

            $tail = $part . '/' . strtoupper($codx) . '-' . $pg . '/index.html';
            return build_rewrite_index(
                link_lang_prefix($nLang, $ModURLRewrite, $ModMultilingua, $LangMax),
                $etiURLbase,
                $tail
            );
        }

        // non rewrite
        $u = $percModulo . '/index.asp';
        $qs = [];
        if ($codx !== '') $qs['CategoriaCOD'] = $codx;
        if ($pg > 1) $qs['pg'] = (string)$pg;
        if (link_use_lang($ModMultilingua, $LangMax)) $qs['lang'] = (string)fixNumInt($nLang, 1);

        if ($qs) {
            // NB: se questo URL va in HTML, usa &amp; a render-time; qui teniamo & normale
            $u .= '?' . http_build_query($qs);
        }
        return $u;
    }


    public static function creaLinkVarianti(
        string $strNome,
        int $nID,
        int $nPg,
        int $nLang,
        bool $ModURLRewrite,
        bool $ModMultilingua,
        int $LangMax,
        string $EtiVarianti
    ): string {
        $id = fixNumInt($nID, 0);
        $pg = fixNumInt($nPg, 1);

        if ($ModURLRewrite) {
            $nm = normalize_slug_part($strNome);
            if ($nm === '') $nm = 'variante';
            $base = link_lang_prefix($nLang, $ModURLRewrite, $ModMultilingua, $LangMax) . '/' . strtolower($EtiVarianti) . '/' . $nm;
            return strtolower($base) . '/' . $id . '-' . $pg . '/index.html';
        }

        $u = '/easyStore/index.asp?VariantiID=' . $id;
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '&lang=' . fixNumInt($nLang, 1);
        return $u;
    }

    public static function creaLinkStore(
        string $cat,
        string $cod,
        int $pag,
        string $tit,
        int $id,
        int $lng,
        bool $ModURLRewrite,
        string $etiStoreUrl,
        int $lang,
        int $ModLingue,
        int $LangPred
    ): string {
        $sid = fixNumInt($id, 0);
        $pg = fixNumInt($pag, 1);
        $langx = fixNumInt($lng, $lang);

        if ($ModURLRewrite) {
            $strCategoria = creaSlug($cat);
            $strTitolo = creaSlug($tit);
            return strtolower('/' . l($langx) . '/' . $etiStoreUrl . '-' . $sid . '/' . $strCategoria . '/' . $strTitolo);
        }

        $u = '/easyStore/SchedeVedi.asp?SchedaID=' . $sid;
        if ($ModLingue > 1 && $langx !== $LangPred) $u .= '&lang=' . $langx;
        return $u;
    }

    public static function creaLinkGallery(
        string $strNomeCategoriaFull,
        int $nID,
        int $nLng,
        bool $ModURLRewrite,
        bool $ModMultilingua,
        int $LangMax,
        string $etiGalleryUrl
    ): string {
        $gid = fixNumInt($nID, 0);

        if ($ModURLRewrite) {
            $cat = creaSlug($strNomeCategoriaFull);
            return strtolower('/' . l($nLng) . '/' . $etiGalleryUrl . '/' . $cat . '/' . $gid);
        }

        $u = '/easyGallery/PhotoGallery.asp?GalleryID=' . $gid;
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '&lang=' . fixNumInt($nLng, 1);
        return $u;
    }

    public static function creaLinkPortal(
        string $tit,
        int $nID,
        int $nLang,
        bool $ModURLRewrite,
        string $TitoloPagina,
        int $lang
    ): string {
        $id = fixNumInt($nID, 0);
        $t = trim($tit);
        if ($t === '') $t = $TitoloPagina;

        if ($ModURLRewrite && $t !== '') {
            $slug = creaSlug($t);
            $u = '/' . l($nLang) . '/portal-' . $id . '/' . $slug;
            $u = normalize_dashes($u);
            $u = str_replace('-.', '.', $u);
            return strtolower($u);
        }

        $u = '/easyPortal/Scheda.asp?PortaleID=' . $id;
        if ($lang !== $nLang) $u .= '&lang=' . fixNumInt($nLang, 1);
        return strtolower($u);
    }

    public static function creaLinkVideo(
        string $tit,
        int $nID,
        int $nLang,
        bool $ModURLRewrite,
        int $lang
    ): string {
        $id = fixNumInt($nID, 0);

        if ($ModURLRewrite && trim($tit) !== '') {
            if (str_contains($tit, '?')) {
                [$a, $b] = explode('?', $tit, 2);
                $strTitolo = creaSlug($a) . '?' . $b;
            } else {
                $strTitolo = creaSlug($tit);
            }
            return strtolower('/' . l($nLang) . '/video-' . $id . '/' . $strTitolo);
        }

        $u = '/easyPages/VideoDetails.asp?PageID=' . $id;
        if ($lang !== $nLang) $u .= '&lang=' . fixNumInt($nLang, 1);
        return strtolower($u);
    }

    public static function creaLinkSezione(
        string $tit,
        int $nSezioneAttiva,
        int $nLang,
        int $nPg,
        bool $ModURLRewrite,
        bool $ModMultilingua,
        int $LangMax,
        string $LAreaClienti,
        string $LAreaRis,
        string $TitoloPagina
    ): string {
        $pg = fixNumInt($nPg, 1);
        $t = trim($tit);
        if ($t === '') $t = LabelMenu($nSezioneAttiva); // se in PHP ce l’hai, altrimenti passa già il titolo

        $slug = creaSlug($t);

        if ($nSezioneAttiva === 99) {
            if ($ModURLRewrite) {
                $u = '/' . l($nLang) . '/' . creaLinkShort($LAreaClienti, $TitoloPagina) . '/' . creaLinkShort($LAreaRis, $TitoloPagina);
            } else {
                $u = '/easyPages/index.asp?ris=1';
                if (link_use_lang($ModMultilingua, $LangMax)) $u .= '&lang=' . fixNumInt($nLang, 1);
            }
            return strtolower($u);
        }

        if ($ModURLRewrite) {
            return strtolower('/' . l($nLang) . '/sez-' . fixNumInt($nSezioneAttiva, 0) . '/' . $pg . '/' . $slug);
        }

        $u = '/easyPages/index.asp?sez=' . fixNumInt($nSezioneAttiva, 0);
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '&lang=' . fixNumInt($nLang, 1);
        if ($pg > 1) $u .= '&pg=' . $pg;
        return strtolower($u);
    }

    public static function creaLinkCommenti(string $cat, string $cod, int $pag, string $tit, int $id, int $lng): string
    {
        $strCategoria = creaSlug($cat);
        $strTitolo = creaSlug($tit);
        return strtolower('/commenti/' . $strCategoria . '/' . $cod . '-' . fixNumInt($pag, 1) . '/' . fixNumInt($id, 0) . '/' . fixNumInt($lng, 1) . '/' . $strTitolo);
    }

    public static function creaLinkCommerceIndex(int $nLang, bool $ModURLRewrite, string $etiCartUrl, bool $ModMultilingua, int $LangMax): string
    {
        if ($ModURLRewrite) {
            return '/' . l($nLang) . '/' . strtolower($etiCartUrl) . '/index.html';
        }
        $u = '/easyCommerce/index.asp';
        if (link_use_lang($ModMultilingua, $LangMax)) $u .= '?lang=' . fixNumInt($nLang, 1);
        return $u;
    }
}
