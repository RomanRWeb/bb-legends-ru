# Legends на русском

Русская локализация мода **Legends 20.0.10** для **Battle Brothers 1.5.2.3**.
Перевод работает через фреймворк [Rosetta](https://github.com/Suor/battle-brothers-rosetta) 0.6.0:
тексты перехватываются в рантайме, файлы Legends не патчатся.

**Версия пака:** `0.1.1`

## Что внутри

- корпус Rosetta: **20 796 пар** `en → ru` и **937 внутренних** идентификаторов/строк;
- глоссарий из **1426 терминов** (`glossary/glossary.tsv`);
- Squirrel-хуки для строк, которые Legends собирает в рантайме (тултипы, экраны событий,
  лагерь, город, диалоги, фракции, профессии, слоёная броня);
- JS-слой для интерфейса Legends и MSU: заголовки/кнопки, поздние экраны, подсказки.

## Требования

- Battle Brothers 1.5.2.3 (Steam, со всеми DLC, как требует Legends);
- установленные моды в `Battle Brothers/data`:
  - `mod_hooks-21.1.zip` (Modding Script Hooks);
  - `mod_modern_hooks-0.7.0.zip`;
  - `mod_msu-1.9.0.zip`;
  - `mod_stdlib-2.7.zip`;
  - `mod_rosetta-0.6.0.zip`;
  - `mod_legends-20.0.10.zip`;
  - `mod_legends-assets-20.0.9.zip`.
- базовая русификация самой игры (например, ZoG 2.94) — в репозиторий не входит.

## Установка

1. Скачайте `mod_legends_ru-0.1.1.zip` из раздела **Releases** (или соберите из исходников).
2. Положите zip в папку `Battle Brothers/data/`.
3. Удалите старые `mod_legends_ru-*.zip`, если они были.
4. Запустите игру через Steam.
5. Проверьте `Документы/Battle Brothers/log.html`: должна быть строка
   `rosetta: Adding 20796 ru pairs in mod_legends`, ошибок `Script Error` быть не должно.

## Известные проблемы

- В окне настроек MSU подсказка кнопки **«Сбросить»** переведена только в заголовке;
  описание `Resets all settings on this page.` остаётся английским. Дефект косметический.
  Подробнее — в [`docs/BACKLOG.md`](docs/BACKLOG.md).

## Сборка из исходников

Нужен только Python 3.10+ (проверено на 3.12), внешних зависимостей нет.

```bash
python tools/bbru.py status
python tools/bbru.py build
```

Готовый архив появится в `build/mod_legends_ru-0.1.1.zip`.
Чтобы сразу установить его в игру, задайте путь к папке `data` и добавьте `--install`:

```powershell
$env:BB_DATA = "<Steam>/steamapps/common/Battle Brothers/data"
python tools/bbru.py build --install
```

Полезные команды:

```bash
python tools/bbru.py status [--files] [--wip N]   # сводка по корпусу
python tools/bbru.py glossary                      # пересобрать глоссарий
python tools/bbru.py triage [--show N] [--apply]   # разметка внутренних строк
python tools/scan_strings.py js                    # UI-кандидаты в JS Legends
python tools/scan_strings.py nut                   # сверка .nut с корпусом
python tools/scan_strings.py diff --old <old> --new <new>  # diff строк между версиями
```

Для `extract`/`diff` нужен исходник Legends 20.0.10 в `upstream/legends-20.0.10`
(каталог в `.gitignore`); для обычной сборки пака он не требуется.

## Структура репозитория

| Путь | Назначение |
|---|---|
| `corpus/mod_legends_ru.nut` | корпус перевода (источник правды) |
| `glossary/glossary.tsv` | глоссарий терминов |
| `pack/` | исходники мода: preload, хуки, JS, русские словари имён |
| `tools/bbru.py` | сборка, извлечение и проверка корпуса |
| `tools/scan_strings.py` | сканер строк JS/NUT и diff версий Legends |
| `vendor/rosetta/` | вендорная копия Rosetta 0.6.0 (не править) |
| `docs/` | гайд по переводу, бэклог и известные проблемы |
| `work/` | инструкция для переводчиков партий |
| `upstream/`, `build/` | игнорируются git (исходник Legends и артефакты сборки) |

## Как помочь

Приветствуются тесты и скриншоты непереведённых строк:

- создавайте issue с указанием версии Legends, места в интерфейсе и скриншотом;
- при ошибках загрузки прикладывайте фрагмент `log.html` (без личных данных);
- новые строки можно предлагать через PR в `corpus/mod_legends_ru.nut`
  по правилам из [`docs/TRANSLATING_RU.md`](docs/TRANSLATING_RU.md) и [`work/BRIEF.md`](work/BRIEF.md).

## Благодарности и лицензии

- [Rosetta](https://github.com/Suor/battle-brothers-rosetta) © Alexander Schepanovski (hackflow),
  BSD-2-Clause — вендорная копия в `vendor/rosetta/`, см. `vendor/rosetta/LICENSE`.
- Методология и часть кода инструментов адаптированы из
  [backmind/battle-brothers-es](https://github.com/backmind/battle-brothers-es) (MIT).
- Базовая русская локализация Battle Brothers — русификатор ZoG 2.94.
- Файлы Legends и Battle Brothers в репозиторий не входят.
