// Русские хуки Legends 20.0.9: перевод текстов, которые Legends собирает
// в Squirrel в обход корпуса Rosetta, и имён, генерируемых из Const.
// Подключается из mod_legends_ru.nut в очереди после mod_legends/mod_rosetta.
if (!("Rosetta" in getroottable())) return;

local mod = ::Hooks.getMod("mod_legends_ru");
if (mod == null) return;

local NOMBRES = ::LegendsRu.Nombres;
local GRUPOS = ::LegendsRu.Grupos;
local _ = ::Rosetta._;

local tieneCyr = function (_s) {
    local n = _s.len();
    for (local i = 0; i < n - 1; i++) {
        local c = _s[i];
        if (c < 0) c += 256;
        if (c == 0xD0 || c == 0xD1) {
            local d = _s[i + 1];
            if (d < 0) d += 256;
            if (d >= 0x80 && d <= 0xBF) return true;
        }
    }
    return false;
};

local function tr(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (tieneCyr(_s)) return _s;
    local r = _(_s);
    return typeof r == "string" ? r : _s;
}

// Категории групп навыков (заголовки строк в описании персонажа).
local CATEGORIAS = {
    Weapon = "Оружие",
    Defense = "Защита",
    Traits = "Черты",
    Enemy = "Враги",
    Class = "Класс",
    Profession = "Профессия",
    Magic = "Магия",
    Other = "Прочее",
    Special = "Особые"
};

// Служебные строки базовой игры, которых нет в корпусе Legends.
local EXTRAS = {
    ["Steady"] = "Уравновешен",
    ["Wavering"] = "Нерешителен",
    ["Breaking"] = "Сломлен",
    ["Fleeing"] = "Отступает",
    ["Confident"] = "Решителен",
    ["Bold"] = "Непоколебим",
    ["WaveringMorale"] = "Нерешителен"
};

local function trNombre(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in NOMBRES) return NOMBRES[_s];
    if (_s in EXTRAS) return EXTRAS[_s];
    return tr(_s);
}

local function trGrupo(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in GRUPOS) return GRUPOS[_s];
    return tr(_s);
}

local function traducirCategoria(_s) {
    if (_s in CATEGORIAS) return CATEGORIAS[_s];
    return trGrupo(_s);
}

// «[color=#0b0084]From the Fast perk group[/color]» и «... profession tree».
local MARCA = "[color=#0b0084]From the ";
local CIERRA = "[/color]";

local function unirLista(_arr) {
    local s = "";
    for (local i = 0; i < _arr.len(); i++) {
        if (i > 0) s += (i == _arr.len() - 1 ? " и " : ", ");
        s += _arr[i];
    }
    return s;
}

// Имена деревьев профессий (первое слово ключа ProfessionTree).
local ARBOLES = {
    Core = "Ядро",
    Default = "По умолчанию",
    Alchemist = "Алхимик",
    Bard = "Бард",
    Beast = "Зверь",
    Blacksmith = "Кузнец",
    Bounty = "Награда",
    Caravaneering = "Караванное дело",
    Cartography = "Картография",
    Chirurgeon = "Хирург",
    Cooking = "Готовка",
    Dog = "Собаки",
    Enchanter = "Зачарователь",
    Fletcher = "Мастер стрел",
    Gladiator = "Гладиатор",
    Guildsman = "Гильдейский",
    Highwayman = "Дорожный разбойник",
    Inventor = "Изобретатель",
    Mining = "Добыча",
    Negotiator = "Переговорщик",
    Organized = "Порядок",
    Pathfinder = "Следопыт",
    Pennypincher = "Скряга",
    Recruiter = "Вербовщик",
    Scavenger = "Сборщик",
    Scribe = "Писец",
    Spy = "Шпион",
    Sweet = "Красноречие",
    Tailor = "Портной",
    Tanner = "Кожевник",
    Tradesman = "Мастеровой",
    Trainer = "Инструктор",
    Trapper = "Зверолов",
    Woodsman = "Лесник",
    Woodworking = "Деревообработка"
};

local function trArbol(_s) {
    if (_s in ARBOLES) return ARBOLES[_s];
    return trNombre(_s);
}

