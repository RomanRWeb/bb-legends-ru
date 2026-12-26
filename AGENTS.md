# AGENTS.md — русская локализация Legends 20.x для Battle Brothers

Краткая шпаргалка для агента, который продолжает работу в этом репозитории.

## Суть проекта

Перевод мода **Legends 20.0.10** (Battle Brothers 1.5.2.3) на русский через фреймворк
**Rosetta 0.6.0** (перехват строк в рантайме, мод не патчится). База игры уже переведена
русификатором ZoG 2.94 (`data/data_014.dat`, `data_022.dat` + шрифты в `data/gfx/fonts`).

## Раскладка

| Что | Где |
|---|---|
| Корпус (источник правды, 20779 пар) | `corpus/mod_legends_ru.nut` |
| Глоссарий (1426 терминов, en→ru) | `glossary/glossary.tsv` |
| Инструкция для перевода партий | `work/BRIEF.md` |
| Партии в работе (в .gitignore) | `work/batches/NNNN.nut` + `NNNN.orig.nut` |
| Исходник мода (worktree, тег 20.0.10, коммит `f987e0a…`, поверх — файлы release-zip) | `upstream/legends-20.0.10/` (в .gitignore) |
| Исходники пака | `pack/` (zip: `scripts/!mods_preload/mod_legends_ru.nut` + генерат `mod_legends_ru/rosetta_ru.nut`) |
| Сборка и логи | `build/` (в .gitignore) |
| Инструменты | `tools/bbru.py`, `tools/scan_strings.py` (сканер JS/NUT-строк и diff версий) |
| Rosetta 0.6.0 (вендор) | `vendor/rosetta/` (не править) |
| Актуальный гайд по русскому (из master Rosetta) | `docs/TRANSLATING_RU.md` |

Внешние справочные материалы (не в git): локальная копия испанского проекта
`battle-brothers-es` 19.4.22 (MIT-код и методология), частичный русский проект
`battlebrothers-reforged-ru-main` (только ориентир), архивы старых версий и загрузки.

## Окружение (Windows)

- Python 3.10+ (проверено на 3.12), внешних зависимостей нет.
- Git для Windows (в PATH или в переменной `GIT_EXE`).
- Папка игры (data): `<Steam>/steamapps/common/Battle Brothers/data`; путь для
  `build --install` задаётся переменной `BB_DATA` (по умолчанию `--install` требует её).
- В `data` стоят: `mod_hooks-21.1.zip` (Modding Script Hooks), `mod_modern_hooks-0.7.0.zip`,
  `mod_msu-1.9.0.zip`, `mod_stdlib-2.7.zip`, `mod_rosetta-0.6.0.zip`,
  `mod_legends-20.0.10.zip`, `mod_legends-assets-20.0.9.zip`, `mod_legends_ru-<версия>.zip`.
- **Игру самостоятельно не запускать** — просить пользователя запустить и проверить лог
  `<Документы>/Battle Brothers/log.html` (искать `rosetta: Adding N ru pairs`,
  `ERROR`, исключения). Запуск только через Steam (`steam://rungameid/365360`), прямой exe
  падает с кодом 53.

## Команды

Все команды — из корня репозитория с `PYTHONUTF8=1` (или `[Console]::OutputEncoding=UTF8` в PowerShell).

```
python tools/bbru.py status [--files] [--wip N]   # сводка dist/wip/drop/внутренние
python tools/bbru.py extract [--forzar]            # переизвлечь корпус из upstream (потеряет переводы!)
python tools/bbru.py glossary                      # пересобрать список терминов (сохраняет переводы)
python tools/bbru.py triage [--show N] [--apply]   # внутренние строки -> // en = "..." (build/triage.tsv)
python tools/bbru.py homonyms [--list N]           # отчёт по однословным строкам (build/homonyms.tsv)
python tools/bbru.py split --files <подстрока> --out work/batches [--forzar]
python tools/bbru.py merge NNNN [--out work/batches]  # проверить и влить партию в корпус
python tools/bbru.py dudas [--out ...]             # оставшиеся // DUDA: в партиях
python tools/bbru.py build --install               # собрать zip и положить в data
python tools/scan_strings.py js [--source PATH]    # UI-кандидаты JS Legends -> build/js_strings.tsv
python tools/scan_strings.py nut [--source PATH]   # сверка Squirrel-литералов с корпусом -> build/nut_strings.tsv
python tools/scan_strings.py diff --old PATH --new PATH  # изменения строк между версиями -> build/source_diff.tsv
```

В партиях у каждой пары есть `// kind:` (имя / описание / тултип / ответ-кнопка / текст экрана /
список имён / текст / паттерн), `// context:`, `// FILE:` и подсказка `// es:`.
`build` снимает `mode = "pattern"` у правил без захватов (это литералы).

После правок корпуса/глоссария — `build --install`, затем коммит в локальный git
(`git config user.*` уже задан; `core.longpaths=true`).

