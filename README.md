# Legends на русском

Русская локализация мода **Legends 20.0+** для **Battle Brothers**.
Перевод работает через фреймворк [Rosetta](https://github.com/Suor/battle-brothers-rosetta) :
тексты перехватываются в рантайме, файлы Legends не патчатся.

**Версия пака:** `0.1.2`

Я не гарантирую перевода всего что есть в моде, протестировал только то что нашел и/или впомнил.

Мой перевод аддона **Sellswords Updated** можно найти [тут](https://github.com/RomanRWeb/bb-legends-ru)

## Нюанс

Легенды перевисывают большинство текста ванильной игры, но не весь, поэтому я рекомендую поставить русификатор ваниллы.
Я использую перевод от ZoG-team. Краткий гайд по установке: 
1. Для перехода на их сайт [тыкаешь тут](https://koshk.sbs/battlebrothers/get_rus.php?ver=1.5.2.2,%201.5.2.3).
2. Скачивай data_014.dat и data_022.dat.
3. .dat файлы положи в `Battle Brothers/data/` (там уже есть другие дат файлы, напрмер data_001, data_003 и т.д.).

Все, русификация ваниллы готова

## Требования

Помимо всего того, что нужно для запуска Legends, нужно установить саму Rosetta:
1. Скачиваешь zip-архив [Rosetta](https://github.com/Suor/battle-brothers-rosetta/releases)
2. Кладешь zip в папку `Battle Brothers/data/`.

Установка Rosetta завершена.

## Установка или обновление

1. Скачай zip-aрхив перевода из раздела [**Releases**](https://github.com/RomanRWeb/bb-legends-ru/releases) 
2. Удали старые `mod_legends_ru-*.zip`, если они были.
3. Положи zip в папку `Battle Brothers/data/`.
4. Запусти игру.
Если подозреваешь проблему - проверь `Документы/Battle Brothers/log.html`: там должна быть строка
   `rosetta: Adding 20796 ru pairs in mod_legends`, `Script Error` быть не должно.

## Как помочь

Приветствуются тесты и скриншоты непереведённых строк:

- создавайте issue с указанием версии Legends, места в интерфейсе и скриншотом;
- при ошибках загрузки прикладывайте фрагмент `log.html` или сейв с описанием действий для получения непереведенных строчек;

## Известные проблемы

- В окне настроек MSU подсказка кнопки **«Сбросить»** переведена только в заголовке;
  описание `Resets all settings on this page.` остаётся английским.

## Благодарности и лицензии

- [Rosetta](https://github.com/Suor/battle-brothers-rosetta) © Alexander Schepanovski (hackflow),
  BSD-2-Clause — вендорная копия в `vendor/rosetta/`, см. `vendor/rosetta/LICENSE`.
- Методология и часть кода инструментов адаптированы из
  [backmind/battle-brothers-es](https://github.com/backmind/battle-brothers-es) (MIT).
- Базовая русская локализация Battle Brothers — русификатор ZoG 2.94.
- Файлы Legends и Battle Brothers в репозиторий не входят.