local function trColetilla(_s) {
    if (!::std.Str.startswith(_s, MARCA)) return _s;
    local fin = _s.len() - CIERRA.len();
    if (fin <= MARCA.len() || _s.slice(fin) != CIERRA) return _s;
    local interior = _s.slice(MARCA.len(), fin);
    local tipo = null, suf = null;
    if (::std.Str.endswith(interior, " profession trees")) {
        tipo = "profesion"; suf = " profession trees";
    } else if (::std.Str.endswith(interior, " profession tree")) {
        tipo = "profesion"; suf = " profession tree";
    } else if (::std.Str.endswith(interior, " perk groups")) {
        tipo = "perk"; suf = " perk groups";
    } else if (::std.Str.endswith(interior, " perk group")) {
        tipo = "perk"; suf = " perk group";
    }
    if (tipo == null) return _s;
    local lista = interior.slice(0, interior.len() - suf.len());
    local enNombres = [];
    local iOr = lista.find(" or ");
    if (iOr != null) {
        foreach (p in split(lista.slice(0, iOr), ", "))
            if (strip(p) != "") enNombres.push(strip(p));
        local ultimo = strip(lista.slice(iOr + 4));
        if (ultimo != "") enNombres.push(ultimo);
    } else {
        local unico = strip(lista);
        if (unico != "") enNombres.push(unico);
    }
    if (enNombres.len() == 0) return _s;
    local nombres = [];
    foreach (n in enNombres)
        nombres.push(tipo == "perk" ? trGrupo(n) : trArbol(n));
    local color = "[color=#0b0084]";
    if (tipo == "perk") {
        if (nombres.len() == 1)
            return color + "Из группы навыков '" + nombres[0] + "'" + CIERRA;
        return color + "Из групп навыков: " + unirLista(nombres) + CIERRA;
    }
    if (nombres.len() == 1)
        return color + "Из дерева профессий '" + nombres[0] + "'" + CIERRA;
    return color + "Из деревьев профессий: " + unirLista(nombres) + CIERRA;
}

// Сырые verbatim-описания начинаются и заканчиваются переводом строки;
// после strip в шаблонах границы теряются — пробуем вариант с \n по краям.
local function trDesc(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local r = tr(_s);
    if (r != _s) return r;
    local limpio = strip(_s);
    if (limpio != "" && limpio != _s) {
        local env = "\n" + limpio + "\n";
        local r2 = tr(env);
        if (r2 != env) return r2;
    }
    return _s;
}

local function trTexto(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local i = _s.find(MARCA);
    if (i != null) {
        local cabeza = trDesc(_s.slice(0, i));
        local cola = trColetilla(_s.slice(i));
        return cabeza + cola;
    }
    return trDesc(_s);
}

// Составные подписи вроде «Taxidermist (Profession)»: переводим префикс и имя.
local function trUI(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local t = trTexto(_s);
    if (t == _s && ::std.Str.startswith(t, "Taxidermist (") && ::std.Str.endswith(t, ")"))
        return "Скорняк (" + trNombre(t.slice(13, -1)) + ")";
    return t;
}

// Описания навыков и рун приходят с ведущими и хвостовыми переводами строк;
// ::Legends.tooltip обрезает их strip до передачи в Rosetta, поэтому переводим
// сырой текст до обработки и разбираем добавленную строку группы/дерева.
local tooltipOriginal = ::Legends.tooltip;
if (typeof tooltipOriginal == "function") {
    ::Legends.tooltip = function (_text, _vars = []) {
        local t = _text;
        if (typeof t == "string") t = trTexto(t);
        return tooltipOriginal(t, _vars);
    };
}

// Имена, которые Legends генерирует из Const через convertToDisplayName.
local function traducirDefs(_tabla) {
    if (typeof _tabla != "table" && typeof _tabla != "array") return;
    foreach (_k, def in _tabla) {
        if (typeof def == "table" && "Name" in def && typeof def.Name == "string") {
            local ru = trNombre(def.Name);
            if (ru != def.Name) def.Name = ru;
        }
    }
}
if (("Perks" in ::Const) && ("PerkDefObjects" in ::Const.Perks)) traducirDefs(::Const.Perks.PerkDefObjects);
if (("Professions" in ::Legends) && ("ProfessionDefObjects" in ::Legends.Professions)) traducirDefs(::Legends.Professions.ProfessionDefObjects);
if (("Traits" in ::Legends) && ("TraitDefObjects" in ::Legends.Traits)) traducirDefs(::Legends.Traits.TraitDefObjects);
if (("Effects" in ::Legends) && ("EffectDefObjects" in ::Legends.Effects)) traducirDefs(::Legends.Effects.EffectDefObjects);
if (("Actives" in ::Legends) && ("ActiveDefObjects" in ::Legends.Actives)) traducirDefs(::Legends.Actives.ActiveDefObjects);
if (("Backgrounds" in ::Legends) && ("BackgroundDefObjects" in ::Legends.Backgrounds)) traducirDefs(::Legends.Backgrounds.BackgroundDefObjects);