## Баги и строки SSU

- Если пользователь сообщает о баге или непереведённой строке, источник которой — Sellswords Updated (`mod_sellswords`, `mod_sellswords_ru`), а не Legends, сразу писать, что это проблема SSU, а не Legends.
- Не чинить такие вещи в `pack/mod_legends_ru/` (кроме временной диагностики по отдельной просьбе) и не добавлять зависимость перевода SSU от `mod_legends_ru`.
- Если известен фикс, дать короткую инструкцию агенту перевода SSU (`D:\Projects\bb-sellswords-ru`): какой файл/хук/строка, что сделать и как проверить.

## Правила перевода (полностью — `work/BRIEF.md` и `docs/TRANSLATING_RU.md`)

- `en` не менять (исключение — превращение подсказки `<...>` в валидный паттерн
  `mode = "pattern"`).
- В pattern-правилах НЕ ставить захват `:str` вплотную перед другим захватом
  (`<a:str><b:int>`, `<a:str><b:str_tag>`): в Rosetta 0.6.0 (`matchParts`) ветка с `assert`
  падает с `wrong number of parameters`. Разделяй литералом либо используй `:line`/`:word`/
  `:tag`/`:str_tag`.
- Токены `%name%`, `%SPEECH_ON%`, `%employer%`, `[color=...]` — как в `en`; английские
  местоимения-токены Legends (`%they%`, `%their%`, `%them%`, `%They%`, `%person%`,
  `%themselves%`, с суффиксами `_employer`, `_dude`, …) в `ru` можно опускать.
- `[img]…[/img]` — списки равны; `[color]`/`[/color]` — счёт равный; варианты
  `{a | b}` — столько же `{`, `}`, `|`, каждая `|` с пробелами с двух сторон.
- Кавычки в тексте — только одинарные: `умения 'Стена щитов'`. Не «ёлочки»/двойные.
- Шрифт не содержит `№`, `−` (U+2212), стрелок, `≤`/`≥`, латиницы с диакритикой;
  минус — дефис `-`.
- Термины из `// ГЛОССАРИЙ:` шапки партии — использовать как есть.
  Ключевое: Fatigue = выносливость (накопленная — усталость), ОЗ, Perk = навык,
  Background = предыстория, Origin = происхождение, Кроны, Gilder = Златоликий,
  Dazed = Выбит дух, защита в ближнем/дальнем бою, шлем/доспех.
- Внутреннюю строку (идентификатор) помечать `    // en = "…"  // причина`;
  сомнение — `ru = ""` + `// DUDA: …` внутри блока.

## Что уже сделано / что дальше

