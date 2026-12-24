#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Сканер строк Legends: JS-словарь, Squirrel-покрытие и diff версий.

Команды:
    python tools/scan_strings.py js [--source PATH] [--out build/js_strings.tsv]
    python tools/scan_strings.py nut [--source PATH] [--corpus corpus/mod_legends_ru.nut]
                                     [--out build/nut_strings.tsv]
    python tools/scan_strings.py diff --old PATH --new PATH [--out build/source_diff.tsv]

PATH — каталог (например, upstream/legends-20.0.10) или zip-архив Legends.
Скрипт ничего не меняет в исходниках/корпусе; отчёт пишется в build/.
"""
from __future__ import annotations

import argparse
import collections
import pathlib
import re
import sys
import zipfile

REPO = pathlib.Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = REPO / "upstream" / "legends-20.0.10"
SCRIPT_EXT = {".nut", ".js"}


# --------------------------------------------------------------------------
# Разбор строковых литералов

def _is_ident_char(c: str) -> bool:
    return c.isalnum() or c in "_$"


def _decode_escapes(s: str) -> str:
    out = []
    i = 0
    n = len(s)
    simple = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "'": "'", "\\": "\\",
              "/": "/", "b": "\b", "f": "\f", "v": "\v", "0": "\0"}
    while i < n:
        c = s[i]
        if c == "\\" and i + 1 < n:
            e = s[i + 1]
            if e == "u" and i + 5 < n:
                try:
                    out.append(chr(int(s[i + 2:i + 6], 16)))
                    i += 6
                    continue
                except ValueError:
                    pass
            elif e == "x" and i + 3 < n:
                try:
                    out.append(chr(int(s[i + 2:i + 4], 16)))
                    i += 4
                    continue
                except ValueError:
                    pass
            elif e in simple:
                out.append(simple[e])
                i += 2
                continue
            elif e == "\n":
                i += 2
                continue
            out.append(e)
            i += 2
            continue
        out.append(c)
        i += 1
    return "".join(out)


def extract_strings(source: str, lang: str = "nut"):
    """Возвращает список (value, line, snippet) строковых литералов.

    Это не полный парсер языков, но аккуратно пропускает комментарии и
    корректно читает обычные/одинарные/шаблонные (JS) и verbatim (Squirrel)
    строки. Для поиска строк UI этого достаточно.
    """
    out = []
    i = 0
    n = len(source)
    line = 1
    line_start = 0

    def snippet_at(pos: int) -> str:
        a = source.rfind("\n", 0, pos) + 1
        b = source.find("\n", pos)
        if b < 0:
            b = n
        line_start_pos = a
        return source[line_start_pos:b].strip()[:240]

    prev_sig = ""
    while i < n:
        c = source[i]
        if c == "\n":
            line += 1
            i += 1
            continue
        if c in " \t\r":
            i += 1
            continue
        if c == "/" and i + 1 < n and source[i + 1] == "/":
            j = source.find("\n", i + 2)
            i = n if j < 0 else j
            continue
        if c == "/" and i + 1 < n and source[i + 1] == "*":
            j = source.find("*/", i + 2)
            if j < 0:
                break
            line += source.count("\n", i, j + 2)
            i = j + 2
            continue
        if lang == "js" and c == "/":
            # regexp literal or division: после операторов/открывающих скобок
            # это почти всегда regexp; пропускаем его, чтобы кавычки внутри не
            # ломали разбор.
            if prev_sig in "(=:[,!&|?{};+-*%<>~^\n" or prev_sig == "":
                j = i + 1
                in_class = False
                while j < n:
                    ch = source[j]
                    if ch == "\\":
                        j += 2
                        continue
                    if ch == "[":
                        in_class = True
                    elif ch == "]":
                        in_class = False
                    elif ch == "/" and not in_class:
                        j += 1
                        while j < n and source[j].isalpha():
                            j += 1
                        break
                    elif ch == "\n":
                        break
                    j += 1
                i = j
                prev_sig = "x"
                continue
        if lang == "nut" and c == "@" and i + 1 < n and source[i + 1] == '"':
            start_line = line
            j = i + 2
            buf = []
            while j < n:
                if source[j] == '"':
                    if j + 1 < n and source[j + 1] == '"':
                        buf.append('"')
                        j += 2
                        continue
                    break
                if source[j] == "\n":
                    line += 1
                buf.append(source[j])
                j += 1
            out.append((_decode_escapes("".join(buf)), start_line, snippet_at(i)))
            i = j + 1
            prev_sig = "x"
            continue
        if c in ('"', "'") or (lang == "js" and c == "`"):
            q = c
            start_line = line
            j = i + 1
            buf = []
            while j < n:
                ch = source[j]
                if ch == "\\":
                    if j + 1 < n:
                        buf.append(source[j:j + 2])
                        if source[j + 1] == "\n":
                            line += 1
                        j += 2
                        continue
                if ch == q:
                    break
                if ch == "\n":
                    line += 1
                    if q != "`":
                        break
                buf.append(ch)
                j += 1
            out.append((_decode_escapes("".join(buf)), start_line, snippet_at(i)))
            i = j + 1
            prev_sig = "x"
            continue
        prev_sig = c
        i += 1
    return out


# --------------------------------------------------------------------------
# Загрузка источников

def iter_sources(path: pathlib.Path, exts=SCRIPT_EXT):
    """Yield (relative_name, text) из zip или каталога."""
    if path.is_file() and path.suffix.lower() == ".zip":
        with zipfile.ZipFile(path) as z:
            for info in sorted(z.infolist(), key=lambda x: x.filename):
                n = info.filename
                if info.is_dir() or pathlib.PurePosixPath(n).suffix not in exts:
                    continue
                yield n, z.read(n).decode("utf-8", "replace")
    elif path.is_dir():
        for p in sorted(path.rglob("*")):
            if not p.is_file() or p.suffix not in exts:
                continue
            if ".git" in p.parts:
                continue
            yield str(p.relative_to(path)).replace("\\", "/"), p.read_text(encoding="utf-8", errors="replace")
    else:
        raise SystemExit(f"нет файла/каталога: {path}")


# --------------------------------------------------------------------------
# Фильтр кандидатов на UI-строку

_PATH_RE = re.compile(r"(?:^|[\s'\"(\[])(?:gfx|sounds|scripts|ui|data)/|\.(?:png|jpg|jpeg|ogg|wav|css|nut|js)\b", re.I)
_CSS_RE = re.compile(r"^\s*(?:[.#]?[A-Za-z][\w-]*\s*[,{}]|\d+(?:\.\d+)?(?:px|rem|em|%|s)\b|"
                     r"(?:display|position|font|height|width|max-|min-|left|right|top|bottom|color|background|"
                     r"margin|padding|opacity|border|flex|align|justify|overflow|visibility|z-index|cursor|"
                     r"line-height|letter-spacing|white-space|transition|transform|pointer-events)\s*:)", re.I)
_DEBUG_SNIPPET_RE = re.compile(r"(?:console\.(?:log|error|warn)|logDebug|logInfo|logWarning|logError|print\()", re.I)
_IDENT_RE = re.compile(r"^[A-Za-z_$][A-Za-z0-9_$]*$")


def is_candidate(text: str) -> bool:
    s = text.strip()
    if len(s) < 2 or s == "use strict":
        return False
    if not any(ch.isalpha() for ch in s):
        return False
    if _PATH_RE.search(s) or _CSS_RE.search(s):
        return False
    if "<div" in s.lower() or "</" in s.lower():
        # HTML-кусок — не подпись, но текст внутри тегов проверим отдельно;
        # для словаря JS обычно переводятся именно короткие подписи.
        return False
    # Слишком похоже на технический идентификатор/CSS-класс:
    if not any(ch.isspace() for ch in s):
        if not re.match(r"^[A-Z][A-Za-z0-9'’\-]*[.!?:]?$", s):
            return False
    # Отсекаем одиночные CSS-классы/пути/константы.
    if re.match(r"^[a-z0-9]+(?:[-_][a-z0-9]+)+$", s):
        return False
    if re.match(r"^[a-z]+[A-Z].*$", s) and not any(ch.isspace() for ch in s):
        return False
    return True


def api_hint(snippet: str, lang: str) -> str:
    patterns = [
        r"\.html\(", r"\.text\(", r"\.append\(", r"createTextButton\(",
        r"createTabTextButton\(", r"changeButtonText\(", r"createDialog\(",
        r"createPopupDialog\(", r"showMessage\(", r"bindTooltip\(",
        r"addPopupDialog(?:Button|Content)\(", r"\.html\(", r"\.changeProgressbarLabel\(",
        r"::format\(", r"::Legends\.tooltip\(", r"buildTextFromTemplate\(",
        r"createScreens", r"m\.Description", r"m\.Name", r"\.Text\s*=",
    ]
    for p in patterns:
        if re.search(p, snippet):
            return p.replace("\\", "").replace("(", "").replace("::", "")[:36]
    return ""


# --------------------------------------------------------------------------
# Словарь JS-переводов из нашего пака

def pack_dictionary_keys():
    keys = set()
    for path in sorted((REPO / "pack").rglob("*.js")):
        text = path.read_text(encoding="utf-8", errors="replace")
        for m in re.finditer(r"""(["'])((?:\\.|(?!\1).){1,400}?)\1\s*:\s*(["'])(?:\\.|(?!\3).){1,600}?\3""",
                              text, re.S):
            keys.add(m.group(2).replace("\\'", "'").replace('\\"', '"'))
    return keys


# --------------------------------------------------------------------------
# Squirrel-корпус Rosetta

def corpus_data(path: pathlib.Path):
    import ast
    if not path.exists():
        return set(), ""
    text = path.read_text(encoding="utf-8", errors="replace")
    ens = set()
    for m in re.finditer(r"""^\s*(?:en\s*=\s*|\/\/ en = )(?P<q>"(?:[^"\\]|\\.)*")""", text, re.M):
        try:
            ens.add(ast.literal_eval(m.group("q")))
        except Exception:
            pass
    return ens, text


def norm_placeholders(s: str) -> str:
    s = re.sub(r"<[^>]*>", "<*>", s)
    s = s.replace("%s", "<*>")
    return s


# --------------------------------------------------------------------------
# Команды

def cmd_js(args):
    source = pathlib.Path(args.source)
    known = pack_dictionary_keys()
    corpus_ens, _ = corpus_data(REPO / "corpus" / "mod_legends_ru.nut")
    rows = []
    stats = collections.Counter()
    for rel, text in iter_sources(source, {".js"}):
        for value, line, snippet in extract_strings(text, "js"):
            s = value.strip()
            if not is_candidate(s):
                continue
            if _DEBUG_SNIPPET_RE.search(snippet):
                stats["debug"] += 1
                continue
            status = "candidate"
            if s in known:
                status = "dict"
            elif s in corpus_ens:
                status = "corpus"
            stats[status] += 1
            if args.all or status == "candidate":
                rows.append((status, rel, str(line), api_hint(snippet, "js"), s, snippet))
    out = pathlib.Path(args.out) if args.out else REPO / "build" / "js_strings.tsv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", encoding="utf-8", newline="\n") as f:
        f.write("status\tfile\tline\tapi\tstring\tsnippet\n")
        for r in rows:
            f.write("\t".join(x.replace("\t", " ").replace("\n", " ") for x in r) + "\n")
    print(f"JS: файлов обработано; кандидатов: {stats['candidate']}, уже в словаре: {stats['dict']}, "
          f"в корпусе: {stats['corpus']}, отладочных: {stats['debug']}")
    print(f"отчёт: {out.relative_to(REPO) if out.is_relative_to(REPO) else out} ({len(rows)} строк)")
    return 0


