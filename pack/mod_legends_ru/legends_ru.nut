// Русские хуки Legends 20.0.10: перевод текстов, которые Legends собирает
// в Squirrel в обход корпуса Rosetta, и имён, генерируемых из Const.
// Подключается из mod_legends_ru.nut в очереди после mod_legends/mod_rosetta.
if (!("Rosetta" in getroottable())) return;

local mod = ::Hooks.getMod("mod_legends_ru");
if (mod == null) return;

local NOMBRES = ::LegendsRu.Nombres;
local GRUPOS = ::LegendsRu.Grupos;
local CASAS = ("Casas" in ::LegendsRu) ? ::LegendsRu.Casas : {};
local CIUDADES = ("Ciudades" in ::LegendsRu) ? ::LegendsRu.Ciudades : {};
local CIUDADES_ORDEN = [];
foreach (en, ru in CIUDADES) CIUDADES_ORDEN.push([en, ru, en.len()]);
CIUDADES_ORDEN.sort(@(x, y) y[2] - x[2]);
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

local function trCasa(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in CASAS) return CASAS[_s];
    return tr(_s);
}

local function esLetraCiudad(_c) {
    return (_c >= 'a' && _c <= 'z') || (_c >= 'A' && _c <= 'Z');
}
local function reemplazaPalabra(_texto, _en, _ru) {
    local ret = "", i = 0, n = _texto.len(), m = _en.len();
    if (m == 0) return _texto;
    while (i <= n - m) {
        local j = _texto.find(_en, i);
        if (j == null) break;
        local antes = j > 0 && esLetraCiudad(_texto[j - 1]);
        local despues = (j + m < n) && esLetraCiudad(_texto[j + m]);
        if (antes || despues) {
            ret += _texto.slice(i, j + 1);
            i = j + 1;
        } else {
            ret += _texto.slice(i, j) + _ru;
            i = j + m;
        }
    }
    return ret + _texto.slice(i);
}
local function trCiudad(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in CIUDADES) return CIUDADES[_s];
    local t = _s;
    if (!tieneCyr(t)) {
        local r = tr(t);
        if (r != t) return r;
    }
    // Заменяем только целые слова, длинные названия раньше коротких:
    // иначе короткое «Sud» («Суд») портит любые английские имена с «Sud».
    foreach (par in CIUDADES_ORDEN)
        t = reemplazaPalabra(t, par[0], par[1]);
    if (t != _s) return t;
    return tr(_s);
}

local function trFaccion(_s) {
    local t = trCasa(_s);
    if (t != _s) return t;
    return trCiudad(_s);
}

// Названия местности в подсказке брата (ключи ::Const.World.TerrainType).
local TERRENOS = {
    Plains = "Равнины",
    Swamp = "Болото",
    Hills = "Холмы",
    Forest = "Лес",
    Mountains = "Горы",
    Farmland = "Фермерские земли",
    Snow = "Снег",
    Tundra = "Тундра",
    Steppe = "Степь",
    Desert = "Пустыня",
    Oasis = "Оазис",
    Badlands = "Пустоши",
    Heath = "Вересковые пустоши",
    SwampForest = "Болотистый лес",
    SwampGreen = "Зелёные топи",
    SnowyForest = "Заснеженный лес",
    AutumnForest = "Осенний лес",
    LeaveForest = "Лиственный лес",
    Urban = "Город",
    Shore = "Берег",
    Ocean = "Океан",
    Impassable = "Непроходимая местность"
};
local function trTerreno(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in TERRENOS) return TERRENOS[_s];
    return tr(_s);
}

// Цитаты в девизах знатных домов: f.setMotto("\"" + motto + "\"").
local function trMotto(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s.len() >= 2 && _s.slice(0, 1) == "\"" && _s.slice(_s.len() - 1) == "\"") {
        local dentro = _s.slice(1, _s.len() - 1);
        local r = tr(dentro);
        if (r != dentro) return "\"" + r + "\"";
    }
    return tr(_s);
}

local function traducirCategoria(_s) {
    if (_s in CATEGORIAS) return CATEGORIAS[_s];
    return trGrupo(_s);
}

// «[color=#0b0084]From the Fast perk group[/color]» и «... profession tree».
local MARCA = "[color=#0b0084]From the ";
// Тот же хвост уже переведённый SSU-русификатором (он правит описания раньше нас).
local MARCA_RU = "[color=#0b0084]Из ";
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

// Обратное соответствие цветовых тегов токенам корпуса. Нужно, когда
// buildTextFromTemplate уже подставил %passive%/%positive% в [color=#...],
// а перевести строку с хвостом «From the …» нужно позже (patchTooltip).
local COLOR_A_TOKEN = {};
if (("UI" in ::Const) && ("Color" in ::Const.UI) && typeof ::Const.UI.Color == "table") {
    foreach (par in [
            ["rune", "RuneColor"],
            ["passive", "Passive"],
            ["active", "Active"],
            ["oneTimeEffect", "OneTimeEffect"],
            ["status", "Status"],
            ["skill", "Skill"],
            ["perk", "Perk"],
            ["positive", "PositiveValue"],
            ["negative", "NegativeValue"],
            ["positiveEvent", "PositiveEventValue"],
            ["negativeEvent", "NegativeEventValue"],
            ["damage", "DamageValue"],
            ["positiveLighter", "PositiveLighter"],
            ["highlightLightBg", "getHighlightLightBackgroundValue"],
            ["highlightDarkBg", "getHighlightDarkBackgroundValue"],
            ["fadeDarkBg", "getFadeDarkBackgroundValue"]]) {
        try {
            if (par[1] in ::Const.UI.Color) {
                local v = ::Const.UI.Color[par[1]];
                if (typeof v == "function") v = v.call(::Const.UI.Color);
                if (typeof v == "string") {
                    local k = v.tolower();
                    if (!(k in COLOR_A_TOKEN)) COLOR_A_TOKEN[k] <- par[0];
                }
            }
        } catch (e) {}
    }
}
local function normalizarColores(_s, _reemplazos) {
    if (typeof _s != "string" || _s.find("[color=") == null) return _s;
    local ret = "", i = 0, n = _s.len();
    while (true) {
        local a = _s.find("[color=", i);
        if (a == null) { ret += _s.slice(i); break; }
        local b = _s.find("]", a + 7);
        if (b == null) { ret += _s.slice(i); break; }
        ret += _s.slice(i, a);
        local val = _s.slice(a + 7, b);
        local clave = val.tolower();
        if (clave in COLOR_A_TOKEN) {
            local tok = COLOR_A_TOKEN[clave];
            ret += "[color=%" + tok + "%]";
            _reemplazos.push([tok, _s.slice(a, b + 1)]);
        } else {
            ret += _s.slice(a, b + 1);
        }
        i = b + 1;
    }
    return ret;
}
local function restaurarColores(_s, _reemplazos) {
    if (typeof _s != "string" || _reemplazos.len() == 0) return _s;
    local ret = _s;
    foreach (par in _reemplazos)
        ret = ::std.Str.replace(ret, "[color=%" + par[0] + "%]", par[1]);
    return ret;
}

// Сырые verbatim-описания начинаются и заканчиваются переводом строки;
// после strip в шаблонах границы теряются — пробуем вариант с \n по краям.
// Своя обрезка границ: глобальный strip() в этой сборке не убирает \n.
local function esEspacio(_c) {
    return _c == ' ' || _c == '\n' || _c == '\r' || _c == '\t';
}
local function recortaBordes(_s) {
    local a = 0, b = _s.len();
    while (a < b && esEspacio(_s[a])) a++;
    while (b > a && esEspacio(_s[b - 1])) b--;
    return _s.slice(a, b);
}
local function trExact(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    try {
        local lang = ::Rosetta.active;
        if (lang == null) lang = "ru";
        if (lang in ::Rosetta.maps) {
            local strs = ::Rosetta.maps[lang].strs;
            if (_s in strs) return strs[_s];
        }
    } catch (e) {}
    return _s;
}

// Заменяет "<число> to <число>" (в т. ч. «-7 to -5», «15% to 20%»,
// «11-13 to 28-33») на «от … до …», сохраняя разметку и знаки.
local function esParteNumero(_c) {
    return (_c >= '0' && _c <= '9') || _c == '-' || _c == '+' || _c == '.' || _c == ',' || _c == '%';
}
local function tieneDigito(_t) {
    for (local k = 0; k < _t.len(); k++)
        if (_t[k] >= '0' && _t[k] <= '9') return true;
    return false;
}
local function trRangosTo(_s) {
    if (typeof _s != "string" || _s.find(" to ") == null) return _s;
    local ret = "", i = 0, n = _s.len();
    while (i < n) {
        local j = _s.find(" to ", i);
        if (j == null) { ret += _s.slice(i); break; }
        local a = j;
        while (a > i && esParteNumero(_s[a - 1])) a--;
        local b = j + 4;
        while (b < n && esParteNumero(_s[b])) b++;
        local izq = _s.slice(a, j), der = _s.slice(j + 4, b);
        if (!tieneDigito(izq) || !tieneDigito(der)) {
            ret += _s.slice(i, j + 4);
            i = j + 4;
            continue;
        }
        ret += _s.slice(i, a) + "от " + izq + " до " + der;
        i = b;
    }
    return ret;
}