- Сделано: окружение, корпус (20771 пар + 927 внутренних `// en = "..."`),
  глоссарий — **переведены все 1426 терминов**, каркас пака (загружается в игре, Rosetta
  активна), переведено **20771 пар**: `tip_of_the_day.nut` (281), `rumors.nut` (241),
  `obituary.nut` (197), `register/modsettings.nut` (129 + 7 внутренних),
  `hooks/config/strings.nut` (1236: регионы 682, дома 289, компании 106, города-государства 59,
  корабли 57, описания местности 18, короткие названия местности 13+6+6),
  `!!config/profession_strings.nut` (89 описаний профессий),
  `perk_strings.nut` (254 описания навыков, 7 партий),
  происхождения (`scenarios`, все 15 партий: 327 пар + 12 внутренних: 3 ключа зелий анатомов,
  `create` и 8 фрагментов поиска/замены в коде событий),
  `tooltip_events.nut` (все 20 партий: 558 пар + 24 внутренних + 2 вспомогательных
  pattern-правила склейки длинных описаний Supplies/Medical Supplies),
  короткие хуки контрактов `hooks/contracts/contracts` (27 файлов, 13 партий:
  279 пар + 19 внутренних — имена переменных шаблонов и ID результатов выбора),
  ещё 8 файлов контрактов и шаблоны переговоров `negotiation_templates.nut`
  (11 партий: 148 пар + 3 внутренних ключа типов оплаты),
  ещё 6 контрактов: налёты кочевников, варвар-пленник, удержание форта,
  Белый Волк, караван у кочевников, Сердце леса (10 партий: 98 пар + 1 внутренняя),
  ещё 5 контрактов: пустынные твари, демоны-альпы, древние мертвецы, каменные тролли,
  похищения сетеплётами (10 партий: 118 пар + 2 внутренних),
  ещё 4 контракта: охота на сетеплётов, василиски, лешие, изгнание варваров
  (9 партий: 69 пар + 1 внутренняя — имя переменной шаблона),
  ещё 2 контракта: возврат украденного (`return_item_contract.nut`) и осада легионом
  (`legend_camp_legion_siege_contract.nut`) (11 партий: 227 пар + 2 внутренних —
  ID достижения и имя переменной шаблона),
  ещё 2 контракта: добыча реликвии (`obtain_item_contract.nut`) и «Король ножей»
  (`legend_bandit_army_contract.nut`) (10 партий: 160 пар + 2 внутренних —
  имена переменных шаблона),
  ещё 2 контракта: «Кутеж с ковеном» (`legend_hunting_coven_leader_contract.nut`) и
  «Охота на штолльвурмов» (`legend_hunting_stollwurms_contract.nut`) (7 партий: 67 пар +
  2 внутренних — имена переменных шаблона),
  ещё 2 контракта: охота на линдвурмов (`hunting_lindwurms_contract.nut`) и «Принять меры»
  (`legend_preemptive_beasts_contract.nut`) (8 партий: 76 пар + 3 внутренних —
  имена переменных шаблона),
  ещё 2 контракта: перевод казны (`legend_deliver_money_contract.nut`) и охота на красных
  сетеплётов (`legend_hunting_redback_webknechts_contract.nut`) (8 партий: 62 пары +
  1 внутренняя — имя переменной шаблона),
  ещё 2 контракта: бродячие твари (`roaming_beasts_contract.nut`) и «Поймать тролля»
  (`legend_camp_unhold_bondage_contract.nut`) (9 партий: 47 пар + 3 внутренних —
  имена переменных шаблона),
  ещё 3 контракта: лагерь гоблинов (`destroy_goblin_camp_contract.nut`), охота на троллей
  (`hunting_unholds_contract.nut`) и восстановление места (`restore_location_contract.nut`)
  (10 партий: 44 пары, без внутренних),
  ещё «Зимний Король» (`barbarian_king_contract.nut`) и шаблоны лагерей/контрактов
  (`camp_contracts.nut`, `contract_template__flavors_items.nut`,
  `contract_template_items.nut`, `contract_template_money_and_items.nut`,
  `contract_category.nut`) (4 партии: 48 пар, без внутренних),
  ещё 2 контракта: каперство (`privateering_contract.nut`) и изгнание бандитов
  (`drive_away_bandits_contract.nut`) (10 партий: 42 пары + 6 внутренних —
  имена переменных шаблона, включая `<n:int> days` с русскими формами множественного числа),
  ещё 2 контракта: доставка предмета (`deliver_item_contract.nut`) и расследование
  на кладбище (`investigate_cemetery_contract.nut`) (9 партий: 43 пары, без внутренних),
  ещё защита поселения от разбойников (`defend_settlement_bandits_contract.nut`)
  (6 партий: 17 пар, без внутренних),
  ещё 4 файла: `intro_templates.nut`, `defend_settlement_greenskins_contract.nut`,
  `decisive_battle_contract.nut`, `last_stand_contract.nut` (14 партий: 70 пар +
  1 внутренняя — имя переменной шаблона `commander`). Категория контрактов завершена.
- Категория «Броня и экипировка» (`scripts/items`: `legend_armor`, `legend_helmets`,
  `helmets`, `accessory`, `shields`, `armor`, `legend_horse_*`, `rune_sigils`): 22 партии,
  588 пар + 5 внутренних (дубль правила именной перчатки и 4 ключа таблицы внешности).
- Категория «Остальные предметы» (`scripts/items`: `weapons`, `misc`, `supplies`, `trade`, `ammo`,
  `spawns`, `tools`, `loot`): 20 партий, 579 пар, без внутренних. `scripts/items` завершены.
- Категория «Навыки: активные, эффекты, специальные, расовые» (`scripts/skills/actives`,
  `effects`, `special`, `racial`): 28 партий, 791 пара + 2 внутренних (дубли общих правил).
- Категория «Перки, черты, профессии, травмы и мировые эффекты» (`scripts/skills/perks`,
  `traits`, `professions`, `injury_permanent`, `effects_world`): 18 партий, 479 пар +
  7 внутренних (ключ таблицы улучшений, имя параметра, флаг состояния, 2 regex-шаблона,
  2 строки `profession_legend_favoured_enemy`).
- Категория «Предыстории и рунные сигилы» (`scripts/skills/backgrounds`, `rune_sigils`):
  15 партий, 350 пар + 2 внутренних (имена спрайтов `shield`, `quiver`). `scripts/skills` завершены.
- Категория «События Legends», часть 1 (`scripts/events/events/legends` верхнего уровня и
  `special`): 26 партий, 557 пар + 43 внутренних (имена переменных шаблонов, ID экранов).
- События Legends, часть 2 (`scripts/events/events`: сценарии происхождений, локации,
  `legends/special`): 17 партий, 410 пар + 13 внутренних (имена переменных шаблонов,
  ID экранов/вариантов выбора, ключи). `scripts/events` завершены.
- Хуки событий Legends, часть 1 (`mod_legends/hooks/events/events`, базовые события
  верхнего уровня): 27 партий, 511 пар + 9 внутренних (дубли правил, ID экрана, имена
  переменных шаблонов, пути).
