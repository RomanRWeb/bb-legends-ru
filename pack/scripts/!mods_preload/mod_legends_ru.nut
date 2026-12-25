// Русская локализация Legends 20.0.10 через Rosetta.
// Требует: Modern Hooks, MSU >= 1.6.0, stdlib >= 2.5, Rosetta >= 0.6.0, Legends 20.0.10.
// Строки без пары показываются на английском: обновление Legends перевод не ломает.
if (!("Rosetta" in getroottable())) return;

local def = {
    ID = "mod_legends_ru"
    Name = "Legends на русском"
    Version = "0.1.0"
}
local mod = ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("mod_rosetta >= 0.6.0", "mod_legends >= 20.0.10");

::include("mod_legends_ru/rosetta_ru");
::include("mod_legends_ru/nombres_ru");
::include("mod_legends_ru/casas_ru");
::include("mod_legends_ru/ciudades_ru");

// Поздние JS-слои: тексты, зашитые в JS Legends и MSU, не проходят через Rosetta.
mod.queue(">mod_legends", ">mod_rosetta", function () {
    if (!::Hooks.hasMod("mod_legends")) return;
    ::Hooks.registerLateJS("ui/mods/mod_legends_ru/msu_ru.js");
    ::Hooks.registerLateJS("ui/mods/mod_legends_ru/legends_ru.js");
    ::include("mod_legends_ru/legends_ru");
});

// Поверх позднего (Late) враппера Rosetta: склейка половин шаблонов,
// перевод значений %vars% и совместимость с SSU (если он установлен).
// Регистрируется до построения очередей Modern Hooks.
mod.queue(">mod_legends", ">mod_rosetta", function () {
    if (!::Hooks.hasMod("mod_legends")) return;
    if (("LegendsRu" in getroottable()) && ("InstalarPuenteTexto" in ::LegendsRu))
        ::LegendsRu.InstalarPuenteTexto();
    if (("LegendsRu" in getroottable()) && ("InstalarCompatSSU" in ::LegendsRu))
        ::LegendsRu.InstalarCompatSSU();
}, ::Hooks.QueueBucket.VeryLate);