// Рекурсивный разбор многострочных подсказок: local-функция в Squirrel
// не видит себя по имени, поэтому объявляем переменную и присваиваем функцию.
// Дальше работаем с нормализованными цветами textoBase: шаблонные правила
// корпуса содержат [color=%positive%], поэтому по исходным hex-тегам они
// никогда не совпали бы. В ответе возвращаем исходные hex-теги.
local trDesc;
trDesc = function(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local reemplazos = [];
    local textoBase = normalizarColores(_s, reemplazos);
    local a = 0, b = textoBase.len();
    while (a < b && esEspacio(textoBase[a])) a++;
    while (b > a && esEspacio(textoBase[b - 1])) b--;
    local medio = textoBase.slice(a, b);
    if (medio != "") {
        local bordes = (a != 0 || b != textoBase.len());
        local variantes = bordes ? [
            "\n" + medio + "\n",
            medio + "\n\n",
            "\n" + medio + "\n\n",
            medio + "\n",
            medio
        ] : [textoBase];
        foreach (cand in variantes) {
            local rex = trExact(cand);
            if (rex != cand) {
                local salida = bordes ? textoBase.slice(0, a) + recortaBordes(rex) + textoBase.slice(b) : rex;
                return restaurarColores(salida, reemplazos);
            }
        }
    }
    // Многострочные подсказки именных предметов: базовая строка + диапазон
    // («Fatigue Weight Penalty: …» / «[color=…][-7 to -5][/color]»).
    if (textoBase.find("\n") != null) {
        local lineas = split(textoBase, "\n");
        local salida = [], cambio = false;
        foreach (ln in lineas) {
            local rl = trDesc(ln);
            if (rl != ln) cambio = true;
            salida.push(rl);
        }
        if (cambio) {
            local unido = "";
            for (local k = 0; k < salida.len(); k++) {
                if (k > 0) unido += "\n";
                unido += salida[k];
            }
            return restaurarColores(unido, reemplazos);
        }
    }
    // Однострочный диапазон (например, «100 / 100 [80 to 100]»).
    local conRangos = trRangosTo(textoBase);
    if (conRangos != textoBase) {
        local r0 = tr(conRangos);
        if (r0 != conRangos) return restaurarColores(r0, reemplazos);
        return restaurarColores(conRangos, reemplazos);
    }
    // Точного совпадения нет — пробуем шаблонные правила Rosetta по
    // нормализованной строке.
    local r = tr(textoBase);
    if (r != textoBase) return restaurarColores(r, reemplazos);
    // В getDefaultTooltip строка «Has ... chance to hit» и хвост «, and ...
    // per tile of distance» склеены из двух отдельных пар корпуса.
    local k = textoBase.find(", and ");
    if (k != null && ::std.Str.endswith(textoBase, " per tile of distance")) {
        local izq = textoBase.slice(0, k), der = textoBase.slice(k);
        local ri = trDesc(izq), rd = trDesc(der);
        if (ri != izq && rd != der) return restaurarColores(ri + rd, reemplazos);
    }
    return _s;
};

local function trTexto(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local i = _s.find(MARCA);
    if (i != null) {
        local cabeza = trDesc(_s.slice(0, i));
        local cola = trColetilla(_s.slice(i));
        return cabeza + cola;
    }
    // SSU-русификатор переводит хвост «From the … profession tree(s)» раньше
    // нашего хука; тогда переводим только заголовок до русского хвоста.
    local j = _s.find(MARCA_RU);
    if (j != null) {
        local cabeza = trDesc(_s.slice(0, j));
        return cabeza + _s.slice(j);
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

// Строки с HTML-разметкой (<span>, <u>, <s>): переводим каждый текстовый
// кусок между тегами. Целиком такие строки не всегда есть в корпусе, а
// шаблоны Rosetta не умеют содержать литеральные «<» и «>».
local HTML_EXTRAS = {
    ["Allowed gathering:"] = "Доступный сбор:",
    ["Allowed gathering"] = "Доступный сбор",
    ["Current biome:"] = "Текущий биом:",
    ["Current biome"] = "Текущий биом"
};
local PREFIJO_CAZA = "Requires Hunting Tier ";
local function trTrozo(_t) {
    local s = recortaBordes(_t);
    if (s == "") return _t;
    local i = _t.find(s);
    if (i == null) i = 0;
    local r = s;
    if (s in HTML_EXTRAS) r = HTML_EXTRAS[s];
    else if (::std.Str.startswith(s, PREFIJO_CAZA))
        r = "Требуется уровень охоты " + s.slice(PREFIJO_CAZA.len());
    else
        r = tr(s);
    return _t.slice(0, i) + r + _t.slice(i + s.len());
}
local function trHTML(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s.find("<") == null) return tr(_s);
    local ret = "", i = 0, n = _s.len();
    while (i < n) {
        local a = _s.find("<", i);
        local b = a == null ? null : _s.find(">", a);
        if (b == null) return ret + trTrozo(_s.slice(i));
        if (a > i) ret += trTrozo(_s.slice(i, a));
        ret += _s.slice(a, b + 1);
        i = b + 1;
    }
    return ret;
}
local function trLineas(_v) {
    if (typeof _v == "string") return trHTML(_v);
    if (typeof _v == "array") {
        local ret = [];
        foreach (x in _v) ret.push(typeof x == "string" ? trHTML(x) : x);
        return ret;
    }
    return _v;
}

// Legends склеивает половины шаблона переговоров: setNegotiationText
// заканчивается на «}», а setNegotiationPayoutText начинается с «{».
// Каждая половина есть в корпусе, но их сумма — нет.
local function traducirPartes(_t) {
    if (typeof _t != "string") return _t;
    // Описания после afterHooks склеены с хвостом «From the ...» и уже
    // прошли strip: переводим такой текст до подстановки %токенов%.
    if (_t.find(MARCA) != null) {
        local td = trTexto(_t);
        if (td != _t) return td;
    }
    local a = _t.find("} {"), b = _t.find("}{");
    local corte = null;
    if (a != null) corte = a + 2;
    if (b != null && (corte == null || b + 1 < corte)) corte = b + 1;
    if (corte == null) return _t;
    local uno = _t.slice(0, corte), dos = _t.slice(corte);
    local t1 = tr(uno), t2 = tr(dos);
    if (t1 != uno && t2 != dos) return t1 + t2;
    return _t;
}
// Переводим только значения описательных переменных шаблонов. Имена
// персонажей и местоимения (name, fullname, randomname, randombrother,
// they_…, their_…, person_… и т. п.) трогать нельзя: иначе наёмник с именем
// «Cook» превращается в «Готовку», а «Stone» — в «Камень».
local VARS_TRADUCIR = {
    settlement = true, direction_settlement = true,
    town = true, townname = true, city = true, citystate = true,
    randomtown = true, randomcitystate = true, nearesttown = true, currenttown = true,
    noblehouse = true, noblehousename = true, randomnoblehouse = true, othernoblehouse = true,
    faction = true, factionfortressname = true,
    region = true, regiontype = true, worldmapregion = true,
    location = true, location1 = true, location2 = true,
    necromancer_location = true, treasure_location = true,
    direction = true, terrain = true,
    item = true, _item = true, itemLower = true, itemText = true,
    weapon = true, armorType = true,
    skill = true, perk = true, effect = true, status = true,
    description = true, objective = true, origin = true, group = true,
    reward = true, reward_advance = true, reward_completion = true,
    compensation = true, newcost = true, newpay = true, oldpay = true,
    cost = true, pay = true, payment = true, price = true,
    modifier = true, modifierPercent = true, optionalModifierText = true, compareText = true
};
local function traducirValorVar(_v) {
    local t = tr(_v);
    if (t != _v) return t;
    if (_v.len() > 16 && ::std.Str.startswith(_v, "[color=") && ::std.Str.endswith(_v, "[/color]")) {
        local i = _v.find("]");
        if (i != null) {
            local dentro = _v.slice(i + 1, _v.len() - 8);
            local td = tr(dentro);
            if (td != dentro) return _v.slice(0, i + 1) + td + "[/color]";
        }
    }
    return _v;
}
// Склейку половин переговоров ставим снаружи позднего враппера Rosetta
// (тот выполняется в очереди Late): иначе широкая шаблонная правило вроде
// «<x:str> on <y:str>» успевает подменить « on » до деления на половины.
// Очередь VeryLate регистрируется в preload-файле до построения корзин.
::LegendsRu.TraducirPartes <- traducirPartes;
::LegendsRu.TraducirValorVar <- traducirValorVar;
::LegendsRu.VarsTraducir <- VARS_TRADUCIR;
::LegendsRu.InstalarPuenteTexto <- function () {
    local anterior = ::buildTextFromTemplate;
    local varsTrad = ::LegendsRu.VarsTraducir;
    ::buildTextFromTemplate = function (_text, _vars) {
        if (typeof _text == "string") _text = ::LegendsRu.TraducirPartes(_text);
        if (typeof _vars == "array") {
            local vars = [];
            foreach (v in _vars) {
                local clave = (typeof v == "array" && v.len() == 2 && typeof v[0] == "string") ? v[0] : "";
                if (typeof v == "array" && v.len() == 2 && typeof v[1] == "string" && v[1] != ""
                        && (clave in varsTrad))
                    vars.push([v[0], ::LegendsRu.TraducirValorVar(v[1])]);
                else
                    vars.push(v);
            }
            _vars = vars;
        }
        return anterior(_text, _vars);
    };
};

// Legends соединяет списки через arrayToText: «A, B and C». Переводим
// элементы и союз, чтобы в HTML-строках не оставалось английского «and».
if (("LegendMod" in ::Const) && ("Language" in ::Const.LegendMod)
        && ("arrayToText" in ::Const.LegendMod.Language)) {
    local arrayToTextOrig = ::Const.LegendMod.Language.arrayToText;
    ::Const.LegendMod.Language.arrayToText = function (_arr, _finalSeparator = "and", _highlight = false) {
        local arr = [];
        foreach (s in _arr) {
            local x = tr(s);
            if (typeof x == "string" && x != "" && x != s) arr.push(x);
            else arr.push(s);
        }
        local sep = _finalSeparator;
        if (sep == "and") sep = "и";
        else if (sep == "or") sep = "или";
        return arrayToTextOrig(arr, sep, _highlight);
    };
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

// Подсказки загрузочного экрана и экрана советов из лагеря хранятся в
// ::Const.TipOfTheDay и читаются напрямую, минуя Rosetta (встречный экран
// склеивает их в одну строку), поэтому переводим сами строки массива.
if (("Const" in getroottable()) && ("TipOfTheDay" in ::Const) && typeof ::Const.TipOfTheDay == "array") {
    local tips = ::Const.TipOfTheDay;
    for (local i = 0; i < tips.len(); i++) {
        if (typeof tips[i] != "string") continue;
        local t = trTexto(tips[i]);
        if (t != tips[i]) tips[i] = t;
    }
}

// Строки экранов встреч (camp encounter) также собираются в Squirrel и
// приходят в UI через getUI...; в отличие от events, Rosetta их не хукает.
mod.hook("scripts/encounters/encounter", function (q) {
    q.getUITitle = @(__original) function () {
        local ret = __original();
        return typeof ret == "string" ? trTexto(ret) : ret;
    };
    q.getUIButtons = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (b in ret)
                if (typeof b == "table" && "text" in b && typeof b.text == "string")
                    b.text = trTexto(b.text);
        return ret;
    };
    q.getUIContent = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (b in ret)
                if (typeof b == "table" && "text" in b && typeof b.text == "string")
                    b.text = trTexto(b.text);
        return ret;
    };
    q.getUIList = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (l in ret)
                if (typeof l == "table") {
                    if ("title" in l && typeof l.title == "string") l.title = trTexto(l.title);
                    if ("items" in l && typeof l.items == "array")
                        foreach (it in l.items)
                            if (typeof it == "table" && "text" in it && typeof it.text == "string")
                                it.text = trTexto(it.text);
                }
        return ret;
    };
});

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
// Сырые описания профессий переводим сразу, пока afterHooks Legends не добавил
// английский хвост «From the … profession tree(s)» (позже его добавит/переведёт
// trTexto, а SSU-русификатор может успеть заменить хвост на русский).
if (("Strings" in ::Const) && ("ProfessionDescription" in ::Const.Strings)
        && typeof ::Const.Strings.ProfessionDescription == "table") {
    local clavesProf = [];
    foreach (k, v in ::Const.Strings.ProfessionDescription)
        if (typeof v == "string") clavesProf.push(k);
    foreach (k in clavesProf) {
        local v = ::Const.Strings.ProfessionDescription[k];
        local t = trTexto(v);
        if (t != v) ::Const.Strings.ProfessionDescription[k] = t;
    }
}
if (("Professions" in ::Legends) && ("ProfessionDefObjects" in ::Legends.Professions)) {
    foreach (k, def in ::Legends.Professions.ProfessionDefObjects)
        if (typeof def == "table" && "Tooltip" in def && typeof def.Tooltip == "string") {
            local t = trTexto(def.Tooltip);
            if (t != def.Tooltip) def.Tooltip = t;
        }
}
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

