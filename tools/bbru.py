"""bbru.py — инструменты русского перевода Legends 20.x на Rosetta.

Команды:
    python tools/bbru.py extract [--forzar]   извлечь корпус из upstream/legends-20.0.9
    python tools/bbru.py status               сводка по корпусу (dist/wip/drop)
    python tools/bbru.py build [--install]    собрать мод из корпуса и (опц.) поставить в data

Часть кода адаптирована из backmind/battle-brothers-es (лицензия MIT):
разбор блоков корпуса, конвертация verbatim-строк Squirrel, классификация пар
по контракту validateRule рантайма Rosetta 0.6.0.
"""
from __future__ import annotations

import argparse
import ast
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from dataclasses import dataclass
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
UPSTREAM = REPO / "upstream" / "legends-20.0.9"
LEGENDS_TAG = "20.0.9"
LEGENDS_COMMIT = "ded95c41c95601be0ac4882bf56460d392ce9140"
ROUTES = ("scripts", "mod_legends")
CORPUS = REPO / "corpus" / "mod_legends_ru.nut"
ROSETTA_PY = REPO / "vendor" / "rosetta" / "rosetta.py"
PACK = REPO / "pack"
BUILD = REPO / "build"
MOD_ID = "mod_legends"
AUTHOR = "Rage"
PACK_VERSION = "0.1.0"
GAME_DATA = Path(os.environ.get("BB_DATA", r"D:\SteamLibrary\steamapps\common\Battle Brothers\data"))

FECHA_FIJA = (1980, 1, 1, 0, 0, 0)
STR_RE = r'"(?:[^"\\]|\\.)*"'
FILE_RE = re.compile(r"^\s*// FILE: (.+)$")
CONTEXT_RE = re.compile(r"^\s*// context: (.+)$")
IGNORADO_RE = re.compile(r'^    // en = ("(?:[^"\\]|\\.)*")(.*)$')

# Допустимые типы захватов (subRes в vendor/rosetta/rosetta/core.nut, Rosetta 0.6.0)
SUBS = {"int", "val", "word", "str", "line", "tag", "img",
        "int_tag", "val_tag", "str_tag"}
EN_PLACE_RE = re.compile(r"^<\w+:\w+>$")
OUT_PLACE_RE = re.compile(r"^<\w+(?::\w+)?>$")
CAPTURE_RE = re.compile(r"<(\w+):(\w+)>")
ANY_PLACE_RE = re.compile(r"<[^>]*>")
HTML_TAG_RE = re.compile(r"^</?(?:br|b|i|u|p|em|strong|hr|(?:span|div)(?:\s[^<>]*)?)\s*/?>$", re.I)
RULE_KEY_RE = re.compile(r"^\s*(?:plural|split|use)\s*=", re.M)
MODE_PATTERN_RE = re.compile(r'^[ \t]*mode = "pattern"\n', re.M)
PLURAL_KEYS = ("n1", "n2", "n5")  # русский: forms = [1 2 5]


@dataclass
class Bloque:
    file: str
    inicio: int
    fin: int
    texto: str
    en: str | None
    ru: str | None
    contexto: str | None = None


def get_field(block: str, name: str):
    m = re.search(rf"^\s*{name}\s*=\s*({STR_RE})\s*$", block, re.M)
    return ast.literal_eval(m.group(1)) if m else None


def bloques(texto: str) -> list[Bloque]:
    """Пары корпуса с `// FILE:` и `// context:`.

    Формат вывода экстрактора: блок открывается строкой ровно "    {" и
    закрывается следующей "    }".
    """
    lineas = texto.split("\n")
    res, file, inicio, contexto = [], "?", None, None
    for i, linea in enumerate(lineas):
        if inicio is None:
            m = FILE_RE.match(linea)
            c = CONTEXT_RE.match(linea)
            if m:
                file, contexto = m.group(1).strip(), None
            elif c:
                contexto = c.group(1).strip()
            elif linea == "    {":
                inicio = i
        elif linea == "    }":
            t = "\n".join(lineas[inicio:i + 1])
            res.append(Bloque(file, inicio, i, t, get_field(t, "en"), get_field(t, "ru"), contexto))
            inicio, contexto = None, None
    return res


def literal(s: str) -> str:
    return '"%s"' % s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def has_key(block: str, name: str) -> bool:
    """True, если в блоке есть поле `name = ...` (а не просто слово в тексте)."""
    return bool(re.search(rf"^\s*{name}\s*=", block, re.M))