def cmd_nut(args):
    source = pathlib.Path(args.source)
    corpus_path = pathlib.Path(args.corpus) if args.corpus else REPO / "corpus" / "mod_legends_ru.nut"
    ens, corpus_text = corpus_data(corpus_path)
    ens_stripped = {e.strip() for e in ens}
    corpus_blob = "\n".join(ens) + "\n" + corpus_text
    corpus_norm_blob = norm_placeholders(corpus_blob)
    rows = []
    stats = collections.Counter()
    for rel, text in iter_sources(source, {".nut"}):
        for value, line, snippet in extract_strings(text, "nut"):
            raw_s = value
            s = value.strip()
            if not is_candidate(s):
                continue
            if _DEBUG_SNIPPET_RE.search(snippet):
                stats["debug"] += 1
                continue
            if raw_s in ens or s in ens_stripped:
                status = "corpus"
            elif len(s) >= 6 and s in corpus_blob:
                status = "corpus_part"
            elif len(s) >= 6 and norm_placeholders(s) in corpus_norm_blob:
                status = "corpus_norm"
            else:
                status = "missing"
            stats[status] += 1
            if args.all or status == "missing":
                rows.append((status, rel, str(line), api_hint(snippet, "nut"), s, snippet))
    out = pathlib.Path(args.out) if args.out else REPO / "build" / "nut_strings.tsv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", encoding="utf-8", newline="\n") as f:
        f.write("status\tfile\tline\tapi\tstring\tsnippet\n")
        for r in rows:
            f.write("\t".join(x.replace("\t", " ").replace("\n", " ") for x in r) + "\n")
    print(f"NUT: в корпусе: {stats['corpus']}, найдено частью строки: {stats['corpus_part']}, "
          f"по шаблону: {stats['corpus_norm']}, не найдено: {stats['missing']}, отладочных: {stats['debug']}")
    print(f"отчёт: {out.relative_to(REPO) if out.is_relative_to(REPO) else out} ({len(rows)} строк)")
    return 0