// Ветки профессий склеивают списки через « and » / « or » до шаблона
// Rosetta: заменяем союзы, чтобы «Leads to ...» и «Locked until ...»
// не оставляли английский союз между русскими названиями.
if (("Professions" in ::Legends) && ("Branches" in ::Legends.Professions)
        && ("getNames" in ::Legends.Professions.Branches)
        && typeof ::Legends.Professions.Branches.getNames == "function") {
    local _getNames = ::Legends.Professions.Branches.getNames;
    ::Legends.Professions.Branches.getNames = function (_professions, _last) {
        local ret = _getNames(_professions, _last);
        if (typeof ret == "string" && typeof _last == "string") {
            if (_last == " and ") ret = ::std.Str.replace(ret, " and ", " и ");
            else if (_last == " or ") ret = ::std.Str.replace(ret, " or ", " или ");
        }
        return ret;
    };
}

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
        if (typeof r == "table") {
            if ("CampAssignment" in r && typeof r.CampAssignment == "table"
                    && "Name" in r.CampAssignment && typeof r.CampAssignment.Name == "string")
                r.CampAssignment.Name = tr(r.CampAssignment.Name);
            if ("CampWorkSpeeds" in r && typeof r.CampWorkSpeeds == "array")
                foreach (s in r.CampWorkSpeeds)
                    if (typeof s == "table" && "Name" in s && typeof s.Name == "string")
                        s.Name = tr(s.Name);
        }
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
    // afterHooks Legends перезаписывают описания шаблонов после нашей
    // загрузки; переводим лениво при каждом запросе к UI.
    envuelve(o, "convertPerksToUIData", @(orig) function () {
        local r = orig.call(this);
        traducirPlantilla(r);
        return r;
    });
    envuelve(o, "convertProfessionsToUIData", @(orig) function () {
        local r = orig.call(this);
        traducirPlantilla(r);
        return r;
    });
});

// Секвит: описания, эффекты и требования наёмных спутников/улучшений
// (retinue_manager.getFollowersForUI и экран покупки лагерных инструментов).
mod.hook("scripts/retinue/follower", function (q) {
    q.getName = @(__original) function () { return tr(__original()); }
    q.getDescription = @(__original) function () { return trDesc(__original()); }
    q.getEffects = @(__original) function () {
        local ret = __original();
        if (typeof ret != "array") return ret;
        local out = [];
        foreach (e in ret) out.push(typeof e == "string" ? tr(e) : e);
        return out;
    }
    q.getRequirements = @(__original) function () {
        local ret = __original();
        if (typeof ret != "array") return ret;
        local out = [];
        foreach (r in ret) {
            if (typeof r == "table") {
                local c = clone r;
                if ("Text" in c && typeof c.Text == "string") c.Text = tr(c.Text);
                out.push(c);
            } else out.push(r);
        }
        return out;
    }
});
::mods_hookBaseClass("retinue/follower", function (o) {
    if (!("getRequirementsForUI" in o)) return;
    local orig = o.getRequirementsForUI;
    o.getRequirementsForUI = function () {
        local ret = orig.call(this);
        if (typeof ret == "array")
            foreach (r in ret)
                if (typeof r == "table" && "Text" in r && typeof r.Text == "string") r.Text = tr(r.Text);
        return ret;
    };
});

// Строки групп навыков в описании персонажа и собранные описания групп.
mod.hook("scripts/skills/backgrounds/character_background", function (q) {
    // Описание профессии приходит из ProfessionDefObjects уже после afterHooks
    // (с хвостом «From the …»), но до подстановки %passive%/%positive%.
    // Переводим здесь, пока цветовые токены ещё на месте.
    q.getProfession = @(__original) function (_profession) {
        local ret = __original(_profession);
        if (typeof ret == "table" && "Tooltip" in ret && typeof ret.Tooltip == "string") {
            local t = trTexto(ret.Tooltip);
            if (t != ret.Tooltip) ret.Tooltip = t;
        }
        return ret;
    }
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
        foreach (fila in ret) {
            if (typeof fila != "table" || typeof fila.text != "string") continue;
            local i = fila.text.find(" [color");
            if (i == null) continue;
            local pref = fila.text.slice(0, i);
            fila.text = trTerreno(pref) + fila.text.slice(i);
        }
        return ret;
    }
    // Прогноз диапазонов характеристик: "88 to 110" в строках с иконками и &nbsp;.
    q.getAttributesTooltip = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (fila in ret)
                if (typeof fila == "table" && "text" in fila && typeof fila.text == "string")
                    fila.text = trRangosTo(fila.text);
        return ret;
    }
});