- Хуки событий Legends, часть 2 (`mod_legends/hooks/events/events`: DLC, кризисы,
  сценарии, локации, special): 27 партий, 393 пары + 8 внутренних (имена переменных
  шаблона, идентификаторы черт, ключи).
- Топонимы поселений и локаций, часть 1 (`mod_legends/hooks/config/world_location_names.nut`
  и 5 файлов поселений `scripts/entity/world/settlements`: `legends_snow_fort`,
  `legends_fishing_village`, `legends_coast_fort`, `legends_forest_fort`, `legends_swamp_fort`):
  18 партий, 782 пары, без внутренних.
- Топонимы поселений и локаций, часть 2 (`scripts/entity/world/settlements`: оставшиеся
  поселения, здания, ситуации): 21 партия, 785 пар + 1 внутренняя (`shop` — внутренний
  идентификатор). Топонимы завершены.
- Имена персонажей и титулы, часть 1 (`character_names`: южные/норсские/знатные имена,
  титулы, вампиры, големы и др.; партии 0001–0008): 8 партий, 800 пар, без внутренних.
- Имена персонажей и титулы, часть 2 (`character_names`, партии 0009–0016: остальные
  южные/вампирские/мясницкие имена, титулы и начало `CharacterNames`): 8 партий, 706 пар,
  без внутренних.
- Имена персонажей и титулы, часть 3 (`character_names`, партии 0017–0024,
  `CharacterNames`): 8 партий, 800 пар, без внутренних.
- Имена персонажей и титулы, часть 4 (`character_names`, партии 0025–0032: окончание
  `CharacterNames`, `CharacterNamesFemale`, начало `SouthernNames`): 8 партий, 800 пар,
  без внутренних.
- Имена персонажей и титулы, часть 5 (`character_names`, партии 0033–0038: остальные
  `SouthernNames`, титулы наёмников/рыцарей/знати, `AncientDead*`, `Goblin*`,
  `FallenHeroTitles`): 6 партий, 587 пар, без внутренних. `character_names` завершены.
- Категория «Имена предметов и слоёв экипировки» (`mod_legends/!!config/item_names.nut`,
  `hooks/config/item_names.nut`: оружие, доспехи, клички животных): 6 партий, 360 пар,
  без внутренних.
- Категория «Фракции, деревья навыков и руны Legends» (`mod_legends/config`: `z_mod_factions`,
  `z_perks_tree_*`, `runes_*`, `z_legends_camp_gathering_target_defs`): 22 партии, 744 пары,
  без внутренних.
- Категория «Defs, глобальные строки и конфиги Legends» (21 файл: `!!config/*_defs`,
  `_global`, `character`, `maps_defs`, `!config/strings`, `compat_defs`, `event_list`,
  `hooks/config/*`): 23 партии, 714 пар + 11 внутренних (ID модов/типов, имена
  переменных, служебные пути).
- Категория «Хуки фоновых навыков Legends» (`mod_legends/hooks/skills/backgrounds`:
  дополнительные/южные/альтернативные предыстории и `character_background.nut`): 37 партий,
  626 пар + 10 внутренних (ключи внешности `Faces`/`Hairs`/`Beards`, ID `Haggle`,
  переменные шаблонов `randomcity`, `randomvizier`, `fullname`, `Bodies`, `1h`, `ranged`).
- Категория «Хуки навыков Legends» (`mod_legends/hooks/skills`: `skill.nut`, `actives`,
  `effects`, `traits`, `perks`, `injury`, `injury_permanent`, `terrain`, `special`,
  `effects_world`): 27 партий, 743 пары + 1 внутренняя (`uproot` — идентификатор
  `spawnAttackEffect`). `mod_legends/hooks/skills` завершены.
- Категория «Лагеря, встречи, амбиции и спутники Legends» (`scripts/entity/world/camp`,
  `scripts/encounters`, `scripts/ambitions`, `scripts/retinue`, `mod_legends/hooks/retinue`,
  `mod_legends/hooks/ambitions`): 25 партий, 593 пары + 39 внутренних (имена переменных
  шаблонов, ID экранов/результатов, ключи звуков/слотов/уровней, пути изображений;
  `repairItems` — разрешённый DUDA).
- Категория «Хуки сущностей, предметов, фракций, состояний и UI Legends»
  (`mod_legends/hooks/entity`, `items`, `factions`, `states`, `ui`): 21 партия, 497 пар +
  24 внутренних (имена переменных шаблонов, ключи таблиц/метаданных/спрайтов/эффектов,
  служебные артикли и пути).