def is_rule_pair(block: str) -> bool:
    """True, если рантайм трактует пару как правило (parsePattern), а не литерал."""
    return bool(MODE_PATTERN_RE.search(block)) or bool(RULE_KEY_RE.search(block))


DEC_RE = re.compile(r'(?<!\\)((?:\\\\)*)\\x(22|7b|7d)')
_DEC = {"22": '\\"', "7b": "{", "7d": "}"}


def decode_hex_escapes(text: str) -> str:
    """\\x22, \\x7b, \\x7d из корпуса -> обычные символы в готовом файле."""
    return DEC_RE.sub(lambda m: m.group(1) + _DEC[m.group(2)], text)


def classify(block: str) -> str:
    """dist | wip | drop по контракту validatePair/validateRule Rosetta 0.6.0."""
    en = get_field(block, "en")
    rule = is_rule_pair(block)
    if has_key(block, "plural"):
        vals = [get_field(block, k) for k in PLURAL_KEYS]
        ru = ""
    else:
        vals = None
        ru = get_field(block, "ru")
    if en is None or (vals is None and not ru):
        return "drop"
    if has_key(block, "split") or has_key(block, "use"):
        return "dist"
    if not rule:
        # Литералы не идут через parsePattern: допустимы только html-теги.
        if ru is None:
            return "drop"
        ph = ANY_PLACE_RE.findall(en) + ANY_PLACE_RE.findall(ru)
        return "wip" if any(not HTML_TAG_RE.match(p) for p in ph) else "dist"
    # --- правило ---
    ph_en = ANY_PLACE_RE.findall(en)
    if not all(EN_PLACE_RE.match(p) for p in ph_en):
        return "wip"
    caps = CAPTURE_RE.findall(en)
    labels = {}
    for name, typ in caps:
        if name in labels:
            return "wip"  # Duplicate capture
        if typ not in SUBS:
            return "wip"  # Label type not supported
        labels[name] = typ
    if re.search(r"<\w+:str><\w+:str>", en):
        return "wip"  # Two :str next to each other not allowed
    if re.search(r"<\w+:val>%", en):
        return "wip"  # val уже съедает %, правило не сработает
    if has_key(block, "plural"):
        pl = get_field(block, "plural")
        if pl not in labels:
            return "wip"
        if any(v is None for v in vals):
            return "wip"  # нет одной из форм n1/n2/n5 -> throw при загрузке
        if any(v == "" for v in vals):
            return "drop"
        outputs = list(vals)
    else:
        outputs = [ru]
    for val in outputs:
        if val is None:
            return "wip"
        for p in ANY_PLACE_RE.findall(val):
            if not OUT_PLACE_RE.match(p):
                return "wip"
            label = p[1:-1].split(":")[0]
            if label not in labels:
                return "wip"  # Label ... is not in 'en'
    return "dist"


# --------------------------------------------------------------------------
# Извлечение корпуса
# --------------------------------------------------------------------------

def desverbatim(codigo: str) -> str:
    """Заменяет verbatim-строки Squirrel (@"...") на обычные строковые литералы.

    Экстрактор Rosetta 0.6.0 не умеет читать @"..." и теряет файл целиком
    (perk_strings.nut, runes_*.nut); код из backmind/battle-brothers-es.
    """
    out, i, n = [], 0, len(codigo)
    while i < n:
        c = codigo[i]
        if codigo.startswith("//", i) or codigo.startswith("#", i):
            fin = codigo.find("\n", i)
            fin = n if fin < 0 else fin
        elif codigo.startswith("/*", i):
            fin = codigo.find("*/", i + 2)
            fin = n if fin < 0 else fin + 2
        elif c in "\"'":
            fin = i + 1
            while fin < n and codigo[fin] != c:
                fin += 2 if codigo[fin] == "\\" else 1
            fin += 1
        elif codigo.startswith('@"', i):
            j, cuerpo = i + 2, []
            while j < n:
                if codigo[j] == '"':
                    if codigo.startswith('""', j):
                        cuerpo.append('"')
                        j += 2
                        continue
                    break
                cuerpo.append(codigo[j])
                j += 1
            texto = "".join(cuerpo).replace("\r\n", "\n")
            texto = (texto.replace("\\", "\\\\").replace('"', '\\"')
                     .replace("\n", "\\n").replace("\t", "\\t"))
            out.append('"%s"' % texto)
            i = j + 1
            continue
        else:
            fin = i + 1
        out.append(codigo[i:fin])
        i = fin
    return "".join(out)