// Деревья-шаблоны собраны копиями определений ещё до нашей очереди;
// переводим имена и подсказки в их строках и картах.
local function traducirEntrada(_p) {
    if (typeof _p != "table") return;
    if ("Name" in _p && typeof _p.Name == "string") _p.Name = trNombre(_p.Name);
    if ("Tooltip" in _p && typeof _p.Tooltip == "string") _p.Tooltip = trTexto(_p.Tooltip);
}
local function traducirPlantilla(_t) {
    if (typeof _t != "table") return;
    if ("Tree" in _t && typeof _t.Tree == "array")
        foreach (fila in _t.Tree)
            if (typeof fila == "array")
                foreach (p in fila) traducirEntrada(p);
    if ("Map" in _t && typeof _t.Map == "table")
        foreach (_k, p in _t.Map) traducirEntrada(p);
}
if (("Perks" in ::Const) && ("PerksTreeTemplate" in ::Const.Perks)) traducirPlantilla(::Const.Perks.PerksTreeTemplate);
if (("Professions" in ::Legends) && ("ProfessionsTreeTemplate" in ::Legends.Professions)) traducirPlantilla(::Legends.Professions.ProfessionsTreeTemplate);

if (("DefsHelpers" in ::Legends) && ("convertToDisplayName" in ::Legends.DefsHelpers) && typeof ::Legends.DefsHelpers.convertToDisplayName == "function") {
    local convOriginal = ::Legends.DefsHelpers.convertToDisplayName;
    ::Legends.DefsHelpers.convertToDisplayName = function (_string, _strip = "Legend") {
        return trNombre(convOriginal(_string, _strip));
    };
}

local function envuelve(_o, _nombre, _fabrica) {
    if (typeof _o == "table" && _nombre in _o && typeof _o[_nombre] == "function")
        _o[_nombre] = _fabrica(_o[_nombre]);
}

// Деревья навыков и профессий в данных экрана персонажа: копируем строки,
// чтобы не менять состояние персонажа/фоновые таблицы.
local function clonarFila(_fila) {
    if (typeof _fila != "array") return _fila;
    local nueva = [];
    foreach (p in _fila) {
        if (typeof p == "table") {
            local c = clone p;
            if ("Name" in c && typeof c.Name == "string") c.Name = trNombre(c.Name);
            if ("Tooltip" in c && typeof c.Tooltip == "string") c.Tooltip = trTexto(c.Tooltip);
            nueva.push(c);
        } else {
            nueva.push(p);
        }
    }
    return nueva;
}

local function traducirArbol(_r) {
    if (typeof _r != "table" && typeof _r != "array") return;
    foreach (k in ["perkTree", "professionTree"]) {
        if (k in _r && typeof _r[k] == "array") {
            local filas = [];
            foreach (fila in _r[k]) filas.push(clonarFila(fila));
            _r[k] = filas;
        }
    }
}

// Legends переопределяет data_helper через mods_hookNewObjectOnce; наш хук
// регистрируется позже и оборачивает уже подменённые экземплярные методы.
::mods_hookNewObjectOnce("ui/global/data_helper", function (o) {
    envuelve(o, "addStatsToUIData", @(orig) function (_entity, _target) {
        orig.call(this, _entity, _target);
        if (typeof _target == "table" && "moraleLabel" in _target && typeof _target.moraleLabel == "string")
            _target.moraleLabel = trNombre(_target.moraleLabel);
    });
    envuelve(o, "convertCampaignStorageToUIData", @(orig) function (_meta) {
        local r = orig.call(this, _meta);
        if (typeof r == "table") {
            foreach (k in ["dayName", "legendsVersion"])
                if (k in r && typeof r[k] == "string" && r[k] != "") r[k] = trTexto(r[k]);
        }
        return r;
    });
    envuelve(o, "convertEntityToUIData", @(orig) function (_entity, _activeEntity) {
        local r = orig.call(this, _entity, _activeEntity);
        traducirArbol(r);
        return r;
    });
    envuelve(o, "convertEntityHireInformationToUIData", @(orig) function (_entity) {
        local r = orig.call(this, _entity);
        traducirArbol(r);
        return r;
    });
    envuelve(o, "convertProfessionToUIData", @(orig) function (_professionId) {
        local r = orig.call(this, _professionId);
        if (typeof r == "table") {
            if ("name" in r && typeof r.name == "string") r.name = trNombre(r.name);
            if ("description" in r && typeof r.description == "string") r.description = trTexto(r.description);
        }
        return r;
    });
});