// Точечные хуки Legends на tooltip_events: ветки, переписанные целиком,
// не попадают под общий враппер Rosetta.
// MSU-подсказки (тултипы кнопок экрана настроек) не входят в корпус Legends,
// поэтому переводим их отдельным словарём.
local TOOLTIPS_MSU = {
    "Cancel": "Отмена",
    "Don't save changes.": "Не сохранять изменения.",
    "Reset": "Сбросить",
    "Resets all settings on this page.": "Сбрасывает все настройки на этой странице.",
    "Apply": "Применить",
    "Save all changes from every page without closing the screen.": "Сохраняет все изменения со всех страниц, не закрывая экран.",
    "Save all changes": "Сохранить все изменения",
    "Save all changes from every page and close the screen.": "Сохраняет все изменения со всех страниц и закрывает экран.",
    "Add": "Добавить",
    "Add another keybind.": "Добавить ещё одну привязку клавиши.",
    "Save": "Сохранить",
    "Save changes.": "Сохранить изменения.",
    "Modify": "Изменить",
    "Modify this keybind.": "Изменить эту привязку клавиши.",
    "Delete": "Удалить",
    "Delete this keybind.": "Удалить эту привязку клавиши."
};
local function traducirTextoMSU(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (_s in TOOLTIPS_MSU) return TOOLTIPS_MSU[_s];
    local limpio = recortaBordes(_s);
    if (limpio in TOOLTIPS_MSU) return TOOLTIPS_MSU[limpio];
    return trUI(_s);
}
local function traducirParametrosTooltip(_res) {
    if (typeof _res != "array") return;
    foreach (e in _res) {
        if (typeof e != "table" || !("param" in e) || typeof e.param != "array") continue;
        foreach (p in e.param) {
            if (typeof p != "array" || p.len() < 2 || typeof p[1] != "string") continue;
            local t = trExact(p[1]);
            if (t != p[1]) p[1] = t;
        }
    }
}
local traducirTituloItem = null;
local function traducirTooltipResultado(orig) {
    return function (...) {
        vargv.insert(0, this);
        local res = orig.acall(vargv);
        traducirParametrosTooltip(res);
        if (typeof res == "array")
            foreach (e in res)
                if (typeof e == "table" && "text" in e && typeof e.text == "string") e.text = traducirTextoMSU(e.text);
        return res;
    };
}
::mods_hookNewObject("ui/screens/tooltip/tooltip_events", function (o) {
    // Legends 20.0.10 в obituary_tooltips.nut объявляет эти функции локально,
    // но вызывает их через this.getObituaryStatTooltip()/this.buildTooltip().
    // Если объектовых методов нет, добавляем их, иначе тултипы павших падают.
    if (!("getObituaryStatTooltip" in o))
        o.getObituaryStatTooltip <- function (_script) {
            if (("Legends" in getroottable()) && ("Obituary" in ::Legends)
                    && ("Tooltip" in ::Legends.Obituary) && (_script in ::Legends.Obituary.Tooltip)) {
                local data = ::Legends.Obituary.Tooltip[_script];
                return [
                    { id = 1, type = "title", text = data[0] },
                    { id = 2, type = "description", text = typeof data[1] == "function" ? data[1]() : data[1] }
                ];
            }
            return null;
        };
    if (!("buildTooltip" in o))
        o.buildTooltip <- function (_skill, _description) {
            return [
                { id = 1, type = "title", text = _skill.getName() },
                { id = 2, type = "description", text = (_description != null) ? _description : _skill.m.Description }
            ];
        };
    // Страховка для тултипа профессии: переводим Tooltip до подстановки токенов.
    envuelve(o, "general_queryUIProfessionTooltipData", @(orig) function (_entityId, _professionId) {
        try {
            local player = ::Tactical.getEntityByID(_entityId);
            if (player != null && player.getBackground() != null) {
                local prof = player.getBackground().getProfession(_professionId);
                if (typeof prof == "table" && "Tooltip" in prof && typeof prof.Tooltip == "string") {
                    local td = trTexto(prof.Tooltip);
                    if (td != prof.Tooltip) prof.Tooltip = td;
                }
            }
        } catch (e) {}
        return orig.call(this, _entityId, _professionId);
    });
    envuelve(o, "buildTextFromTemplate", @(orig) function (_text, _vars) {
        local t = _text;
        if (typeof t == "string") t = trTexto(t);
        return orig.call(this, t, _vars);
    });
    envuelve(o, "onQueryUIElementTooltipData", traducirTooltipResultado);
    envuelve(o, "onQueryFollowerTooltipData", traducirTooltipResultado);
    envuelve(o, "onQueryUIItemTooltipData", @(orig) function (_entityId, _itemId, _itemOwner) {
        local r = orig.call(this, _entityId, _itemId, _itemOwner);
        traducirParametrosTooltip(r);
        if (typeof r == "array" && traducirTituloItem != null)
            foreach (e in r)
                if (typeof e == "table" && "type" in e && e.type == "title"
                        && "text" in e && typeof e.text == "string")
                    e.text = traducirTituloItem(e.text);
        return r;
    });
    if ("onQueryMSUTooltipData" in o)
        envuelve(o, "onQueryMSUTooltipData", traducirTooltipResultado);
    envuelve(o, "onQuerySkillTooltipData", @(orig) function (_entityId, _skillId) {
        local r = orig.call(this, _entityId, _skillId);
        if (typeof r == "array" && r.len() > 0 && typeof r[0] == "table"
                && "text" in r[0] && typeof r[0].text == "string")
            r[0].text = trUI(r[0].text);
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
mod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_main_dialog_module", function (q) {
    q.queryData = @(__original) function () { return tituloRU(__original()); }
});
local CAMP = "scripts/ui/screens/world/modules/camp_screen/camp_";
foreach (m in ["commander", "healer", "repair", "workshop"])
    mod.hook(CAMP + m + "_dialog_module", function (q) {
        q.queryLoad = @(__original) function () { return tituloRU(__original()); }
    });
// Создание/зачарование/кухня наследуют queryLoad от общей заготовки.
mod.hookTree(CAMP + "item_creation_dialog_module", function (q) {
    q.queryLoad = @(__original) function () {
        local ret = __original();
        // JS-экран крафта сравнивает Title с "Crafting", чтобы показать
        // фильтры категорий; сам заголовок переводит словарь D в JS.
        if (typeof ret == "table" && "Title" in ret && ret.Title == "Crafting") {
            if ("SubTitle" in ret && typeof ret.SubTitle == "string") ret.SubTitle = trUI(ret.SubTitle);
            return ret;
        }
        return tituloRU(ret);
    };
});
foreach (m in ["barber", "painter"])
    mod.hook(CAMP + m + "_dialog_module", function (q) {
        q.queryRosterInformation = @(__original) function () { return tituloRU(__original()); }
    });
mod.hookTree("scripts/entity/world/camp/camp_building", function (q) {
    q.getName = @(__original) function () { return tr(__original()); }
    q.getTitle = @(__original) function () { return tr(__original()); }
    q.getDescription = @(__original) function () { return tr(__original()); }
    q.getUpdateText = @(__original) function () {
        local ret = __original();
        return trLineas(ret);
    }
    q.getResults = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (e in ret)
                if (typeof e == "table" && "text" in e && typeof e.text == "string")
                    e.text = trTexto(e.text);
        return ret;
    }
    q.getTooltip = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (e in ret)
                if (typeof e == "table" && "text" in e && typeof e.text == "string")
                    e.text = trHTML(e.text);
        return ret;
    }
});
mod.hook("scripts/entity/world/camp/buildings/gatherer_building", function (q) {
    q.getInfo = @(__original) function () {
        local ret = __original();
        if (typeof ret == "array")
            foreach (i, s in ret)
                if (typeof s == "string") ret[i] = trHTML(s);
        return ret;
    }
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
                        if (typeof t == "table" && "name" in t && typeof t.name == "string") {
                            t.name = trHTML(t.name);
                            // В блоке «Merciless Regimen» текст «Current: …» идёт
                            // отдельным куском между тегами, поэтому trHTML не
                            // находит шаблон целиком — заменяем префикс здесь.
                            local texto = t.name;
                            if (texto.find(">Current: ") != null)
                                t.name = ::std.Str.replace(texto, ">Current: ", ">Сейчас: ");
                        }
        return ret;
    });
});
foreach (m, fn in {town_barber_dialog_module = "queryRosterInformation", town_taxidermist_dialog_module = "queryBlueprints"}) {
    local metodo = fn;
    ::mods_hookNewObject(WTS + m, function (o) {
        envuelve(o, metodo, @(f) function () { return tituloRU(f.call(this)); });
    });
}
::mods_hookNewObject(WTS + "town_tavern_dialog_module", function (o) {
    envuelve(o, "queryData", @(f) function () {
        local ret = f.call(this);
        if (typeof ret == "table" && "RightInfo" in ret && typeof ret.RightInfo == "string")
            ret.RightInfo = tr(ret.RightInfo);
        return ret;
    });
});

// Слухи и выпивка в таверне: intro и шаблон слуха склеиваются до подстановки
// %settlement%/%direction_settlement%, поэтому переводим части до buildText.
local function traducirRumorTaverna(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local marca = "[color=#bcad8c]\"";
    local cierre = "\"[/color]";
    local i = _s.find(marca);
    if (i == null) return trDesc(_s);
    local resto = _s.slice(i + marca.len());
    local j = resto.find(cierre);
    if (j == null) return trDesc(_s);
    local intro = _s.slice(0, i);
    local rumor = resto.slice(0, j);
    local cola = resto.slice(j + cierre.len());
    return trDesc(intro) + marca + trDesc(rumor) + cierre + trDesc(cola);
}
mod.hook("scripts/entity/world/settlements/buildings/tavern_building", function (q) {
    q.buildText = @(__original) function (_text) {
        if (typeof _text == "string") _text = traducirRumorTaverna(_text);
        return __original(_text);
    }
    q.getRumor = @(__original) function (_isPaidFor = false) {
        local ret = __original(_isPaidFor);
        if (typeof ret == "string") {
            local td = trDesc(ret);
            if (td != ret) return td;
        }
        return ret;
    }
    q.getDrinkResult = @(__original) function () {
        local ret = __original();
        if (typeof ret == "table") {
            if ("Intro" in ret && typeof ret.Intro == "string") ret.Intro = trDesc(ret.Intro);
            if ("Result" in ret && typeof ret.Result == "array")
                foreach (e in ret.Result)
                    if (typeof e == "table" && "Text" in e && typeof e.Text == "string")
                        e.Text = trTexto(e.Text);
        }
        return ret;
    }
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
                if (typeof t == "array" && t.len() > 0) t[0] = trTerreno(t[0]);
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
    // В строке «Reading this will allow the user to learn [color=%negative%]Spear[/color]
    // perk group» Rosetta сохраняет захваченное имя группы как есть; заменяем
    // его на русское до перевода, не меняя m.PerkGroupSelection (по нему идут сравнения).
    q.getTooltip = @(__original) function () {
        local ret = __original();
        local grupo = this.m.PerkGroupSelection;
        if (typeof ret == "array" && typeof grupo == "string" && grupo != "") {
            local ruGrupo = trGrupo(grupo);
            if (ruGrupo != grupo) {
                local needle = "[color=%negative%]" + grupo + "[/color] perk group";
                local repl = "[color=%negative%]" + ruGrupo + "[/color] perk group";
                foreach (e in ret)
                    if (typeof e == "table" && "text" in e && typeof e.text == "string"
                            && e.text.find(needle) != null)
                        e.text = ::std.Str.replace(e.text, needle, repl);
            }
        }
        return ret;
    }
});