def copia_extraible(origen: Path, destino: Path, rutas) -> int:
    """Копирует .nut из источника с конвертированными verbatim-строками."""
    n = 0
    for ruta in rutas:
        base = origen / ruta
        if not base.exists():
            sys.exit(f"нет каталога {base}")
        for f in base.rglob("*.nut"):
            dest = destino / f.relative_to(origen)
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(desverbatim(f.read_bytes().decode("utf-8")).encode("utf-8"))
            n += 1
    return n


def find_git() -> str | None:
    g = shutil.which("git")
    if g:
        return g
    cand = Path(r"C:\Users\Rage\AppData\Local\Programs\PortableGit\cmd\git.exe")
    return str(cand) if cand.exists() else None


def check_upstream():
    if not UPSTREAM.is_dir():
        sys.exit(f"нет {UPSTREAM}: сделай sparse-clone Legends {LEGENDS_TAG} (см. README)")
    git = find_git()
    if git:
        r = subprocess.run([git, "-C", str(UPSTREAM), "rev-parse", "HEAD"], capture_output=True, text=True)
        head = r.stdout.strip()
        if head != LEGENDS_COMMIT:
            sys.exit(f"upstream на коммите {head or '?'}, ожидается {LEGENDS_COMMIT} (тег {LEGENDS_TAG})")


def cmd_extract(args):
    check_upstream()
    if CORPUS.exists() and not args.forzar:
        hechos = [b for b in bloques(CORPUS.read_text(encoding="utf-8")) if b.ru]
        if hechos:
            sys.exit(f"{CORPUS.name}: уже есть {len(hechos)} переведённых пар; "
                     f"повторное извлечение их потеряет (--forzar, чтобы всё равно)")
    t0 = time.time()
    with tempfile.TemporaryDirectory(prefix="legends_src_") as tmp:
        tmp_p = Path(tmp)
        nfiles = copia_extraible(UPSTREAM, tmp_p, ROUTES)
        env = {**os.environ, "PYTHONUTF8": "1"}
        salida = subprocess.run(
            [sys.executable, str(ROSETTA_PY), ".", "-lru", "--context"],
            cwd=tmp, capture_output=True, env=env)
    stderr = salida.stderr.decode("utf-8", "replace")
    stdout = salida.stdout.decode("utf-8", "replace").replace("\r\n", "\n")
    BUILD.mkdir(parents=True, exist_ok=True)
    (BUILD / "extract.log").write_text(stderr, encoding="utf-8", newline="\n")
    fallos = [l for l in stderr.split("\n") if l.startswith("FAILED")]
    print(f"файлов .nut: {nfiles}; экстрактор код {salida.returncode}; {time.time() - t0:.1f} c")
    print(f"строк stderr: {len(stderr.splitlines())}, FAILED TO PARSE: {len(fallos)}")
    for l in fallos[:15]:
        print("  " + l[:160])
    if len(fallos) > 15:
        print(f"  ... ещё {len(fallos) - 15} (полностью: build/extract.log)")
    if salida.returncode not in (0, None):
        sys.exit(f"экстрактор завершился с кодом {salida.returncode}")

    # метаданные
    nuevo, n = re.subn(r'^    mod = \{id = "mod_[^"]*", version = "\.\.\."\}\s*$',
                       f'    mod = {{id = "{MOD_ID}", version = "{LEGENDS_TAG}"}}',
                       stdout, flags=re.M)
    if n != 1:
        sys.exit(f"не нашёл заголовок mod = ... в выводе экстрактора (n={n})")
    nuevo, n = re.subn(r'^    author = "\.\.\."$', f'    author = "{AUTHOR}"', nuevo, flags=re.M)
    if n != 1:
        sys.exit(f"не нашёл author = ... в выводе экстрактора (n={n})")
    if '    lang = "ru"' not in nuevo:
        sys.exit("в выводе экстрактора нет lang = \"ru\"")
    nuevo = nuevo.rstrip("\n") + "\n"
    CORPUS.parent.mkdir(parents=True, exist_ok=True)
    CORPUS.write_bytes(nuevo.encode("utf-8"))
    bs = bloques(nuevo)
    print(f"корпус: {CORPUS.relative_to(REPO)}; пар: {len(bs)}; "
          f"с контекстом: {sum(1 for b in bs if b.contexto)}; строк: {nuevo.count(chr(10))}")
    print(f"размер: {len(nuevo.encode('utf-8')) / 1024:.0f} КБ")


# --------------------------------------------------------------------------
# Сводка
# --------------------------------------------------------------------------