- Последний блок «Остатки Legends» (`mod_legends/patch/bdplus`, `patch/offplus`,
  `helper/inventory`, `register/tooltips`, `scripts/entity/tactical`, `scripts/entity/world`,
  `scripts/ui/screens`, `scripts/arena/compositions`, `scripts/crafting`, `system/*`, мелкие
  конфиги/хуки): 21 партия, 425 пар + 88 внутренних (ID спрайтов/достижений/панелей, ключи
  параметров/полей, JS-команды, служебные шаблоны форматирования, дубли).
  **Весь корпус переведён: `dist: 20771`, `wip: 0`, `drop: 0`.**
- Из установленного `mod_legends-20.0.9.zip` добавлены 435 отсутствовавших в public-коммите
  скриптов слоёной брони и шлемов (`scripts/items/legend_armor/{chain,cloak,cloth,plate,tabard}`
  и `scripts/items/legend_helmets/{helm,hood,top,vanity}`); из них извлечено и переведено
  1217 пар (названия, `NameList`, описания и `ArmorDescription`), 26 совпадающих строк
  пропущено как дубли, 33 шаблона спрайтов не переводятся. Итог: 20771 пар + 927 внутренних.
- `legends_ru.nut`: исправлены Squirrel-хуки и добавлены обработка HTML-строк
  `gatherer_building.getInfo` (`Allowed gathering`, `Current biome`, `Requires Hunting Tier`),
  обёртка `arrayToText` (союзы «и/или»), склейка половин шаблона переговоров в
  `buildTextFromTemplate`, перевод значений `%vars%`, девизов и названий знатных домов
  (`casas_ru.nut`), экран «Фракции и отношения», тултипы/описания/результаты/обновления
  построек лагеря, `Camping Tools`, составные имена слоёной брони/шлемов, `ArmorDescription`
  слоёв и именные названия из `NameList`/`PrefixList`.
- `legends_ru.js`: расширение и центрирование плашки паузы (`showMessage`, чтобы
  `(Нажмите пробел)` не ломалось по одному символу), сдвиг радиокнопок обитателя влево
  (`obituary-skill-display-controls`, чтобы длинная подпись порядка характеристик не
  наезжала), дополнительные подписи лагеря.
- Исправления после запуска 22.12:
  - `legends_ru.nut`: `traducirMottos` переписан на `local traducirMottos; traducirMottos = function`
    (рекурсивный `local function` не находил своё имя и ронял весь файл после строки 710);
  - `ciudades_ru.nut` — 62 русских названия `::Const.Strings.CityStateNames`; массив
    переводится при загрузке, а `trCiudad`/`trFaccion` добирает английские названия
    городов-государств в старых сохранениях и в составных именах фракций; имена/девизы
    домов и названия городов теперь переводятся и через хук `factions/faction.getName`;
  - имена черт `FactionNobleTraitConfig` переводятся при загрузке (для старых сохранений
    их переводит хук экрана «Фракции и отношения», как и девизы);
  - хук `settlement.getUIDescription`/`getDescription` (`mod.hookTree`) переводит описания
    поселений Legends для экрана города/порта (рыбацкие деревни и др.);
  - `legends_ru.js`: `showMessage` перерисовывает строковый `Subheader` одной строкой
    (или по `\n`), а не по одному символу в `<div>`, центрирует и ставит обёртку повторно
    через 200/1000 мс на случай, если JS Legends загрузится позже.
