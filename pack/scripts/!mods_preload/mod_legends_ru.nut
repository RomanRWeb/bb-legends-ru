// Русская локализация Legends 20.0.10 через Rosetta.
// Требует: Modern Hooks, MSU >= 1.6.0, stdlib >= 2.5, Rosetta >= 0.6.0, Legends 20.0.10.
// Строки без пары показываются на английском: обновление Legends перевод не ломает.
if (!("Rosetta" in getroottable())) return;

local def = {
    ID = "mod_legends_ru"
    Name = "Legends на русском"
    Version = "0.1.1"
}
local mod = ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("mod_rosetta >= 0.6.0", "mod_legends >= 20.0.10");

::include("mod_legends_ru/rosetta_ru");
::include("mod_legends_ru/nombres_ru");
::include("mod_legends_ru/casas_ru");
::include("mod_legends_ru/ciudades_ru");

// Хуки имён именных предметов регистрируем сразу в preload, до загрузки
// классов Legends и базы: иначе hookTree не увидит уже зарегистрированные
// потомки item (named_greatsword, legend_*_named и т. д.).
local envolverItemTemprano = function (q) {
    q.getName = @(__original) function () {
        local ret = __original();
        if (("LegendsRu" in getroottable()) && ("FuncionesItem" in ::LegendsRu))
            return ::LegendsRu.FuncionesItem.GetName(this, ret);
        return ret;
    };
    q.onDeserialize = @(__original) function (_in) {
        local ret = __original(_in);
        if (("LegendsRu" in getroottable()) && ("FuncionesItem" in ::LegendsRu))
            try { ::LegendsRu.FuncionesItem.OnDeserialize(this); } catch (e) {}
        return ret;
    };
};
mod.hook("scripts/items/item", envolverItemTemprano);
mod.hookTree("scripts/items/item", envolverItemTemprano);

local envolverSetNombreTemprano = function (q) {
    q.setName = @(__original) function (_name = "") {
        __original(_name);
        if (("LegendsRu" in getroottable()) && ("FuncionesItem" in ::LegendsRu))
            try { ::LegendsRu.FuncionesItem.SetName(this); } catch (e) {}
    };
};
foreach (clase in [
        "scripts/items/weapons/named/named_weapon",
        "scripts/items/armor/named/named_armor",
        "scripts/items/helmets/named/named_helmet",
        "scripts/items/shields/named/named_shield",
        "scripts/items/legend_armor/legend_named_armor",
        "scripts/items/legend_armor/legend_named_armor_upgrade",
        "scripts/items/legend_armor/legend_cloth_named",
        "scripts/items/legend_helmets/legend_named_helmet",
        "scripts/items/legend_helmets/legend_named_helmet_upgrade",
        "scripts/items/accessory/legend_named_accessory",
        "scripts/items/accessory/gloves/legend_named_glove"])
    mod.hook(clase, envolverSetNombreTemprano);

// Поздние JS-слои: тексты, зашитые в JS Legends и MSU, не проходят через Rosetta.
mod.queue(">mod_legends", ">mod_rosetta", function () {
    if (!::Hooks.hasMod("mod_legends")) return;
    ::Hooks.registerLateJS("ui/mods/mod_legends_ru/msu_ru.js");
    ::Hooks.registerLateJS("ui/mods/mod_legends_ru/legends_ru.js");
    ::include("mod_legends_ru/legends_ru");
});

// Поверх позднего (Late) враппера Rosetta: склейка половин шаблонов и
// перевод значений %vars%.
// Регистрируется до построения очередей Modern Hooks.
mod.queue(">mod_legends", ">mod_rosetta", function () {
    if (!::Hooks.hasMod("mod_legends")) return;
    if (("LegendsRu" in getroottable()) && ("InstalarPuenteTexto" in ::LegendsRu))
        ::LegendsRu.InstalarPuenteTexto();
}, ::Hooks.QueueBucket.VeryLate);