// Знатные дома и их девизы: массивы Legends читаются напрямую, минуя
// Rosetta, поэтому переводим и сами массивы при загрузке, и данные экрана
// «Фракции и отношения» (в старых сохранениях имена остались английскими).
local traducirMottos;
traducirMottos = function (_o, _depth = 0) {
    if (_depth > 6) return;
    if (typeof _o == "table") {
        foreach (_k, v in _o) {
            if (_k == "Mottos" && typeof v == "array") {
                for (local i = 0; i < v.len(); i++)
                    if (typeof v[i] == "string") v[i] = tr(v[i]);
            } else if (typeof v == "table") {
                traducirMottos(v, _depth + 1);
            } else if (typeof v == "array") {
                traducirMottos(v, _depth + 1);
            }
        }
    } else if (typeof _o == "array") {
        foreach (v in _o)
            if (typeof v == "table" || typeof v == "array") traducirMottos(v, _depth + 1);
    }
}
if (("Strings" in ::Const) && ("NobleHouseNames" in ::Const.Strings) && typeof ::Const.Strings.NobleHouseNames == "array") {
    local casas = ::Const.Strings.NobleHouseNames;
    for (local i = 0; i < casas.len(); i++)
        if (typeof casas[i] == "string") casas[i] = trCasa(casas[i]);
}
if (("Strings" in ::Const) && ("CityStateNames" in ::Const.Strings) && typeof ::Const.Strings.CityStateNames == "array") {
    local ciudades = ::Const.Strings.CityStateNames;
    for (local i = 0; i < ciudades.len(); i++)
        if (typeof ciudades[i] == "string") ciudades[i] = trCiudad(ciudades[i]);
}
// Названия регионов на карте мира (native World.spawnRegionText получает их
// прямо из этого массива); заодно русские имена достаются контрактам.
if (("Strings" in ::Const) && ("TerrainRegionNames" in ::Const.Strings) && typeof ::Const.Strings.TerrainRegionNames == "array") {
    foreach (lista in ::Const.Strings.TerrainRegionNames) {
        if (typeof lista != "array") continue;
        for (local i = 0; i < lista.len(); i++)
            if (typeof lista[i] == "string") lista[i] = tr(lista[i]);
    }
}
// Legends перезаписывает английскими значениями массивы описаний местности,
// которые базовая игра читает напрямую, минуя Rosetta. В частности, тултип
// локации склеивает «Это место находится » + TerrainAlternative[тип], из-за
// чего на экран попадало «... on a hill». Переводим элементы на месте.
local function traducirArrayStrings(_arr) {
    if (typeof _arr != "array") return;
    for (local i = 0; i < _arr.len(); i++) {
        if (typeof _arr[i] != "string" || _arr[i] == "") continue;
        local r = tr(_arr[i]);
        if (r != _arr[i]) _arr[i] = r;
    }
}
if ("Strings" in ::Const) {
    local strings = ::Const.Strings;
    if (("PerkName" in strings) && typeof strings.PerkName == "table"
            && ("Indomitable" in strings.PerkName))
        strings.PerkName.Indomitable = "Несгибаемая воля";
    // Описание перка Captain осталось в базовой русификации английским,
    // а Legends своё описание для него закомментировала.
    if (("PerkDescription" in strings) && typeof strings.PerkDescription == "table") {
        local capDesc = "Используйте сержанта на поле боя как продолжение своего командования и чтобы держать всех в повиновении. Союзники в радиусе 5 клеток и менее получают [color=%positive%]15%[/color] решимости этого персонажа в качестве бонуса к своей, но не выше самой решимости этого персонажа.\n\nНе складывается; бонус применяет сержант с наибольшей решимостью.";
        strings.PerkDescription.Captain = capDesc;
        if (("Perks" in ::Const) && ("PerkDefObjects" in ::Const.Perks)
                && ("Legends" in getroottable()) && ("Perk" in ::Legends)
                && ("Captain" in ::Legends.Perk)
                && (::Legends.Perk.Captain in ::Const.Perks.PerkDefObjects)) {
            local def = ::Const.Perks.PerkDefObjects[::Legends.Perk.Captain];
            if (typeof def == "table") def.Tooltip = capDesc;
        }
    }
    if (("Terrain" in strings) && typeof strings.Terrain == "array")
        traducirArrayStrings(strings.Terrain);
    if (("TerrainAlternative" in strings) && typeof strings.TerrainAlternative == "array")
        traducirArrayStrings(strings.TerrainAlternative);
    if (("TerrainShort" in strings) && typeof strings.TerrainShort == "array")
        traducirArrayStrings(strings.TerrainShort);
    if (("Tactical" in strings) && typeof strings.Tactical == "table"
            && ("TerrainDescription" in strings.Tactical)
            && typeof strings.Tactical.TerrainDescription == "array")
        traducirArrayStrings(strings.Tactical.TerrainDescription);
}
// Заголовки сравнения слоёв брони окрашиваются highlightForLightBackground()
// до попадания в Rosetta, поэтому переводим исходную строку точной парой
// до оборачивания её в цветовой тег.
if (("Legends" in getroottable()) && ("Text" in ::Legends) && typeof ::Legends.Text == "table"
        && ("highlightForLightBackground" in ::Legends.Text)
        && typeof ::Legends.Text.highlightForLightBackground == "function") {
    local _highlight = ::Legends.Text.highlightForLightBackground;
    ::Legends.Text.highlightForLightBackground = function (_text) {
        if (typeof _text == "string") {
            local t = trExact(_text);
            if (t != _text) _text = t;
        }
        return _highlight(_text);
    };
}
mod.hook("scripts/states/world_state", function (q) {
    q.onDeserialize = @(__original) function (_in) {
        __original(_in);
        try {
            if (typeof this.m.Regions == "array")
                foreach (r in this.m.Regions)
                    if (typeof r == "table" && "Name" in r && typeof r.Name == "string")
                        r.Name = tr(r.Name);
        } catch (e) {}
    }
});

// Причины выбытия («Судьба») в списке павших: Legends хранит английские
// строки FateText в KilledBy. Переводим сами массивы FateText, обёртку
// addFallen и старые записи сохранений при десериализации статистики.
if (("Legends" in getroottable()) && ("Obituary" in ::Legends) && ("FateText" in ::Legends.Obituary)) {
    local ft = ::Legends.Obituary.FateText;
    foreach (k in ["PositiveMessages", "NegativeMessages"]) {
        if ((k in ft) && typeof ft[k] == "array") {
            local arr = ft[k];
            for (local i = 0; i < arr.len(); i++)
                if (typeof arr[i] == "string") arr[i] = trDesc(arr[i]);
        }
    }
    if (("BackgroundMessages" in ft) && typeof ft.BackgroundMessages == "table") {
        foreach (_id, entry in ft.BackgroundMessages) {
            if (typeof entry != "table") continue;
            if ("pos" in entry && typeof entry.pos == "string") entry.pos = trDesc(entry.pos);
            if ("neg" in entry && typeof entry.neg == "string") entry.neg = trDesc(entry.neg);
        }
    }
}
if (("Legends" in getroottable()) && ("addFallen" in ::Legends) && typeof ::Legends.addFallen == "function") {
    local _addFallen = ::Legends.addFallen;
    ::Legends.addFallen = function (_bro, _cause) {
        if (typeof _cause == "string") _cause = trDesc(_cause);
        return _addFallen(_bro, _cause);
    };
}
local function traducirCaidas(_arr) {
    if (typeof _arr != "array") return;
    foreach (f in _arr)
        if (typeof f == "table" && "KilledBy" in f && typeof f.KilledBy == "string")
            f.KilledBy = trDesc(f.KilledBy);
}
::mods_hookNewObject("statistics/statistics_manager", function (o) {
    envuelve(o, "addFallen", @(orig) function (_entry) {
        if (typeof _entry == "table" && "KilledBy" in _entry && typeof _entry.KilledBy == "string")
            _entry.KilledBy = trDesc(_entry.KilledBy);
        return orig.call(this, _entry);
    });
    envuelve(o, "getFallen", @(orig) function () {
        local ret = orig.call(this);
        traducirCaidas(ret);
        return ret;
    });
    envuelve(o, "onDeserialize", @(orig) function (_in) {
        local ret = orig.call(this, _in);
        try {
            if (("m" in this) && typeof this.m == "table" && ("Fallen" in this.m))
                traducirCaidas(this.m.Fallen);
        } catch (e) {}
        return ret;
    });
});
if (("FactionNobleTraitConfig" in ::Const) && typeof ::Const.FactionNobleTraitConfig == "table") {
    foreach (_k, cfg in ::Const.FactionNobleTraitConfig) {
        if (typeof cfg == "table" && "Name" in cfg && typeof cfg.Name == "string")
            cfg.Name = tr(cfg.Name);
    }
    traducirMottos(::Const.FactionNobleTraitConfig);
}
if (("FactionArchetypes" in ::Const) && typeof ::Const.FactionArchetypes == "array")
    traducirMottos(::Const.FactionArchetypes);
mod.hook("scripts/ui/screens/world/world_relations_screen", function (q) {
    q.convertFactionsToUIData = @(__original) function () {
        local ret = __original();
        if (typeof ret != "table") return ret;
        foreach (k in ["BusinessReputation", "MoralReputation"])
            if (k in ret && typeof ret[k] == "string") ret[k] = tr(ret[k]);
        if ("Factions" in ret && typeof ret.Factions == "array")
            foreach (f in ret.Factions) {
                if (typeof f != "table") continue;
                if ("Name" in f && typeof f.Name == "string") f.Name = trFaccion(f.Name);
                if ("Motto" in f && typeof f.Motto == "string") f.Motto = trMotto(f.Motto);
                if ("Relation" in f && typeof f.Relation == "string") f.Relation = tr(f.Relation);
                if ("Description" in f && typeof f.Description == "string") f.Description = tr(f.Description);
                if ("Traits" in f && typeof f.Traits == "array")
                    foreach (t in f.Traits)
                        if (typeof t == "table" && "Name" in t && typeof t.Name == "string") t.Name = tr(t.Name);
            }
        return ret;
    }
});

// Имена фракций в старых сохранениях (до перевода массивов
// CityStateNames/NobleHouseNames при загрузке).
mod.hookTree("scripts/factions/faction", function (q) {
    q.getName = @(__original) function () { return trFaccion(__original()); }
});

// Описания поселений (в т. ч. новых деревень Legends) для экрана города/порта.
mod.hookTree("scripts/entity/world/settlement", function (q) {
    q.getDescription = @(__original) function () { return trDesc(__original()); }
    q.getUIDescription = @(__original) function () { return trDesc(__original()); }
});
// Название поселения на карте: Legends.setSize пишет в метку m.Name
// напрямую, минуя getName() с переводом Rosetta.
mod.hook("scripts/entity/world/settlement", function (q) {
    q.setSize = @(__original) function (_v) {
        __original(_v);
        try {
            if (this.hasLabel("name"))
                this.getLabel("name").Text = this.getName();
        } catch (e) {}
    }
});

// Пристройки Legends собирают имя как <русское имя> + английский суффикс
// статуса (« (Ruins)» / « (Abandoned)»); переводим суффикс, не меняя
// внутреннее состояние m.IsActive/m.IsAbandoned.
local ESTADOS_ADJUNTOS = {
    [" (Abandoned)"] = " (Заброшено)",
    [" (Ruins)"] = " (Руины)"
};
mod.hookTree("scripts/entity/world/attached_location", function (q) {
    q.getName = @(__original) function () {
        local ret = __original();
        if (typeof ret != "string" || ret == "") return ret;
        foreach (sufijo, ru in ESTADOS_ADJUNTOS) {
            if (::std.Str.endswith(ret, sufijo))
                return tr(ret.slice(0, ret.len() - sufijo.len())) + ru;
        }
        local t = tr(ret);
        return t != ret ? t : ret;
    };
});