- Исправления после второго запуска 22.12:
  - секвит/лагерные инструменты: хуки `retinue/follower` (`getName`, `getDescription`,
    `getEffects`, `getRequirements`, `getRequirementsForUI`) переводят данные
    `getFollowersForUI` для экрана покупки; в `legends_ru.js` блок цены сдвинут
    (`.row.is-costs-container > .row.is-header .l-costs-container { left: 15rem }`),
    чтобы «Стоимость» не налезала на иконку монет;
  - подсказка брата (`getBackgroundDescriptionTooltip`): переводятся все строки
    «<название> [color…]» — вместимость, навыки компании и местность (`TERRENOS`:
    Swamp/Болото, Forest/Лес и т.д.); в `data_helper.convertEntityToUIData` переводятся
    названия станций `CampWorkSpeeds` (вкладка профессий);
  - подзаголовок шатра командира сокращён в корпусе:
    «ЛКМ или перетаскивание — основное задание, ПКМ — дополнительное.»
  - склейка половин переговоров в `buildTextFromTemplate` перенесена в очередь
    `VeryLate` (внешний слой поверх позднего враппера Rosetta): иначе широкая
    шаблонная правило `<x:str> on <y:str>` меняло « on » на « на » до деления, и
    пара длинного шаблона не находилась; для этого в preload добавлена отдельная
    очередь `VeryLate`, вызывающая `::LegendsRu.InstalarPuenteTexto()`;
  - `::Const.Strings.TerrainRegionNames` переводится при загрузке (новые карты),
    `world_state.onDeserialize` переводит `m.Regions` старых сохранений.
    Нативные подписи регионов уже сгенерированной карты движок хранит в сейве,
    поэтому на старом сейве они могут остаться английскими до новой кампании.
  - верхняя панель «Day N» переводится в JS (`onTimeInformation` → «День N»);
    союзы « and »/« or » в ветках профессий заменяются обёрткой `Branches.getNames`
    (иначе «Leads to …» оставлял английский союз); динамические строки «Заклятого
    врага» и «Нужных связей» покрыты pattern-парами (цветной тег через
    `<...:str_tag>`, `N / M опыта`, дробные `Current/Next: ...`); метка поселения
    на карте в `settlement.setSize` ставится из `getName()`; категории оружия
    (`Mace/Mace, Two-Handed` и др.) переводятся в `weapons/weapon.getTooltip`
    по таблице типов и рода.
  - после проверки 23.12: «Day N» дополнительно правится в DOM (интервал, т. к.
    слушатель datasource может быть привязан к старой функции); местность в
    подсказке состава отряда переводится через `trTerreno`; диапазоны `88 to 110`
    в прогнозе характеристик — хуком `character_background.getAttributesTooltip`
    (`trRangosTo`); `trDesc` сам обрезает `\n`/пробелы (глобальный `strip()` их
    не убирает), поэтому описания профессий после `afterHooks` переводятся;
    pattern-пары `Tool Efficiency`/`Tools Usage` переведены на `<...:str_tag>`.
  - вторая проверка 23.12: `traducirPartes` переводит описания с хвостом
    `[color=#0b0084]From the …` до подстановки `%токенов%` (иначе
    `general_queryUIProfessionTooltipData` успевал заменить цвета, и пара не
    находилась — «Муштра кнутом» оставалась английской); `trDesc` пробует
    варианты с `\n\n` (хвост «You pinpoint…»); слухи/выпивка таверны переводятся
    до подстановки `%settlement%/%direction_settlement%` в `tavern_building`
    (`buildText`, `getRumor`, `getDrinkResult`); заголовки
    `JimmysTooltips.modTacticalTooltip` в `[u][size=14]…[/size][/u]` переводятся
    внутри тегов; 8 pattern-пар `addStats` переведены на `<...:str_tag>`.
  - третья проверка 23.12: описания профессий переводятся в
    `character_background.getProfession` (и страховочно в
    `general_queryUIProfessionTooltipData`) до подстановки `%passive%` — тогда
    `trTexto` видит исходные токены и находит пару. Идея отладочного мода для
    событий/легендарных локаций вынесена в `docs/BACKLOG.md`.
  - четвёртая проверка 23.12: `trDesc` нормализует уже подставленные цвета
    `[color=#...]` обратно в токены `%passive%`/`%positive%` (по таблице
    `::Const.UI.Color`), переводит строку и возвращает исходные цветовые теги,
    поэтому описания профессий переводятся даже в `::Legends.tooltip` после
    подстановки токенов. (`base` — зарезервированное слово Squirrel, локальная
    переменная переименована в `textoBase`, иначе `legends_ru.nut` не грузился.)
  - пятая проверка 23.12: `trDesc` сначала ищет **точное** совпадение в
    `::Rosetta.maps[lang].strs` (`trExact`) для нормализованных вариантов, и
    только при неудаче вызывает шаблонный `tr()`. Иначе широкое правило
    `<x:str> on <y:str>` успевало испортить английское описание
    («… than на battlefield») и `tr()` возвращал недоперевод.
  - шестая проверка 23.12: `trDesc` переводит многострочные тултипы построчно
    (именные предметы: базовая строка + диапазон); `trRangosTo` понимает знаки,
    проценты, десятичные и диапазоны вида `11-13 to 28-33`; `traducirNombrePartes`
    переводит суффикс `NameList` (и префикс) до общего `tr`, хук перенесён на
    `scripts/items/item.getName`; `Harness` → «Доспех»; `msu_ru.js` переводит
    заголовок/футер MSU и ID-настройки Legends (`DefaultTooltip`,
    `ProgressBarValues`, `Items`, `ItemDurability`, `Skills`, `Stats`), плюс
    вкладку `Keybinds`.
  - `trDesc` / `trRangosTo` объявлены до первого вызова, а рекурсивный `trDesc`
    сделан через `local trDesc; trDesc = function…` (в Squirrel `local function`
    не видит себя по имени, а обращение к ещё не объявленной local-функции даёт
    «the index … does not exist» на загрузке всего файла).
  - ревью хуков 23.12 (субагент): замыкание `fn` у барбера/таксидермиста
    заменено копией `metodo`; `TraducirValorVar` переводит значения только
    описательных переменных из белого списка `VARS_TRADUCIR` (имена и
    местоимения `name`/`randombrother`/`they_*` больше не портятся);
    `trDesc` строит варианты, строки и шаблоны по `textoBase` с
    `[color=%token%]` и возвращает исходные hex-цвета; `traducirTooltipResultado`
    и `onQuerySkillTooltipData` больше не вызывают `translateTooltip` повторно
    (это делает поздняя обёртка Rosetta); убрана `strip` в `trTrozo`; добавлены
    `loadFromData`/`updateDetailsPanel` в обёртки экранов и повторная установка
    обёрток LateJS; `Merciless Regimen` в тренировочном зале переводится через
    `trHTML`; regex увольнения обновлён под 20.0.9; `ponTabs` не сбрасывает
    «Местность»; `showMessage` проверяет `_secondary`; `TERRENOS` дополнен
    всеми типами местности; `trCiudad` заменяет названия городов только по
    границам слов и от длинных к коротким; `convertPerksToUIData`/
    `convertProfessionsToUIData` заново переводят шаблоны после afterHooks;
    `msu_ru.js` не трогает `.setting-content-container`, обёртки MSU ставятся
    с повтором, постоянный `setInterval` убран.
  - проверка 24.12: «Legends Mod» → «Мод Легенды»; в `ajustesMSU` добавлены все
    значения enum-настроек Legends (`Disabled (Cosmetic)`, `Random`, `Male`,
    `Female`, `Perks`, `Professions`, `Traits`, `Level`, `Training` и др.),
    обёртки `EnumSetting`/`ModSettingsScreen` ставятся с повтором; для экрана
    крафта Squirrel оставляет `Title = "Crafting"` (JS сравнивает его, чтобы
    показать фильтры категорий), а заголовок переводит JS-словарь `D`;
    причины выбытия в списке павших переводятся в `FateText`, `addFallen` и
    `KilledBy` (включая старые сохранения через `statistics_manager.onDeserialize`).
