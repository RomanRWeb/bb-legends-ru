# Legends на русском

Русская локализация мода **Legends** для **Battle Brothers**.
Перевод работает через фреймворк [Rosetta](https://github.com/Suor/battle-brothers-rosetta) :
тексты перехватываются в рантайме, файлы Legends не патчатся.

**Версия пака:** `0.1.1`

## Требования

Помимо всего того что нужно для запуска легенд - нужно установить саму розетту

## Установка

1. Скачай zip-aрхив перевода из раздела [**Releases**](https://github.com/RomanRWeb/bb-legends-ru/releases) и zip-архив [Rosetta](https://github.com/Suor/battle-brothers-rosetta/releases)
2. Удали старые `mod_legends_ru-*.zip`, если они были.
3. Положи оба zip в папку `Battle Brothers/data/`.
4. Запусти игру.
Если подозреваешь проблему - проверь `Документы/Battle Brothers/log.html`: там должна быть строка
   `rosetta: Adding 20796 ru pairs in mod_legends`, `Script Error` быть не должно.

## Известные проблемы

- В окне настроек MSU подсказка кнопки **«Сбросить»** переведена только в заголовке;
  описание `Resets all settings on this page.` остаётся английским.

## Как помочь

Приветствуются тесты и скриншоты непереведённых строк:

- создавайте issue с указанием версии Legends, места в интерфейсе и скриншотом;
- при ошибках загрузки прикладывайте фрагмент `log.html` или сейв с описанием действий для получения непереведенных строчек;

## Благодарности и лицензии

- [Rosetta](https://github.com/Suor/battle-brothers-rosetta) © Alexander Schepanovski (hackflow),
  BSD-2-Clause — вендорная копия в `vendor/rosetta/`, см. `vendor/rosetta/LICENSE`.
- Методология и часть кода инструментов адаптированы из
  [backmind/battle-brothers-es](https://github.com/backmind/battle-brothers-es) (MIT).
- Базовая русская локализация Battle Brothers — русификатор ZoG 2.94.
- Файлы Legends и Battle Brothers в репозиторий не входят.