// Заголовок и подзаголовок паузы/лагеря. Логику Legends про «PAUSED» и
// «ENCAMPED» повторяем до перевода: её хук узнаёт английские строки, поэтому
// переводим уже готовые значения и передаём их дальше (условия Legends на
// русских строках не сработают и они уйдут в базовый showMessage как есть).
local function trLineaPausa(_s) {
    if (typeof _s != "string") return _s;
    local t = tr(_s);
    if (t == _s) {
        if (_s == "(Press Spacebar)") return "(Нажмите пробел)";
        if (_s == "PAUSED") return "ПАУЗА";
        if (_s == "ENCAMPED") return "В ЛАГЕРЕ";
    }
    return t;
}
mod.hook("scripts/ui/screens/world/modules/topbar/world_screen_topbar_daytime_module", function (q) {
    q.showMessage = @(__original) function (_primary, _secondary) {
        local p = _primary;
        local secVacia = (typeof _secondary == "array" || typeof _secondary == "string") && _secondary.len() == 0;
        if (p == "ENCAMPED" && secVacia) {
            _secondary = [];
            p = "В ЛАГЕРЕ";
            return __original(p, _secondary);
        }
        if (p == "PAUSED" && _secondary == "(Press Spacebar)") {
            local sec = [];
            sec.push("(Нажмите пробел)");
            if (::World.Camp.isCamping()) {
                local updates = ::World.Camp.getLastCampingUpdateText();
                if (typeof updates == "array")
                    foreach (x in updates) sec.push(trLineaPausa(x));
                p = "В ЛАГЕРЕ\n(ПАУЗА)";
            } else {
                p = "ПАУЗА";
            }
            return __original(p, sec);
        }
        p = trLineaPausa(p);
        if (typeof _secondary == "string") {
            _secondary = trLineaPausa(_secondary);
        } else if (typeof _secondary == "array") {
            local arr = [];
            foreach (x in _secondary) arr.push(trLineaPausa(x));
            _secondary = arr;
        }
        return __original(p, _secondary);
    }
});

// Именные доспехи/шлемы собирают имя из префикса и элемента NameList
// («Grim Splendor»); целиком такая строка в корпусе не встречается.
local function tieneLatino(_s) {
    local n = _s.len();
    for (local i = 0; i < n; i++) {
        local c = _s[i];
        if (c < 0) c += 256;
        if ((c >= 65 && c <= 90) || (c >= 97 && c <= 122)) return true;
    }
    return false;
}
local TR_1 = {
    ["a"] = "а", ["b"] = "б", ["c"] = "к", ["d"] = "д", ["e"] = "е",
    ["f"] = "ф", ["g"] = "г", ["h"] = "х", ["i"] = "и", ["j"] = "дж",
    ["k"] = "к", ["l"] = "л", ["m"] = "м", ["n"] = "н", ["o"] = "о",
    ["p"] = "п", ["q"] = "к", ["r"] = "р", ["s"] = "с", ["t"] = "т",
    ["u"] = "у", ["v"] = "в", ["w"] = "в", ["x"] = "кс", ["y"] = "и",
    ["z"] = "з",
    ["A"] = "А", ["B"] = "Б", ["C"] = "К", ["D"] = "Д", ["E"] = "Е",
    ["F"] = "Ф", ["G"] = "Г", ["H"] = "Х", ["I"] = "И", ["J"] = "Дж",
    ["K"] = "К", ["L"] = "Л", ["M"] = "М", ["N"] = "Н", ["O"] = "О",
    ["P"] = "П", ["Q"] = "К", ["R"] = "Р", ["S"] = "С", ["T"] = "Т",
    ["U"] = "У", ["V"] = "В", ["W"] = "В", ["X"] = "Кс", ["Y"] = "И",
    ["Z"] = "З"
};
local TR_2 = {
    ["sh"] = "ш", ["ch"] = "ч", ["th"] = "т", ["kh"] = "х", ["zh"] = "ж",
    ["ts"] = "ц", ["ya"] = "я", ["yu"] = "ю", ["yo"] = "ё", ["ye"] = "е",
    ["ph"] = "ф", ["ck"] = "к", ["ou"] = "у", ["qu"] = "кв",
    ["Sh"] = "Ш", ["Ch"] = "Ч", ["Th"] = "Т", ["Kh"] = "Х", ["Zh"] = "Ж",
    ["Ts"] = "Ц", ["Ya"] = "Я", ["Yu"] = "Ю", ["Yo"] = "Ё", ["Ye"] = "Е",
    ["Ph"] = "Ф", ["Ck"] = "К", ["Ou"] = "У", ["Qu"] = "Кв"
};
local TR_3 = { ["sch"] = "щ", ["Sch"] = "Щ" };
local function transliterarNombre(_s) {
    local salida = "", i = 0, n = _s.len();
    while (i < n) {
        local c = _s[i];
        if (c < 0) c += 256;
        if (c < 128) {
            if (i + 2 < n) {
                local tri = _s.slice(i, i + 3);
                if (tri in TR_3) { salida += TR_3[tri]; i += 3; continue; }
            }
            if (i + 1 < n) {
                local di = _s.slice(i, i + 2);
                if (di in TR_2) { salida += TR_2[di]; i += 2; continue; }
            }
            local uno = _s.slice(i, i + 1);
            if (uno in TR_1) { salida += TR_1[uno]; i++; continue; }
        }
        salida += _s.slice(i, i + 1);
        i++;
    }
    return salida;
}
local function traducirTokenNombre(_tok, _translit) {
    if (typeof _tok != "string" || _tok == "" || !tieneLatino(_tok)) return _tok;
    local r = trExact(_tok);
    if (r != _tok) return r;
    local raiz = _tok;
    local posesivo = false;
    if (::std.Str.endswith(raiz, "'s") || ::std.Str.endswith(raiz, "’s")) {
        raiz = raiz.slice(0, raiz.len() - 2);
        posesivo = true;
    }
    if (raiz != "" && raiz != _tok) {
        local rb = trExact(raiz);
        if (rb != raiz) return posesivo ? rb + "а" : rb;
    }
    if (_translit) {
        local rt = transliterarNombre(raiz);
        if (rt != raiz) return posesivo ? rt + "а" : rt;
    }
    return _tok;
}
local function traducirFraseNombre(_s, _translit) {
    if (typeof _s != "string" || _s == "") return _s;
    local partes = split(_s, " ");
    local salida = "";
    for (local i = 0; i < partes.len(); i++) {
        if (i > 0) salida += " ";
        salida += traducirTokenNombre(partes[i], _translit);
    }
    return salida;
}
local traducirNombrePartes;
traducirNombrePartes = function(_m, _ret) {
    if (typeof _ret != "string" || _ret == "") return _ret;
    local t = _ret;
    // Английское имя/прозвище в хвосте скобок: «Кожа спиритиста (Alarich Tri Paalcha)».
    if (::std.Str.endswith(t, ")")) {
        local abre = null, pos = 0;
        while (true) {
            local k = t.find("(", pos);
            if (k == null) break;
            abre = k;
            pos = k + 1;
        }
        if (abre != null && abre + 1 < t.len()) {
            local principal = t.slice(0, abre);
            local dentro = t.slice(abre + 1, t.len() - 1);
            if (dentro == "Runed") dentro = "с рунами";
            else if (dentro == "Consumed") dentro = "использовано";
            else if (tieneLatino(dentro)) {
                local ruDentro = traducirFraseNombre(dentro, true);
                if (ruDentro != dentro) dentro = ruDentro;
            }
            local tieneLista = typeof _m == "table" && (("NameList" in _m) || ("PrefixList" in _m));
            if (tieneLatino(principal) || tieneLista) {
                local fin = principal.len();
                while (fin > 0 && principal[fin - 1] == ' ') fin--;
                local nucleo = principal.slice(0, fin);
                local espacio = principal.slice(fin);
                if (nucleo != "" && (tieneLatino(nucleo) || tieneLista)) {
                    local ruNucleo = traducirNombrePartes(_m, nucleo);
                    if (ruNucleo != nucleo) nucleo = ruNucleo;
                }
                return nucleo + espacio + "(" + dentro + ")";
            }
            return principal + "(" + dentro + ")";
        }
    }
    if (typeof _m == "table") {
        if (("NameList" in _m) && typeof _m.NameList == "array") {
            local nombres = [];
            foreach (entry in _m.NameList)
                if (typeof entry == "string" && entry != "") nombres.push(entry);
            nombres.sort(@(a, b) b.len() - a.len());
            foreach (entry in nombres) {
                if (!::std.Str.endswith(t, entry)) continue;
                local r = tr(entry);
                if (r != entry) {
                    t = t.slice(0, t.len() - entry.len()) + r;
                    break;
                }
            }
        }
        if (("PrefixList" in _m) && typeof _m.PrefixList == "array") {
            local prefijos = [];
            foreach (entry in _m.PrefixList)
                if (typeof entry == "string" && entry != "") prefijos.push(entry);
            prefijos.sort(@(a, b) b.len() - a.len());
            foreach (entry in prefijos) {
                if (!::std.Str.startswith(t, entry)) continue;
                local r = tr(entry);
                if (r != entry) {
                    t = r + t.slice(entry.len());
                    break;
                }
            }
        }
    }
    if (t != _ret) return t;
    local rex = trExact(_ret);
    if (rex != _ret) return rex;
    // Фолбэк для имён без полного совпадения с NameList: переводим
    // английский хвост из 1-4 слов по точной карте Rosetta.
    local partes = split(_ret, " ");
    if (partes.len() >= 2) {
        local maxPalabras = partes.len() - 1;
        if (maxPalabras > 4) maxPalabras = 4;
        for (local n = maxPalabras; n >= 1; n--) {
            local inicio = partes.len() - n;
            local sufijo = "";
            for (local i = inicio; i < partes.len(); i++) {
                if (i > inicio) sufijo += " ";
                sufijo += partes[i];
            }
            local ru = trExact(sufijo);
            if (ru != sufijo) {
                local prefijo = "";
                for (local i = 0; i < inicio; i++) {
                    if (i > 0) prefijo += " ";
                    prefijo += partes[i];
                }
                return prefijo + (inicio > 0 ? " " : "") + ru;
            }
        }
    }
    local r = tr(_ret);
    if (r != _ret) return r;
    return t;
};
local function normalizarNombreItem(_item) {
    if (typeof _item != "table" || !("m" in _item) || typeof _item.m != "table") return;
    if (!("Name" in _item.m) || typeof _item.m.Name != "string" || _item.m.Name == "") return;
    local tieneLista = ("NameList" in _item.m) && typeof _item.m.NameList == "array";
    if (!tieneLista && !(tieneCyr(_item.m.Name) && tieneLatino(_item.m.Name))) return;
    local r = traducirNombrePartes(_item.m, _item.m.Name);
    if (r != _item.m.Name) _item.m.Name = r;
}
traducirTituloItem = function(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    if (tieneCyr(_s) && tieneLatino(_s)) return traducirNombrePartes(null, _s);
    if (!tieneCyr(_s)) {
        local r = trExact(_s);
        if (r != _s) return r;
        if (_s.find("(") != null) return traducirNombrePartes(null, _s);
    }
    return _s;
};