- Триаж `triage --apply` пометил 577 внутренних строк (ключи, экранные ID, отладочные логи,
  таблицы местоимений и т. п.) по вердиктам испанского v19 (тот же файл) и эвристикам v20;
  ещё 7 внутренних идентификаторов помечены при переводе modsettings, 12 — в происхождениях,
  24 — в `tooltip_events.nut` (дубли правил Base/Bonus/Mult, фрагменты склейки строк),
  19 — в коротких хуках контрактов, 3 — в шаблонах переговоров, 1 — в контракте варвара-пленника,
  2 — в новых контрактах (переменная шаблона и дубль правила), 1 — в контракте василисков,
  2 — в возврате предмета и осаде легиона (ID достижения и имя переменной шаблона),
  2 — в добыче реликвии и «Короле ножей» (имена переменных шаблона),
  2 — в «Кутеже с ковеном» (имена переменных шаблона), 3 — в «Принять меры»
  (имена переменных шаблона), 1 — в переводе казны (имя переменной шаблона),
  3 — в «Бродячих тварях» (имена переменных шаблона), 6 — в каперстве
  (имена переменных шаблона), 1 — в `decisive_battle` (имя переменной шаблона),
  5 — в «Броне и экипировке» (дубль правила и ключи таблицы внешности), 2 — в навыках
  (дубли общих правил), 7 — в перках, чертах, профессиях и травмах (флаги, ключи, regex и
  шаблоны формата), 2 — в предысториях (имена спрайтов), 43 — в событиях (имена
  переменных шаблонов и ID экранов), 13 — в сценариях и локациях событий (имена
  переменных шаблонов, ID экранов/вариантов выбора и ключи), 9 — в хуках событий
  (дубли правил, ID экрана, имена переменных шаблонов, пути), 8 — в DLC-хуках событий
  (имена переменных шаблона, идентификаторы черт, ключи), 1 — в топонимах
  (внутренний идентификатор `shop`), 11 — в defs и конфигах Legends (ID модов/типов,
  имена переменных, служебные пути), 10 — в фоновых хуках предысторий (ключи внешности, ID,
  имена переменных шаблонов), 1 — в хуках навыков (`uproot` — идентификатор
  `spawnAttackEffect`), 39 — в лагерях/встречах/амбициях/спутниках (имена переменных
  шаблонов, ID экранов/результатов, ключи звуков/слотов/уровней, пути изображений),
  24 — в хуках сущностей/предметов/фракций/состояний/UI (имена переменных шаблонов, ключи
  таблиц/метаданных/спрайтов/эффектов, служебные артикли и пути), 88 — в последнем блоке
  (ID спрайтов/достижений/панелей, ключи параметров/полей, JS-команды, служебные шаблоны
  форматирования, дубли).
- `merge` допускает дробление подсказки на несколько захватов, если литеральный текст
  сохраняется (например, `You gain <article:word> <item:str>` вместо одного `<...>`).
- Финальная проверка: 0 однословных непереведённых (`build/homonyms.tsv` пуст), 28 блоков с кавычками-ёлочками `«»` в ранних переводах заменены на одинарные `'…'`, запрещённых символов в `ru` нет.
- Корпус переведён полностью (20771 пар; внутренних 927); разбор омонимов и финальная проверка
  выполнены. При необходимости — хуки под Legends (тултипы, родовые токены, JS).