def load_corpus() -> list[Bloque]:
    if not CORPUS.exists():
        sys.exit(f"нет корпуса {CORPUS}; сначала extract")
    return bloques(CORPUS.read_text(encoding="utf-8"))


def corpus_stats(bs):
    buckets = {"dist": [], "wip": [], "drop": []}
    for b in bs:
        buckets[classify(b.texto)].append(b)
    return buckets


def cmd_status(args):
    texto = CORPUS.read_text(encoding="utf-8")
    bs = bloques(texto)
    buckets = corpus_stats(bs)
    total = len(bs)
    print(f"корпус: {total} пар  dist: {len(buckets['dist'])}  wip: {len(buckets['wip'])}  drop: {len(buckets['drop'])}")
    if args.files:
        from collections import Counter
        c = Counter(b.file for b in bs)
        for f, n in sorted(c.items(), key=lambda x: (-x[1], x[0])):
            print(f"{n:5d}  {f}")
    if args.wip:
        for b in buckets["wip"][:args.wip]:
            print("WIP:", (b.en or "")[:100], "|", b.file)


# --------------------------------------------------------------------------
# Сборка пака
# --------------------------------------------------------------------------

HEADER = (
    'if (!("Rosetta" in getroottable())) return;\n\n'
    'local rosetta = {\n'
    '    mod = {id = "%s", version = "%s"}\n'
    '    author = "%s"\n'
    '    lang = "ru"\n'
    '    min_rosetta = "0.6.0"\n'
    '}\n\n'
    'if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }\n'
    'else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) '
    '< ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;\n\n'
    'local pairs = [\n'
) % (MOD_ID, LEGENDS_TAG, AUTHOR)
FOOTER = "]\n::Rosetta.add(rosetta, pairs);\n"


def entrada_zip(arco: str, fecha=FECHA_FIJA) -> zipfile.ZipInfo:
    info = zipfile.ZipInfo(arco, date_time=fecha)
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = 0o644 << 16
    info.create_system = 3
    return info


def emit(path: Path, blocks: list[str]):
    path.parent.mkdir(parents=True, exist_ok=True)
    body = "\n".join("    " + decode_hex_escapes(b).strip().replace("\n", "\n    ") for b in blocks)
    path.write_text(HEADER + body + "\n" + FOOTER, encoding="utf-8", newline="\n")


def cmd_build(args):
    bs = load_corpus()
    buckets = corpus_stats(bs)
    print(f"всего: {len(bs)}  dist: {len(buckets['dist'])}  wip: {len(buckets['wip'])}  drop: {len(buckets['drop'])}")
    for b in buckets["wip"][:10]:
        print("  WIP:", (b.en or "")[:110], "|", b.file)
    rel_rosetta = Path("mod_legends_ru/rosetta_ru.nut")
    emit(BUILD / rel_rosetta, [b.texto for b in buckets["dist"]])
    # статические файлы пака
    estaticos = sorted(p.relative_to(PACK) for p in PACK.rglob("*") if p.is_file())
    for rel in estaticos:
        dest = BUILD / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(PACK / rel, dest)
    zip_path = BUILD / f"mod_legends_ru-{PACK_VERSION}.zip"
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in estaticos + [rel_rosetta]:
            z.writestr(entrada_zip(rel.as_posix()), (BUILD / rel).read_bytes())
    print(f"zip: {zip_path} ({zip_path.stat().st_size} байт)")
    with zipfile.ZipFile(zip_path) as z:
        for i in z.infolist():
            print(f"  {i.file_size:8d}  {i.filename}")
    if args.install:
        GAME_DATA.mkdir(parents=True, exist_ok=True)
        for old in GAME_DATA.glob("mod_legends_ru-*.zip"):
            old.unlink()
            print("удалён старый", old.name)
        dest = GAME_DATA / zip_path.name
        shutil.copyfile(zip_path, dest)
        print("установлен:", dest)


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    ap = argparse.ArgumentParser(prog="bbru.py", description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("extract", help="извлечь корпус из upstream/legends-20.0.9")
    p.add_argument("--forzar", action="store_true")
    p.set_defaults(func=cmd_extract)

    p = sub.add_parser("status", help="сводка по корпусу")
    p.add_argument("--files", action="store_true")
    p.add_argument("--wip", type=int, default=0)
    p.set_defaults(func=cmd_status)

    p = sub.add_parser("build", help="собрать мод (и поставить в data с --install)")
    p.add_argument("--install", action="store_true")
    p.set_defaults(func=cmd_build)

    args = ap.parse_args(argv)
    args.func(args)


if __name__ == "__main__":
    main()