// Строки групп навыков в описании персонажа и собранные описания групп.
mod.hook("scripts/skills/backgrounds/character_background", function (q) {
    q.getName = @(__original) function () {
        local ret = __original();
        if (typeof ret != "string") return ret;
        // Legends переписывает getName по-английски поверх базы ZoG.
        if (::std.Str.startswith(ret, "Background: Cultist "))
            return "Предыстория: Культист " + trNombre(ret.slice(20));
        if (::std.Str.startswith(ret, "Background: "))
            return "Предыстория: " + trNombre(ret.slice(12));
        return ret;
    }
    q.extendKnownPerksTooltip = @(__original) function (_arr) {
        local n = _arr.len();
        __original(_arr);
        for (local i = n; i < _arr.len(); i++) {
            local fila = _arr[i];
            if (typeof fila != "table" || !("type" in fila)) continue;
            if (fila.type == "textDualColumn" && typeof fila.text == "string")
                fila.text = trGrupo(fila.text);
            else if (fila.type == "text" && typeof fila.text == "string" && ::std.Str.startswith(fila.text, "\n[u]")) {
                local c = fila.text.slice(4, -4);
                fila.text = "\n[u]" + traducirCategoria(c) + "[/u]";
            }
        }
    }
    q.getPerkTreeGroupDescription = @(__original) function (_p, _prefix = "") {
        if (_p.len() == 0) return "";
        local partes = _p.map(@(g) tr(g.Descriptions[::Math.rand(0, g.Descriptions.len() - 1)]));
        local text = partes[0];
        for (local i = 1; i < partes.len(); i++)
            text += (i == partes.len() - 1 ? " и " : ", ") + partes[i];
        return (_prefix == "" ? "" : tr(_prefix)) + " " + text + ".\n";
    }
    q.getBackgroundTypes = @(__original) function () {
        if (!("BackgroundTypeName" in ::Const) || !("BackgroundType" in ::Const)) return "";
        local ret = "";
        foreach (type, name in ::Const.BackgroundTypeName)
            if (this.isBackgroundType(::Const.BackgroundType[type])) ret += trNombre(name) + ", ";
        if (ret.len() == 0) return "";
        return "[color=%negative%]Тип предыстории: " + ret.slice(0, -2) + "[/color]";
    }
    q.getBackgroundDescriptionTooltip = @(__original) function (_desc) {
        local ret = __original(_desc);
        foreach (fila in ret)
            if (typeof fila == "table" && "icon" in fila && fila.icon == "ui/icons/tracking_disabled.png" && typeof fila.text == "string") {
                local i = fila.text.find(" [color");
                if (i != null) fila.text = tr(fila.text.slice(0, i)) + fila.text.slice(i);
            }
        return ret;
    }
});

// Точечные хуки Legends на tooltip_events: ветки, переписанные целиком,
// не попадают под общий враппер Rosetta.
local function traducirTooltipResultado(orig) {
    return function (...) {
        vargv.insert(0, this);
        local res = ::Rosetta.translateTooltip(orig.acall(vargv));
        if (typeof res == "array")
            foreach (e in res)
                if (typeof e == "table" && "text" in e && typeof e.text == "string") e.text = trUI(e.text);
        return res;
    };
}
::mods_hookNewObject("ui/screens/tooltip/tooltip_events", function (o) {
    envuelve(o, "buildTextFromTemplate", @(orig) function (_text, _vars) {
        local t = _text;
        if (typeof t == "string") t = trTexto(t);
        return orig.call(this, t, _vars);
    });
    envuelve(o, "onQueryUIElementTooltipData", traducirTooltipResultado);
    envuelve(o, "onQueryFollowerTooltipData", traducirTooltipResultado);
    envuelve(o, "onQuerySkillTooltipData", @(orig) function (_entityId, _skillId) {
        local r = orig.call(this, _entityId, _skillId);
        if (r != null && r.len() > 0 && "text" in r[0] && typeof r[0].text == "string"
                && ::std.Str.startswith(r[0].text, "Switch to "))
            return ::Rosetta.translateTooltip(r);
        return r;
    });
});

// Заголовки/подзаголовки и имена в экранах Legends (лагерь, город, загрузка).
local function tituloRU(_t) {
    if (typeof _t == "table") {
        foreach (k in ["Title", "SubTitle"])
            if (k in _t && typeof _t[k] == "string") _t[k] = trUI(_t[k]);
    }
    return _t;
}
mod.hook("scripts/states/world/camp_manager", function (q) {
    q.getUIInformation = @(__original) function () { return tituloRU(__original()); }
});
local CAMP = "scripts/ui/screens/world/modules/camp_screen/camp_";
foreach (m in ["commander", "healer", "repair", "workshop"])
    mod.hook(CAMP + m + "_dialog_module", function (q) {
        q.queryLoad = @(__original) function () { return tituloRU(__original()); }
    });