- Обновление до Legends 20.0.10 (24.12): исходник `upstream/legends-20.0.10` (тег `20.0.10`,
  commit `f987e0a`, worktree + файлы release-zip), `tools/bbru.py` переключён на 20.0.10.
  Корпус обновлён инкрементально с сохранением переводов: 20779 пар, 937 внутренних строк
  (0 wip/drop). Переведены новые/изменённые строки: аммо (Bodkin Arrows, новые тултипы
  урона/кровотечения/порога травм), `Current level:` у 68 профессий, новые описания
  `new_trained_effect`, `profession_legend_alchemy`, `grand_diviner_racial`,
  `legend_scroll_item` (включая шаблоны с `<actor:str>` и trait-popup), новые формулировки
  Threat-тултипов (`Resolve of any opponent engaged in melee`) и бронебойных стрел/болтов;
  восстановлена старая фраза `Reduces the Resolve ... by ` из `legend_helmet_upgrade.nut`,
  которую экстрактор Rosetta не разобрал. Удалены устаревшие пары (старые описания обитателей
  арены, старая строка лога обучения, дубль описания large armor piercing bolts); новые
  отладочные логи `tactical_state`/`tactical_screen` добавлены внутренними комментариями.
  В `legends_ru.js` добавлены `Choose Banner`/`Back` для нового экрана выбора знамени;
  в `legends_ru.nut` добавлена страховка методов `getObituaryStatTooltip`/`buildTooltip`
  для `tooltip_events` (в 20.0.10 Legends объявляет их локально, но вызывает через `this`).
  Для JS/NUT-строк и diff версий добавлен `tools/scan_strings.py` (`js`, `nut`, `diff`).
- Из испанского корпуса в шапки партий подставляется `// es: "…"` как подсказка
  (путь `BB_ES_CORPUS`, по умолчанию `backup\ref\…\mod_legends_es.nut`).

## Английский UI при включённых модах (исправлено)

Причина: `mod_legends-20.0.9.zip` перекрывает 90 JS-модулей интерфейса (включая
переведённые ZoG `data_014.dat`: меню, новая кампания, экран персонажа, город/лагерь),
а JS-строки не проходят через Rosetta; кроме того, Legends генерирует имена навыков,
профессий, черт, эффектов, действий и предысторий из `Const` через
`DefsHelpers.convertToDisplayName` и подменяет описания в `::Legends.tooltip`
(который делает `strip` до Rosetta).

Что добавлено в пак:

- `pack/mod_legends_ru/nombres_ru.nut` — словарь 661 русского отображаемого имени,
  которых нет в корпусе (остальные имена берутся из пар Rosetta). В `legends_ru.nut`
  имена применяются к `*DefObjects` (навыки, профессии, черты, эффекты, действия,
  предыстории) и к `DefsHelpers.convertToDisplayName`.
- `pack/mod_legends_ru/legends_ru.nut` — хуки после `mod_legends`/`mod_rosetta`:
  обёртка `::Legends.tooltip` (перевод сырого текста до `strip`, разбор хвоста
  `From the … perk group/profession tree`), обёртка `tooltip_events.buildTextFromTemplate`
  (профессии и прочие шаблоны), `data_helper` (деревья навыков/профессий, `moraleLabel`,
  `dayName`, `legendsVersion`, описание профессии), группы навыков в
  `character_background`, хуки лагеря/города/тренировок/таверны/скилл-буков,
  заголовки и подсказки. Префикс `Background:` заменён на `Предыстория:`.
- `pack/ui/mods/mod_legends_ru/legends_ru.js` — поздний JS-слой (`registerLateJS`):
  русские подписи кнопок/заголовков/вкладок Legends (главное меню, новая кампания,
  загрузка/сохранение, экран персонажа, лагерь, город, обитатель, результаты боя,
  всплывающие окна), перевод `Perks/Professions/Stash/Ground`, `MOTD`, версии Legends,
  enum-значений настроек MSU; разметка не заменяется, текст переводится после отрисовки.
- `pack/ui/mods/mod_legends_ru/msu_ru.js` — кнопка «Настройки модов» и экран настроек MSU.
- `pack/scripts/!mods_preload/mod_legends_ru.nut` подключает `nombres_ru` и `casas_ru`
  и в очереди `>mod_legends, >mod_rosetta` регистрирует поздние JS и `legends_ru`.

Сборка `build --install` обновлена; корпус: 20771 пар, 927 внутренних.
После запуска игры проверить `log.html`: `Adding 20771 ru pairs in mod_legends`,
0 `Script Error`/`ERROR`, затем главное меню, новую кампанию, вкладки персонажа и
подсказки навыков/профессий на русском, лагерь (сбор, пауза, список павших),
фракции/знатные дома, переговоры по контракту и товары торговца (включая туники).