// Составные названия и описания слоёной брони/шлемов.
// Прямые mod.hook на базовые классы: hookTree мог не застать уже
// зарегистрированные потомки (именные слои загружаются Legends заранее).
foreach (clase in ["scripts/items/legend_armor/legend_armor", "scripts/items/legend_helmets/legend_helmet"])
    mod.hook(clase, function (q) {
        q.makeName = @(__original) function () {
            local ret = __original();
            if (typeof ret == "string") {
                ret = traducirNombrePartes(this.m, ret);
                ret = ::std.Str.replace(ret, " on ", " поверх ");
                ret = ::std.Str.replace(ret, "(Runed)", "(с рунами)");
            }
            return ret;
        }
    });
foreach (clase in ["scripts/items/legend_armor/legend_armor_upgrade", "scripts/items/legend_helmets/legend_helmet_upgrade"])
    mod.hook(clase, function (q) {
        q.getArmorDescription = @(__original) function () {
            return tr(__original());
        }
    });

// Заголовки Jimmys Tooltips обёрнуты в [u][size=14]…[/size][/u],
// поэтому переводим текст внутри тегов, сохраняя разметку.
local function trTituloJimmy(_s) {
    local pre = "[u][size=14]", post = "[/size][/u]";
    if (::std.Str.startswith(_s, pre) && ::std.Str.endswith(_s, post)) {
        local inner = _s.slice(pre.len(), _s.len() - post.len());
        local t = tr(inner);
        if (t != inner) return pre + t + post;
    }
    return _s;
}
// Список иммунитетов Jimmy's Tooltips раскрашивает первую букву каждого
// названия ([color=%negative%]P[/color]oison), поэтому целиком строка не
// находит пару в корпусе. Снимаем теги, переводим имена и возвращаем букву.
local INMUNIDADES_RU = {
    "Bleeding": "Кровотечение",
    "Damage Reflection": "Отражение урона",
    "Daze": "Выбит дух",
    "Disarm": "Обезоруживание",
    "Fire": "Огонь",
    "Headshots": "Попадания в голову",
    "Knockback": "Отбрасывание",
    "Overwhelm": "Подавление",
    "Poison": "Яд",
    "Root": "Корни",
    "Rotation": "Перестановка",
    "Stun": "Оглушение",
    "Surrounding": "Окружение",
    "Taunt": "Провокация"
};
local function traducirInmunidadesJimmy(e) {
    if (typeof e != "table" || !("text" in e) || typeof e.text != "string") return;
    local esInm = ("id" in e && e.id == 199) || ("icon" in e && e.icon == "ui/icons/immunity.png");
    if (!esInm) return;
    local limpio = e.text;
    while (true) {
        local a = limpio.find("[color=");
        if (a == null) break;
        local b = limpio.find("]", a);
        if (b == null) break;
        limpio = limpio.slice(0, a) + limpio.slice(b + 1);
    }
    limpio = ::std.Str.replace(limpio, "[/color]", "");
    local salida = "", cambios = 0;
    foreach (p in split(limpio, ", ")) {
        local nombre = recortaBordes(p);
        if (nombre == "") continue;
        local ru = nombre;
        if (nombre in INMUNIDADES_RU) {
            ru = INMUNIDADES_RU[nombre];
            cambios++;
        } else {
            local t = tr(nombre);
            if (t != nombre) { ru = t; cambios++; }
        }
        if (salida != "") salida += ", ";
        local b0 = ru[0];
        if (b0 < 0) b0 += 256;
        local n = (b0 >= 0xC0) ? 2 : 1;
        if (n > ru.len()) n = ru.len();
        salida += "[color=%negative%]" + ru.slice(0, n) + "[/color]" + ru.slice(n);
    }
    if (cambios > 0) e.text = salida;
}
if (("JimmysTooltips" in ::Legends) && ("modTacticalTooltip" in ::Legends.JimmysTooltips)
        && typeof ::Legends.JimmysTooltips.modTacticalTooltip == "function") {
    local _modTooltip = ::Legends.JimmysTooltips.modTacticalTooltip;
    ::Legends.JimmysTooltips.modTacticalTooltip = function (_tooltip, _targetedWithSkill, _entity) {
        local ret = _modTooltip(_tooltip, _targetedWithSkill, _entity);
        if (typeof ret == "array")
            foreach (e in ret)
                if (typeof e == "table" && "text" in e && typeof e.text == "string") {
                    e.text = trTituloJimmy(e.text);
                    traducirInmunidadesJimmy(e);
                }
        return ret;
    };
}

// Хуки item.getName/onDeserialize/setName зарегистрированы в preload
// (mod_legends_ru.nut), чтобы hookTree успел до загрузки классов предметов.
// Здесь только тела обработчиков: Base-классы держат собственные копии
// методов, поэтому обычный mod.hook на scripts/items/item их не затрагивал.
::LegendsRu.FuncionesItem <- {
    GetName = function (_item, _ret) {
        if (typeof _item != "table" || typeof _item.m != "table" || typeof _ret != "string")
            return _ret;
        local tieneLista = ("NameList" in _item.m);
        if (!tieneLista && !(tieneCyr(_ret) && tieneLatino(_ret))) return _ret;
        local res = traducirNombrePartes(_item.m, _ret);
        if (res != _ret) {
            _item.m.Name = res;
            return res;
        }
        return _ret;
    },
    OnDeserialize = function (_item) {
        normalizarNombreItem(_item);
    },
    SetName = function (_item) {
        normalizarNombreItem(_item);
    }
};
// Квестовые предметы в описаниях контрактов (выделены синим) берутся из
// массивов StolenItemNames/Items и попадают в шаблон через format(), минуя
// Rosetta. Переводим сами массивы до выбора предмета, а для старых сейвов
// заменяем уже сохранённое английское имя в описании и флаге контракта.
local function traducirFlagYDescripcionDeContrato(_m, _flag) {
    if (typeof _m != "table" || !("Flags" in _m) || _m.Flags == null) return;
    try {
        if (!_m.Flags.has(_flag)) return;
        local valor = _m.Flags.get(_flag);
        if (typeof valor != "string" || valor == "") return;
        local ru = tr(valor);
        if (ru == valor) return;
        _m.Flags.set(_flag, ru);
        if (("Description" in _m) && typeof _m.Description == "string" && _m.Description != "") {
            local cambiado = ::std.Str.replace(_m.Description, valor, ru);
            if (cambiado != _m.Description) _m.Description = cambiado;
        }
    } catch (e) {}
}
mod.hook("scripts/contracts/contracts/return_item_contract", function (q) {
    q.create = @(__original) function () {
        __original();
        if (typeof this.m == "table" && ("StolenItemNames" in this.m))
            traducirArrayStrings(this.m.StolenItemNames);
    };
    q.getDescription = @(__original) function () {
        traducirFlagYDescripcionDeContrato(this.m, "Item");
        return __original();
    };
    q.onDeserialize = @(__original) function (_in) {
        local ret = __original(_in);
        traducirFlagYDescripcionDeContrato(this.m, "Item");
        return ret;
    };
});
mod.hook("scripts/contracts/contracts/obtain_item_contract", function (q) {
    q.create = @(__original) function () {
        __original();
        if (typeof this.m == "table" && ("Items" in this.m))
            traducirArrayStrings(this.m.Items);
    };
    q.getDescription = @(__original) function () {
        traducirFlagYDescripcionDeContrato(this.m, "ItemName");
        return __original();
    };
    q.onDeserialize = @(__original) function (_in) {
        local ret = __original(_in);
        traducirFlagYDescripcionDeContrato(this.m, "ItemName");
        return ret;
    };
});