// Создание/зачарование/кухня наследуют queryLoad от общей заготовки.
mod.hookTree(CAMP + "item_creation_dialog_module", function (q) {
    q.queryLoad = @(__original) function () { return tituloRU(__original()); }
});
foreach (m in ["barber", "painter"])
    mod.hook(CAMP + m + "_dialog_module", function (q) {
        q.queryRosterInformation = @(__original) function () { return tituloRU(__original()); }
    });
mod.hookTree("scripts/entity/world/camp/camp_building", function (q) {
    q.getName = @(__original) function () { return tr(__original()); }
    q.getTitle = @(__original) function () { return tr(__original()); }
});
mod.hook("scripts/entity/world/camp/buildings/healer_building", function (q) {
    q.getRoster = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (e in ret)
                if (typeof e == "table" && "Injuries" in e && typeof e.Injuries == "array")
                    foreach (i in e.Injuries)
                        if (typeof i == "table" && "name" in i) i.name = tr(i.name);
        return ret;
    }
});

// Тренировочный зал, барбер, таксидермист, таверна: Legends подменяет
// queryRosterInformation/queryBlueprints/queryData в экземпляре.
local WTS = "ui/screens/world/modules/world_town_screen/";
::mods_hookNewObject(WTS + "town_training_dialog_module", function (o) {
    envuelve(o, "queryRosterInformation", @(f) function () {
        local ret = tituloRU(f.call(this));
        if (typeof ret == "table" && "Roster" in ret && typeof ret.Roster == "array")
            foreach (e in ret.Roster)
                if (typeof e == "table" && "Training" in e && typeof e.Training == "array")
                    foreach (t in e.Training)
                        if (typeof t == "table" && "name" in t) t.name = tr(t.name);
        return ret;
    });
});
foreach (m, fn in {town_barber_dialog_module = "queryRosterInformation", town_taxidermist_dialog_module = "queryBlueprints"})
    ::mods_hookNewObject(WTS + m, function (o) {
        envuelve(o, fn, @(f) function () { return tituloRU(f.call(this)); });
    });
::mods_hookNewObject(WTS + "town_tavern_dialog_module", function (o) {
    envuelve(o, "queryData", @(f) function () {
        local ret = f.call(this);
        if (typeof ret == "table" && "RightInfo" in ret && typeof ret.RightInfo == "string")
            ret.RightInfo = tr(ret.RightInfo);
        return ret;
    });
});

// Экран выбора сценария, имя построения в фойе, прогресс загрузки.
::mods_hookNewObject("states/main_menu_state", function (o) {
    envuelve(o, "scenario_menu_module_onQueryData", @(f) function () {
        local ret = f.call(this);
        if (typeof ret == "array")
            foreach (r in ret)
                if (typeof r == "table")
                    foreach (k in ["name", "description"])
                        if (k in r && typeof r[k] == "string") r[k] = tr(r[k]);
        return ret;
    });
});
::mods_hookNewObject("ui/screens/character/character_screen", function (o) {
    envuelve(o, "queryData", @(f) function () {
        local ret = f.call(this);
        if (typeof ret == "table" && "formationName" in ret && typeof ret.formationName == "string")
            ret.formationName = tr(ret.formationName);
        return ret;
    });
});
::mods_hookNewObject("ui/screens/loading/loading_screen", function (o) {
    envuelve(o, "updateProgress", @(f) function (_text) { return f.call(this, tr(_text)); });
});
mod.hook("scripts/states/world/asset_manager", function (q) {
    q.getRosterDescription = @(__original) function () {
        local ret = __original();
        if (typeof ret == "table" && "TerrainModifiers" in ret && typeof ret.TerrainModifiers == "array")
            foreach (t in ret.TerrainModifiers)
                if (typeof t == "array" && t.len() > 0) t[0] = tr(t[0]);
        return ret;
    }
});

// Название книги навыков складывается из имени книги и группы навыков.
// Сравнения с m.PerkGroupSelection оставляем на английских именах групп.
mod.hookTree("scripts/items/misc/legend_skill_book", function (q) {
    q.getName = @(__original) function () {
        local ret = __original();
        local libro = this.m.BookName, grupo = this.m.PerkGroupSelection;
        if (typeof libro != "string" || typeof grupo != "string" || libro == "" || grupo == "") return ret;
        local ruLibro = tr(libro);
        local ruGrupo = trGrupo(grupo);
        local esperado = libro + " " + grupo;
        if (ret == esperado) return ruLibro + " " + ruGrupo;
        return ret;
    }
});