def _load_tree(path: pathlib.Path):
    return {rel: text for rel, text in iter_sources(path, SCRIPT_EXT)}


def cmd_diff(args):
    old = _load_tree(pathlib.Path(args.old))
    new = _load_tree(pathlib.Path(args.new))

    def extract_map(text, rel):
        lang = "js" if rel.endswith(".js") else "nut"
        d = {}
        for value, line, snippet in extract_strings(text, lang):
            # сохраняем все непустые литералы, включая пути/ID: diff должен
            # ловить и строки, которые экстрактор Rosetta мог пропустить.
            if value == "":
                continue
            d[(value,)] = d.get((value,), []) + [(line, snippet)]
        return d

    rows = []
    changed = 0
    for rel in sorted(set(old) | set(new)):
        a = old.get(rel)
        b = new.get(rel)
        if a is not None and b is not None and a.replace("\r\n", "\n") == b.replace("\r\n", "\n"):
            continue
        changed += 1
        ma = extract_map(a or "", rel)
        mb = extract_map(b or "", rel)
        for (s,), locs in mb.items():
            if (s,) not in ma:
                line, snippet = locs[0]
                rows.append(("added", rel, str(line), "yes" if is_candidate(s) else "no", s, snippet))
        for (s,), locs in ma.items():
            if (s,) not in mb:
                line, snippet = locs[0]
                rows.append(("removed", rel, str(line), "yes" if is_candidate(s) else "no", s, snippet))
    out = pathlib.Path(args.out) if args.out else REPO / "build" / "source_diff.tsv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", encoding="utf-8", newline="\n") as f:
        f.write("change\tfile\tline\tui_candidate\tstring\tsnippet\n")
        for r in rows:
            f.write("\t".join(x.replace("\t", " ").replace("\n", " ") for x in r) + "\n")
    print(f"DIFF: изменённых файлов: {changed}; добавлено/удалено литералов: {len(rows)}")
    print(f"отчёт: {out.relative_to(REPO) if out.is_relative_to(REPO) else out}")
    return 0


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    ap = argparse.ArgumentParser(prog="scan_strings.py",
                                 description="Сканер строковых литералов Legends (JS/NUT/diff).")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("js", help="найти UI-кандидаты в JS-файлах Legends")
    p.add_argument("--source", default=str(DEFAULT_SOURCE), help="zip или каталог Legends")
    p.add_argument("--out", default=None, help="TSV-отчёт (по умолчанию build/js_strings.tsv)")
    p.add_argument("--all", action="store_true", help="выводить также уже известные строки")
    p.set_defaults(func=cmd_js)

    p = sub.add_parser("nut", help="сверить Squirrel-литералы с корпусом Rosetta")
    p.add_argument("--source", default=str(DEFAULT_SOURCE), help="zip или каталог Legends")
    p.add_argument("--corpus", default=str(REPO / "corpus" / "mod_legends_ru.nut"))
    p.add_argument("--out", default=None, help="TSV-отчёт (по умолчанию build/nut_strings.tsv)")
    p.add_argument("--all", action="store_true", help="выводить все статусы, не только missing")
    p.set_defaults(func=cmd_nut)

    p = sub.add_parser("diff", help="разница строковых литералов между двумя версиями Legends")
    p.add_argument("--old", required=True, help="старый zip/каталог Legends")
    p.add_argument("--new", required=True, help="новый zip/каталог Legends")
    p.add_argument("--out", default=None, help="TSV-отчёт (по умолчанию build/source_diff.tsv)")
    p.set_defaults(func=cmd_diff)

    args = ap.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