// Категории оружия в подсказке предмета («Mace/Mace, Two-Handed»):
// Legends/MSU склеивают m.Categories из типов и рук, поэтому строки
// целиком нет в корпусе. Переводим каждый тип и согласуем форму рук.
local TIPOS_ARMA = {
    Axe = ["Топор", "m"],
    Bow = ["Лук", "m"],
    Cleaver = ["Тесак", "m"],
    Crossbow = ["Арбалет", "m"],
    Dagger = ["Кинжал", "m"],
    Firearm = ["Огнестрельное оружие", "n"],
    Flail = ["Цеп", "m"],
    Hammer = ["Молот", "m"],
    Mace = ["Булава", "f"],
    ["Musical Instrument"] = ["Музыкальный инструмент", "m"],
    ["Mystic Staff"] = ["Мистический посох", "m"],
    Polearm = ["Древковое оружие", "n"],
    Sling = ["Праща", "f"],
    Spear = ["Копьё", "n"],
    Staff = ["Посох", "m"],
    Sword = ["Меч", "m"],
    ["Throwing Weapon"] = ["Метательное оружие", "n"],
    Whip = ["Хлыст", "m"]
};
local MANOS_ARMA = {
    One = { m = "одноручный", f = "одноручная", n = "одноручное" },
    Two = { m = "двуручный", f = "двуручная", n = "двуручное" }
};
local function traducirCategoriasArma(_c) {
    local i = _c.find(", ");
    if (i == null) return null;
    local manos = _c.slice(i + 2);
    local clave = manos == "One-Handed" ? "One" : (manos == "Two-Handed" ? "Two" : null);
    if (clave == null) return null;
    local partes = split(_c.slice(0, i), "/");
    local nombres = [], vistos = {}, genero = null;
    foreach (t in partes) {
        if (!(t in TIPOS_ARMA)) return null;
        if (t in vistos) continue;
        vistos[t] <- true;
        local def = TIPOS_ARMA[t];
        nombres.push(def[0]);
        genero = def[1];
    }
    if (nombres.len() == 0 || genero == null) return null;
    local unido = "";
    for (local j = 0; j < nombres.len(); j++) {
        if (j > 0) unido += "/";
        unido += nombres[j];
    }
    return unido + ", " + MANOS_ARMA[clave][genero];
}
// Подписи особых эффектов именного оружия (EffectTooltip.Text) собираются
// конкатенацией с числом и диапазоном, поэтому готовые пары корпуса для
// хвоста строки целиком не срабатывают. Переводим фразы до подстановки цветов.
local EFECTOS_ARMA = [
    ["[color=%skill%]Song of Life[/color] recovers ", "[color=%skill%]Песнь жизни[/color] восстанавливает "],
    ["[color=%skill%]War Chant[/color] recovers ", "[color=%skill%]Боевая песнь[/color] восстанавливает "],
    ["[color=%positive%]100%[/color] chance to Daze a target on a hit to the head", "[color=%positive%]100%[/color] шанс выбить дух у цели при попадании в голову"],
    ["%[/color] to apply Bleeding to the Target on Hit", "%[/color] к шансу наложить 'Кровотечение' на цель при попадании"],
    ["%[/color] to apply Parried to the Target on Hit", "%[/color] к шансу наложить состояние 'Парирована' на цель при попадании"],
    ["%[/color] Stagger Chance", "%[/color] к шансу пошатнуть"],
    ["%[/color] Stun Chance", "%[/color] к шансу оглушения"],
    ["%[/color] Damage to Head", "%[/color] к урону по голове"],
    ["%[/color] Initiative", "%[/color] к инициативе"],
    ["%[/color] Lowered Injury Threshold", "%[/color] к снижению порога нанесения травм"],
    ["[/color] Block in melee", "[/color] к блоку в ближнем бою"],
    ["[/color] Block", "[/color] Блок"],
    ["[/color] Hitpoints", "[/color] ОЗ"],
    ["[/color] Fatigue", "[/color] выносливости"]
];
local function traducirEfectoArma(_s) {
    if (typeof _s != "string" || _s == "") return _s;
    local ret = _s;
    foreach (par in EFECTOS_ARMA)
        ret = ::std.Str.replace(ret, par[0], par[1]);
    return ret;
}
mod.hookTree("scripts/items/weapons/weapon", function (q) {
    q.getTooltip = @(__original) function () {
        local ret = __original();
        local c = this.m.Categories;
        if (typeof ret == "array") {
            // Legends-хук оружия ищет английскую подстроку "skills build up",
            // но в русской базе вторая строка (FatigueOnSkillUse) уже русская,
            // поэтому он переписывает обе строки штрафом StaminaModifier.
            local fatSeen = false;
            local limpio = [];
            foreach (fila in ret) {
                if (typeof fila == "table" && "id" in fila && fila.id == 8
                        && "icon" in fila && fila.icon == "ui/icons/fatigue.png"
                        && "text" in fila && typeof fila.text == "string"
                        && fila.text.find("Fatigue Weight Penalty") != null) {
                    if (!fatSeen) {
                        fatSeen = true;
                    } else {
                        local n = 0;
                        if (("m" in this) && typeof this.m == "table"
                                && ("FatigueOnSkillUse" in this.m))
                            n = this.m.FatigueOnSkillUse;
                        if (n != 0) {
                            local v = ::Math.abs(n);
                            fila.text = n < 0
                                ? "Умения оружия тратят на [color=%positive%]" + v + "[/color] меньше выносливости"
                                : "Умения оружия тратят на [color=%negative%]" + v + "[/color] больше выносливости";
                            limpio.push(fila);
                        }
                        continue;
                    }
                }
                limpio.push(fila);
            }
            ret = limpio;
            foreach (fila in ret) {
                if (typeof fila != "table" || !("text" in fila) || typeof fila.text != "string")
                    continue;
                if (typeof c == "string" && c != "" && fila.text == c) {
                    local ru = traducirCategoriasArma(c);
                    if (ru != null) fila.text = ru;
                } else {
                    fila.text = traducirEfectoArma(fila.text);
                }
            }
        }
        return ret;
    };
});

// В Rosetta 0.6.0 ключ шаблона вычисляется до удаления цветовых тегов:
// правила вида "[color=%positive%]+<bonus:int>[/color] Melee Skill" попадают
// в корзину "[color=" и никогда не находятся. Вдобавок правила-заглушки
// (например, "[color=%positive%]+1[/color] <apotheosis_icons:str>" с той же
// русской строкой) индексируются по "+1"/"-50%" и перехватывают обычные
// строки вроде "+1 Health", возвращая их без перевода. Исправляем ключи
// реальных правил и убираем заглушки из непустых корзин; заглушка "<range:str>"
// в корзине "" остаётся страховкой для неизменяемых строк с иконками.
local PALABRAS_VACIAS_ROSETTA = {};
foreach (p in split("a the of in at to as is be are do has have having not and or it it's its this that he she his her him ah eh , .", " "))
    if (p != "") PALABRAS_VACIAS_ROSETTA[p] <- true;

local function quitarEtiquetasPatron(_s) {
    local out = "", i = 0, n = _s.len();
    while (i < n) {
        local a = _s.find("[", i);
        if (a == null) { out += _s.slice(i); break; }
        local b = _s.find("]", a + 1);
        if (b == null) { out += _s.slice(i); break; }
        out += _s.slice(i, a) + " ";
        i = b + 1;
    }
    return out;
}

local function primeraPalabraClave(_texto) {
    foreach (tok in split(_texto, " \t\r\n")) {
        if (tok == "") continue;
        local ini = -1, fin = -1;
        for (local i = 0; i < tok.len(); i++) {
            local c = tok[i];
            if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')) {
                if (ini < 0) ini = i;
                fin = i + 1;
            }
        }
        if (ini < 0) continue;
        local w = tok.slice(ini, fin).tolower();
        if (w in PALABRAS_VACIAS_ROSETTA) continue;
        return w;
    }
    return "";
}

local function quitarCapturasPatron(_s) {
    local out = "", i = 0, n = _s.len();
    while (i < n) {
        local a = _s.find("<", i);
        if (a == null) { out += _s.slice(i); break; }
        local b = _s.find(">", a + 1);
        if (b == null) { out += _s.slice(i); break; }
        local dentro = _s.slice(a + 1, b);
        if (dentro.find(":") != null) {
            out += _s.slice(i, a);
            i = b + 1;
        } else {
            out += _s.slice(i, a + 1);
            i = a + 1;
        }
    }
    return out;
}

local function claveCorregidaPatron(_pat) {
    local s = quitarCapturasPatron(quitarEtiquetasPatron(_pat));
    return primeraPalabraClave(s);
}

local function normalizarCapturasPatron(_s) {
    local ret = "", i = 0, n = _s.len();
    while (i < n) {
        local a = _s.find("<", i);
        if (a == null) { ret += _s.slice(i); break; }
        local b = _s.find(">", a + 1);
        if (b == null) { ret += _s.slice(i); break; }
        ret += _s.slice(i, a);
        local dentro = _s.slice(a + 1, b);
        local dospuntos = dentro.find(":");
        ret += "<" + (dospuntos == null ? dentro : dentro.slice(0, dospuntos)) + ">";
        i = b + 1;
    }
    return ret;
}

// Правило-заглушка: шаблон и русская замена совпадают с точностью до имён
// захватов и типов (ru только вставляет захваты без флагов перевода).
local function esReglaIdentidad(_regla) {
    if (typeof _regla != "table" || !("en" in _regla) || !("ru" in _regla)) return false;
    if ("plural" in _regla || "use" in _regla || "split" in _regla) return false;
    if (typeof _regla.en != "string" || typeof _regla.ru != "array") return false;
    local ru = "";
    foreach (p in _regla.ru) {
        if (typeof p == "string") {
            ru += p;
        } else if (typeof p == "table" && ("name" in p)) {
            if (("flags" in p) && p.flags != null) return false;
            ru += "<" + p.name + ">";
        } else {
            return false;
        }
    }
    return normalizarCapturasPatron(_regla.en) == ru;
}

local function especificidadPatron(_s) {
    local n = 0, i = 0, largo = _s.len();
    while (i < largo) {
        if (_s[i] == '<') {
            local b = _s.find(">", i + 1);
            if (b != null && _s.slice(i, b + 1).find(":") != null) {
                i = b + 1;
                continue;
            }
        }
        n++;
        i++;
    }
    return n;
}

local function repararReglasRosetta() {
    if (!("Rosetta" in getroottable()) || !("maps" in ::Rosetta) || typeof ::Rosetta.maps != "table") return;
    if (!("ru" in ::Rosetta.maps)) return;
    local mapa = ::Rosetta.maps.ru;
    if (typeof mapa != "table" || !("rules" in mapa) || typeof mapa.rules != "table") return;
    local reglas = mapa.rules;
    local claves = [];
    foreach (k, _v in reglas) claves.push(k);
    local clavesRaras = {};
    foreach (k in claves) {
        if (typeof k != "string") continue;
        if (k.find("[") != null || k.find("=") != null) clavesRaras[k] <- true;
    }
    local movimientos = [];
    local indice = 0;
    foreach (k in claves) {
        if (typeof k != "string" || k == "" || !(k in reglas)) continue;
        local lista = reglas[k];
        if (typeof lista != "array") continue;
        local nueva = [];
        foreach (regla in lista) {
            if (typeof regla != "table" || !("en" in regla)) {
                nueva.push(regla);
                continue;
            }
            local identidad = false;
            try { identidad = esReglaIdentidad(regla); } catch (e) {}
            if (identidad) continue;
            if (k in clavesRaras) {
                local nk = "";
                try { nk = claveCorregidaPatron(regla.en); } catch (e) {}
                if (nk != "") {
                    movimientos.push([regla, nk, indice]);
                    indice++;
                    continue;
                }
            }
            nueva.push(regla);
        }
        reglas[k] = nueva;
    }
    // В одной корзине могут оказаться и общие шаблоны с широким захватом
    // (иконки), и точные строки вроде «... Melee Damage dealt». Сначала
    // пробуем более конкретные шаблоны, при равенстве — исходный порядок.
    local function compararMovimientos(a, b) {
        local da = especificidadPatron(a[0].en);
        local db = especificidadPatron(b[0].en);
        if (da != db) return db - da;
        return a[2] - b[2];
    }
    movimientos.sort(compararMovimientos);
    foreach (mov in movimientos) {
        local regla = mov[0], nk = mov[1];
        if (!(nk in reglas) || typeof reglas[nk] != "array") reglas[nk] <- [];
        reglas[nk].push(regla);
    }
}
try { repararReglasRosetta(); } catch (e) {}
