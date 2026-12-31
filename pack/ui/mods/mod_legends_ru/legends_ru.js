// Русские тексты интерфейса Legends 20.0.14, зашитые в JS-модулях Legends.
// Легенды перекрывают переведённые ZoG файлы меню, экрана персонажа, города и
// лагеря; статические файлы из data_014.dat при этом не видны. Здесь модули не
// подменяются целиком: их методы оборачиваются, а уже отрисованный текст
// переводится по словарю. Если Legends изменит разметку, текст останется
// английским, но интерфейс продолжит работать.
(function ()
{
	// Правки вёрстки для русского текста: в списке павших длинная подпись
	// порядка характеристик наезжает на радиокнопки, а в паузе подсказка
	// переносится по одному символу в узком контейнере 12.8rem.
	try
	{
		var estilo = document.createElement('style');
		estilo.type = 'text/css';
		estilo.appendChild(document.createTextNode(
			'.world-obituary-screen .obituary-skill-display-controls { right: 34rem !important; }' +
			'.world-obituary-screen .obituary-checkbox-bar { right: 1.5rem !important; }' +
			'.world-obituary-screen .obituary-checkbox-label { white-space: nowrap; }' +
			'.world-campfire-screen .details-container .row.is-costs-container > .row.is-header .l-costs-container { left: 15rem !important; }' +
			'.world-screen .paused-label, .world-screen .paused-spacebar-label { max-width: none !important; }'
		));
		(document.head || document.documentElement).appendChild(estilo);
	}
	catch (e) {}
	var propio = function (_obj, _clave) { return Object.prototype.hasOwnProperty.call(_obj, _clave); };
	var tr = function (_mapa, _texto) { return typeof _texto === 'string' && propio(_mapa, _texto) ? _mapa[_texto] : _texto; };

	// Общий словарь подписей, кнопок, заголовков и строк интерфейса.
	var D = {
		// Главное меню
		'New Campaign': 'Новая кампания',
		'Load Campaign': 'Загрузить кампанию',
		'Scenarios': 'Сценарии',
		'Options': 'Настройки',
		'Tutorial Videos': 'Обучающие ролики',
		'Credits': 'Авторы',
		'Quit': 'Выход',
		'Resume': 'Продолжить',
		'Save Campaign': 'Сохранить кампанию',
		'Retire': 'Уйти на покой',
		'Retreat': 'Отступить',
		'Save & Quit': 'Сохранить и выйти',
		'Mod Options': 'Настройки модов',
		'Mod Settings': 'Настройки модов',
		'Quit Game': 'Выйти из игры',
		'Wishlist our new game!': 'Добавьте нашу новую игру в список желаемого!',

		// Новая кампания
		'Company Origin': 'Выбор происхождения',
		'Company Name': 'Название отряда',
		'Late Game Crisis': 'Глобальный кризис',
		'Random': 'Случайный выбор',
		'Nobles at War': 'Война знати',
		'Greenskin Invasion': 'Вторжение зеленокожих',
		'Undead Scourge': 'Нашествие нежити',
		'Holy War': 'Священная война',
		'Permanent Destruction': 'Необратимое разрушение',
		'Economic Difficulty': 'Сложность экономики',
		'Starting Funds': 'Стартовые средства',
		'Combat Difficulty': 'Сложность боя',
		'Beginner': 'Новичок',
		'Veteran': 'Ветеран',
		'Expert': 'Эксперт',
		'Legendary': 'Легендарный',
		'High': 'Высокие',
		'Medium': 'Средние',
		'Low': 'Низкие',
		'None': 'Нет',
		'Ironman Mode': 'Режим \'Железный человек\'',
		'Ironman': 'Железный человек',
		'Unexplored Map': 'Неизведанная карта',
		'Map Seed': 'Код карты',
		'Next': 'Далее',
		'Previous': 'Назад',
		'Back': 'Назад',
		'Choose Banner': 'Выбрать знамя',
		'Cancel': 'Отмена',
		'Start': 'Начать',
		'Solo Avatar': 'Одиночный герой',
		'Special': 'Особый',
		'Custom': 'Пользовательский',
		'Customize Preset Name': 'Своё название набора',
		'Configuration': 'Настройки',

		// Общие кнопки и окна
		'Ok': 'Ок',
		'OK': 'Ок',
		'Add': 'Добавить',
		'Change Keybind': 'Изменить клавишу',
		'Change Array': 'Изменить массив',
		'Color Picker': 'Выбор цвета',
		'Info Popup': 'Информационное окно',
		'Accept': 'Принять',
		'Apply': 'Применить',
		'Confirm': 'Подтвердить',
		'Close': 'Закрыть',
		'Delete': 'Удалить',
		'Save': 'Сохранить',
		'Load': 'Загрузить',
		'Enter Name': 'Введите название',
		'New Savegame': 'Новое сохранение',
		'Notice': 'Уведомление',
		'Change Name & Title': 'Сменить имя и прозвище',
		'Change Formation Name': 'Переименовать построение',
		'Level Up': 'Новый уровень',
		'Dismiss': 'Уволить',
		'Hire': 'Нанять',
		'Hire Follower': 'Нанять спутника',
		'Try out': 'Испытать',
		'Purchase': 'Купить',
		'Purchase Camp Tools': 'Покупка лагерного снаряжения',
		'Buy': 'Купить',
		'Craft': 'Создать',
		'Craft Forever': 'Создавать всегда',
		'Unlock Perk': 'Изучить навык',
		'Unlock Profession': 'Изучить профессию',
		'Perks and Professions': 'Навыки и профессии',
		'Start Campaign': 'Начать кампанию',
		'Start Battle': 'Начать бой',
		'Prepare for Combat': 'Перед битвой',
		'You are being attacked': 'Вас атаковали',
		'Your scout reports that he has seen the following...': 'Разведчик сообщает, что он видел следующее...',
		'Engage!': 'В бой!',
		'To Arms!': 'К оружию!',
		'Statistics': 'Статистика',
		'Loot': 'Трофеи',
		'Found Loot': 'Найденные трофеи',
		'Continue': 'Продолжить',
		'Leave': 'Выйти',
		'Yes': 'Да',
		'No': 'Нет',
		'Obituary': 'Список павших',
		'Factions & Relations': 'Фракции и отношения',
		'Stash Size Changed': 'Размер обоза изменён',
		'By continuing you would delete the last': 'Если продолжить, будут удалены последние',
		'items in your stash.': 'предметов в вашем обозе.',
		'Mod Error': 'Ошибка мода',
		'Dev Input': 'Ввод отладки',
		'Command': 'Команда',
		'Arguments': 'Аргументы',
		'Add to obituary?': 'Добавить в список павших?',
		'Click here to level up!': 'Нажмите, чтобы повысить уровень!',
		'Fulfill one of the below requirements:': 'Выполните одно из следующих требований:',

		// Вкладки и заголовки экрана персонажа
		'Stash': 'Предметы',
		'Ground': 'Местность',
		'Perks': 'Навыки',
		'Professions': 'Профессии',
		'Traits': 'Черты',
		'Crafting': 'Ремесло',
		'Fate': 'Судьба',
		'Lv': 'Ур.',
		'Name': 'Имя',
		'Name:': 'Название:',
		'Title': 'Прозвище',
		'Show Perks': 'Показать навыки',
		'Swap Stat Order': 'Поменять порядок характеристик',
		'Stacked Stars': 'Сложенные звёзды',
		'Toggle accessory visibility': 'Показать или скрыть аксессуар',
		'Stables': 'Конюшни',
		'Formation': 'Построение',

		// Лагерь и город
		'Camp': 'Лагерь',
		'Building': 'Постройки',
		'Barber': 'Цирюльник',
		'Taxidermist': 'Скорняк',
		'Fletcher': 'Мастер стрел',
		'Gather': 'Сбор',
		'Hunting': 'Охота',
		'Painter': 'Художник',
		'Rest': 'Отдых',
		'Scout': 'Разведка',
		'Training': 'Тренировка',
		'Training Hall': 'Ратный зал',
		'Temple': 'Храм',
		'Tavern': 'Таверна',
		'Travel': 'Путешествие',
		'Shop': 'Товары',
		'Market': 'Рынок',
		'Healer': 'Лекарь',
		'Enchanter': 'Зачарователь',
		'Workshop': 'Мастерская',
		'Repair': 'Ремонт',
		'Campfire': 'Привал',
		'Camping Tools': 'Походные инструменты',
		'Manage your camping tools': 'Управление походными инструментами',
		'Kitchen': 'Кухня',
		'Foraging': 'Собирательство',
		'Mining': 'Добыча',
		'Woodcutting': 'Лесозаготовка',
		'Manual': 'Вручную',
		'Auto': 'Авто',
		'Auto Intensive Care': 'Автоинтенсивное лечение',
		'Intensive Care': 'Усиленное лечение',
		'Intensive: On': 'Усиленное: вкл',
		'Intensive: Off': 'Усиленное: выкл',
		'Repairs': 'Починка',
		'Salvage': 'Разборка',
		'Crafting Queue': 'Очередь изготовления',
		'Components Required': 'Требуемые компоненты',
		'Injuries List': 'Список травм',
		'Injury Queue': 'Очередь травм',
		'Costs': 'Стоимость',
		'Requirements': 'Требования',
		'Up Front': 'Аванс',
		'Daily': 'Плата',
		'Variant:': 'Вариант:',
		'Armor': 'Броня',
		'Helmet': 'Шлем',
		'Mainhand': 'Основная рука',
		'Offhand': 'Вторая рука',
		'Body': 'Тело',
		'Head': 'Голова',
		'Base': 'Базовый',
		'All': 'Все',
		'Hair': 'Причёска',
		'Hair Color': 'Цвет волос',
		'Beard': 'Борода',
		'Tattoo': 'Татуировка',
		'Head Tattoo': 'Татуировка на голове',
		'No training options available at this time.': 'Сейчас нет доступных вариантов тренировки.',
		'Nothing can be crafted from your combination of trophies.': 'Из вашего набора трофеев нельзя ничего изготовить.',
		'No one has been assigned to this tent.': 'За этой палаткой никто не закреплён.',
		'PAUSED': 'ПАУЗА',
		'(Press Spacebar)': '(Нажмите пробел)',
		'ENCAMPED': 'В ЛАГЕРЕ',
		'ENCAMPED\n(PAUSED)': 'В ЛАГЕРЕ\n(ПАУЗА)',
		'Gold per 10 durability repaired': 'Золота за 10 ед. прочности ремонта',
		'Gold per tool recovered': 'Золота за восстановленный инструмент',

		// Прочее
		'Are you sure?': 'Вы уверены?',
		'Not sellable.': 'Нельзя продать.',
		'This item cannot be sold.': 'Этот предмет нельзя продать.',
		"This item is unique and can't be acquired again later!": 'Этот предмет уникален и не может быть получен повторно!',
		'This item may not be acquirable later if you sell it.': 'Этот предмет может стать недоступным для покупки, если вы его продадите.',
		'Are you sure you want to retire from the company? This will permanently end your campaign and leave the men in charge.':
			'Вы уверены, что хотите уйти на покой? Кампания будет окончена, а ваши люди останутся без командира.',
		'Permanently delete the campaign': 'Удалить кампанию навсегда:',
		'No one has fallen since you took command': 'С тех пор как вы приняли командование, никто не погиб',
		'A single man has fallen since you took command': 'С тех пор как вы приняли командование, погиб один человек',
		'SwapStatOrder': 'Порядок характеристик',
		'SwapStats': 'Порядок характеристик'
	};

	var envuelve = function (_obj, _nombre, _despues)
	{
		if (_obj === undefined || _obj === null || typeof _obj[_nombre] !== 'function') return;
		var original = _obj[_nombre];
		_obj[_nombre] = function ()
		{
			var ret = original.apply(this, arguments);
			try { _despues.apply(this, arguments); } catch (e) {}
			return ret;
		};
	};

	var envuelveRet = function (_obj, _nombre, _despues)
	{
		if (_obj === undefined || _obj === null || typeof _obj[_nombre] !== 'function') return;
		var original = _obj[_nombre];
		_obj[_nombre] = function ()
		{
			var ret = original.apply(this, arguments);
			try { _despues.call(this, ret, arguments); } catch (e) {}
			return ret;
		};
	};

	// Элементы с пользовательскими данными (имена бойцов, сохранений,
	// названия кампаний, убийцы в списке павших) переводить нельзя: короткие
	// ключи словаря вроде «Head», «Rest», «Camp» могут совпасть с именем.
	var esNodoDato = function (_e)
	{
		if (_e.is('input, textarea, select, option, script, style, [contenteditable="true"]')) return true;
		if (_e.closest('.name, .killed-by, .campaign, .is-campaign-name, .is-group-name').length > 0) return true;
		return false;
	};

	// Переводит элементы-листья с точным совпадением текста.
	var retoca = function (_raiz, _selector, _mapa)
	{
		if (!_raiz || !_raiz.find) return;
		_raiz.find(_selector).each(function ()
		{
			var e = $(this);
			if (e.children().length !== 0 || esNodoDato(e)) return;
			if (propio(_mapa, e.text())) e.text(_mapa[e.text()]);
		});
	};

	var retocaVariables = function (_raiz)
	{
		if (!_raiz || !_raiz.find) return;
		var variablesTexto = [
			[/^Really dismiss (.*)\?$/, 'Действительно уволить $1?'],
			[/^Really free (.*)\?$/, 'Действительно освободить $1?'],
			[/^(.*) will permanently leave the company\. Current equipment will be placed in the stash\.$/,
				'$1 навсегда покинет отряд. Текущее снаряжение будет помещено в обоз.']
		];
		var variablesHTML = [
			[/^Pay (<img[^>]*>)(\d+) Compensation$/, 'Заплатить $1$2 компенсации'],
			[/^Pay (<img[^>]*>)(\d+) Reparations$/, 'Заплатить $1$2 за ремонт'],
			[/^Permanently delete the campaign (<span[^>]*>.*<\/span>)\?$/, 'Удалить кампанию $1 навсегда?']
		];
		_raiz.find('*').each(function ()
		{
			var e = $(this);
			if (e.is('script, style, input, textarea, select, option')) return;
			if (e.children().length === 0)
			{
				var texto = e.text();
				if (!texto) return;
				for (var i = 0; i < variablesTexto.length; i++)
				{
					if (variablesTexto[i][0].test(texto))
					{
						e.text(texto.replace(variablesTexto[i][0], variablesTexto[i][1]));
						break;
					}
				}
				return;
			}
			// Шаблоны с тегами внутри (иконка монеты, имя кампании в span):
			// проверяем только узлы с одним-двумя дочерними элементами, чтобы
			// не сериализовать через .html() каждый контейнер.
			if (e.children().length > 2) return;
			var html = e.html();
			if (typeof html !== 'string') return;
			if (html.indexOf('Pay <img') !== 0 && html.indexOf('Permanently delete the campaign <span') !== 0) return;
			for (var j = 0; j < variablesHTML.length; j++)
			{
				if (variablesHTML[j][0].test(html))
				{
					e.html(html.replace(variablesHTML[j][0], variablesHTML[j][1]));
					break;
				}
			}
		});
	};

	var raizDe = function (_m)
	{
		if (!_m) return null;
		var r = _m.mContainer || _m.mDialogContainer || _m.mRoot || _m.mMainContainer || null;
		if (r && r.jquery && r.length) return r;
		return null;
	};

	var traduceVista = function (_m)
	{
		var r = raizDe(_m);
		if (!r) return;
		retoca(r, '*', D);
		retocaVariables(r);
	};

	// Обёртки jQuery: подписи, созданные через них, переводятся сразу и не
	// зависят от того, когда контейнер будет добавлен в DOM.
	var envuelveJQ = function (_nombre, _cambio)
	{
		var original = $.fn[_nombre];
		if (typeof original !== 'function') return;
		$.fn[_nombre] = function ()
		{
			var args = Array.prototype.slice.call(arguments);
			try { _cambio.call(this, args); } catch (e) {}
			return original.apply(this, args);
		};
	};

	envuelveJQ('createTextButton', function (args)
	{
		// Кнопка привязки клавиши в MSU хранит английское имя клавиши и при
		// сохранении читает его обратно из подписи: «Delete» переводить нельзя.
		if (args.length > 2 && typeof args[2] === 'string' && args[2].indexOf('change-keybind-button') !== -1) return;
		args[0] = tr(D, args[0]);
	});
	envuelveJQ('createTabTextButton', function (args) { args[0] = tr(D, args[0]); });
	envuelveJQ('changeButtonText', function (args)
	{
		if (this && typeof this.hasClass === 'function' && this.hasClass('change-keybind-button')) return;
		args[0] = tr(D, args[0]);
	});
	envuelveJQ('createPopupDialog', function (args) { args[0] = tr(D, args[0]); });
	envuelveJQ('createDialog', function (args) { args[0] = tr(D, args[0]); args[1] = tr(D, args[1]); });

	var envuelveChangeProgressbarLabel = function ()
	{
		if (typeof $.fn.changeProgressbarLabel !== 'function') return;
		var original = $.fn.changeProgressbarLabel;
		$.fn.changeProgressbarLabel = function (_texto)
		{
			var args = Array.prototype.slice.call(arguments);
			args[0] = tr(D, _texto);
			return original.apply(this, args);
		};
	};
	envuelveChangeProgressbarLabel();

	// --- Главное меню ---
	var menuTexto = {
		'New Campaign': 'Новая кампания',
		'Load Campaign': 'Загрузить кампанию',
		'Scenarios': 'Сценарии',
		'Options': 'Настройки',
		'Tutorial Videos': 'Обучающие ролики',
		'Credits': 'Авторы',
		'Quit': 'Выход',
		'Resume': 'Продолжить',
		'Save Campaign': 'Сохранить кампанию',
		'Retire': 'Уйти на покой',
		'Retreat': 'Отступить',
		'Save & Quit': 'Сохранить и выйти'
	};

	var conTextos = function (_fn, _this, _args)
	{
		var crea = $.fn.createTextButton;
		var popup = $.fn.createPopupDialog;
		try { return _fn.apply(_this, _args); }
		finally { $.fn.createTextButton = crea; $.fn.createPopupDialog = popup; }
	};

	if (typeof MainMenuModule !== 'undefined')
	{
		var mm = MainMenuModule.prototype;
		['createMainMenuButtons', 'createWorldMapMenuButtons', 'createTacticalMapMenuButtons'].forEach(function (_nombre)
		{
			envuelve(mm, _nombre, function ()
			{
				try { retoca(this.mButtonContainer, '*', menuTexto); } catch (e) {}
				try
				{
					this.mButtonContainer.find('.is-map-seed').each(function ()
					{
						$(this).html($(this).html().replace('Map Seed:', 'Код карты:'));
					});
				} catch (e) {}
			});
		});

		if (typeof mm.createRetireDialogContent === 'function')
		{
			envuelveRet(mm, 'createRetireDialogContent', function (_ret)
			{
				try { retoca(_ret, '*', D); retocaVariables(_ret); } catch (e) {}
			});
		}
	}

	var procesaBBCode = function (_texto)
	{
		if (typeof XBBCODE !== 'undefined' && XBBCODE && typeof XBBCODE.process === 'function')
			return XBBCODE.process({ text: _texto, removeMisalignedTags: false, addInLineBreaks: true }).html;
		return _texto.replace(/\n/g, '<br/>');
	};

	// MOTD главного меню (текст приходит из setMOTD уже отрисованным).
	var motd = {
		'Welcome to Legends. \n\n To report bugs, share strategies and ideas, or try out new test builds, join us on https://discord.gg/ZfCHGuC':
			'Добро пожаловать в Legends. \n\n Чтобы сообщать об ошибках, делиться стратегиями и идеями или опробовать новые тестовые сборки, присоединяйтесь к нам в https://discord.gg/ZfCHGuC'
	};
	if (typeof MainMenuScreen !== 'undefined')
	{
		if (typeof MainMenuScreen.prototype.setMOTD === 'function')
		{
			envuelve(MainMenuScreen.prototype, 'setMOTD', function (_data)
			{
				this.mMOTD.html(procesaBBCode(tr(motd, _data)));
			});
		}
		if (typeof MainMenuScreen.prototype.addCrossMarketing === 'function')
		{
			envuelve(MainMenuScreen.prototype, 'addCrossMarketing', function ()
			{
				try
				{
					var nodo = this.mMarketing.contents().get(0);
					if (nodo && nodo.nodeType === 3 && nodo.nodeValue === 'Wishlist our new game!') nodo.nodeValue = 'Добавьте нашу новую игру в список желаемого!';
				} catch (e) {}
			});
		}
		if (typeof MainMenuScreen.prototype.setVersion === 'function')
		{
			envuelve(MainMenuScreen.prototype, 'setVersion', function ()
			{
				try
				{
					var v = this.mLegendsVersion.text();
					v = v.replace(/^Legends Mod /, 'Мод Legends ').replace('Professions & Protectors', 'Профессии и защитники');
					this.mLegendsVersion.text(v);
				} catch (e) {}
			});
		}
	}
	try
	{
		$('.main-menu-module').each(function ()
		{
			var r = $(this);
			retoca(r, '*', menuTexto);
			r.find('.is-map-seed').each(function () { $(this).html($(this).html().replace('Map Seed:', 'Код карты:')); });
		});
		var motdDibujado = $('.motd');
		if (motdDibujado.length && motdDibujado.text().indexOf('Welcome to Legends.') === 0)
			motdDibujado.html(procesaBBCode(motd['Welcome to Legends. \n\n To report bugs, share strategies and ideas, or try out new test builds, join us on https://discord.gg/ZfCHGuC']));
	} catch (e) {}

	// --- Новая кампания ---
	if (typeof NewCampaignMenuModule !== 'undefined')
	{
		var nc = NewCampaignMenuModule.prototype;
		envuelve(nc, 'createDIV', function () { traduceVista(this); });
		envuelve(nc, 'show', function () { traduceVista(this); });
		envuelve(nc, 'addScenarioHeader', function (_group, _row)
		{
			try
			{
				var header = $(_row).children().last();
				var html = header.html();
				if (html && html.indexOf('Difficulty:') === 0)
				{
					header.html(html.replace('Difficulty:', 'Сложность:'));
				}
				else if (header.length && header.children().length === 0)
				{
					header.text(tr({ 'Solo Avatar': 'Одиночный герой', 'Special': 'Особый', 'Custom': 'Пользовательский', 'Random': 'Случайный' }, header.text()));
				}
			} catch (e) {}
		});
	}
	try { traduceVista(Screens.MainMenuScreen.mNewCampaignModule); } catch (e) {}

	// --- Загрузка/сохранение ---
	['LoadCampaignMenuModule', 'SaveCampaignMenuModule'].forEach(function (_nombre)
	{
		if (typeof window[_nombre] === 'undefined') return;
		var proto = window[_nombre].prototype;
		envuelve(proto, 'createDIV', function () { traduceVista(this); });
		envuelve(proto, 'show', function () { traduceVista(this); });
		envuelveRet(proto, 'createDeleteDialogContent', function (_ret) { try { retoca(_ret, '*', D); retocaVariables(_ret); } catch (e) {} });
		envuelveRet(proto, 'createEnterNameDialogContent', function (_ret) { try { retoca(_ret, '*', D); retocaVariables(_ret); } catch (e) {} });
	});
	if (typeof SaveCampaignMenuModule !== 'undefined')
	{
		envuelve(SaveCampaignMenuModule.prototype, 'addNewSavegameEntryToList', function ()
		{
			try { retoca(this.mListScrollContainer, '.label', D); } catch (e) {}
		});
	}

	// --- Экран персонажа ---
	if (typeof CharacterScreenRightPanelHeaderModule !== 'undefined')
	{
		var rph = CharacterScreenRightPanelHeaderModule.prototype;
		var ponTabs = function (_m)
		{
			if (!_m) return;
			var pon = function (_boton, _base, _htmlOriginal, _mapa)
			{
				if (!_boton) return;
				var cont = _boton.findButtonText();
				if (!cont || !cont.length) return;
				var html = cont.html();
				var puntos = /(<span[^>]*>\d+<\/span>)/.exec(html);
				cont.html(_base + (puntos ? ' (' + puntos[1] + ')' : ''));
			};
			pon(_m.mSwitchToPerksButton, 'Навыки');
			pon(_m.mSwitchToProfessionsButton, 'Профессии');
			if (_m.mSwitchToInventoryButton)
			{
				var cont = _m.mSwitchToInventoryButton.findButtonText();
				if (cont && cont.length)
				{
					var t = cont.text();
					var esGround = t.indexOf('Ground') !== -1 || t.indexOf('Местность') !== -1;
					cont.html(esGround ? 'Местность' : 'Предметы');
				}
			}
		};
		envuelve(rph, 'createDIV', function () { traduceVista(this); ponTabs(this); });
		envuelve(rph, 'show', function () { traduceVista(this); ponTabs(this); });
		envuelve(rph, 'updateButtonsByBrother', function () { ponTabs(this); });
		envuelve(rph, 'updateButtonsByInventoryMode', function () { ponTabs(this); });
	}

	if (typeof CharacterScreenLeftPanelHeaderModule !== 'undefined')
	{
		var lph = CharacterScreenLeftPanelHeaderModule.prototype;
		envuelve(lph, 'createDIV', function () { traduceVista(this); });
		envuelve(lph, 'show', function () { traduceVista(this); });
		['createDismissDialogContent', 'createChangeNameAndTitleDialogContent', 'createLevelUpDialogContent'].forEach(function (_nombre)
		{
			envuelveRet(lph, _nombre, function (_ret)
			{
				try { retoca(_ret, '*', D); retocaVariables(_ret); } catch (e) {}
				try
				{
					if (this.mCurrentPopupDialog) { retoca(this.mCurrentPopupDialog, '*', D); retocaVariables(this.mCurrentPopupDialog); }
				} catch (e) {}
			});
		});
	}

	if (typeof CharacterScreenPerksModule !== 'undefined')
	{
		var cpm = CharacterScreenPerksModule.prototype;
		envuelve(cpm, 'createDIV', function () { traduceVista(this); });
		envuelve(cpm, 'show', function () { traduceVista(this); });
		['showPerkUnlockDialog', 'createPerkUnlockDialogContent'].forEach(function (_nombre)
		{
			envuelveRet(cpm, _nombre, function (_ret)
			{
				try { if (_ret && _ret.jquery) retoca(_ret, '*', D); } catch (e) {}
				try { if (this.mCurrentPopupDialog) retoca(this.mCurrentPopupDialog, '*', D); } catch (e) {}
			});
		});
	}

	if (typeof CharacterScreenProfessionModule !== 'undefined')
	{
		var cpof = CharacterScreenProfessionModule.prototype;
		envuelve(cpof, 'createDIV', function () { traduceVista(this); });
		envuelve(cpof, 'show', function () { traduceVista(this); });
		envuelve(cpof, 'updateCampPanel', function () { traduceVista(this); });
		['showProfessionUnlockDialog', 'createProfessionUnlockDialogContent'].forEach(function (_nombre)
		{
			envuelveRet(cpof, _nombre, function (_ret)
			{
				try { if (_ret && _ret.jquery) retoca(_ret, '*', D); } catch (e) {}
				try { if (this.mCurrentPopupDialog) retoca(this.mCurrentPopupDialog, '*', D); } catch (e) {}
			});
		});
	}

	if (typeof CharacterScreenFormationsModule !== 'undefined')
	{
		var cfm = CharacterScreenFormationsModule.prototype;
		envuelve(cfm, 'createDIV', function ()
		{
			traduceVista(this);
			try { retoca(this.mContainer, '*', D); } catch (e) {}
		});
		envuelve(cfm, 'show', function () { traduceVista(this); });
		envuelveRet(cfm, 'createChangeFormationNameDialogContent', function (_ret) { try { retoca(_ret, '*', D); retocaVariables(_ret); } catch (e) {} });
	}

	// --- Город, лагерь, экраны мира и боя ---
	var clases = [
		'CampScreenMainDialogModule', 'CampScreenCommanderDialogModule', 'CampScreenCraftingDialogModule',
		'CampScreenFletcherDialogModule', 'CampScreenGathererDialogModule', 'CampScreenHealerDialogModule',
		'CampScreenPainterDialogModule',
		'CampScreenRepairDialogModule', 'CampScreenRestDialogModule', 'CampScreenScoutDialogModule',
		'CampScreenTrainingDialogModule', 'CampScreenWorkshopDialogModule', 'CampScreen',
		'WorldTownScreen', 'WorldTownScreenMainDialogModule', 'WorldTownScreenBarberDialogModule',
		'WorldTownScreenHireDialogModule', 'WorldTownScreenShopDialogModule',
		'WorldTownScreenTaxidermistDialogModule', 'WorldTownScreenTempleDialogModule',
		'WorldTownScreenTrainingDialogModule', 'WorldTownScreenTravelDialogModule',
		'WorldTownScreenTavernDialogModule',
		'WorldObituaryScreen', 'WorldRelationsScreen', 'WorldCampfireScreenMainDialogModule',
		'WorldCampfireScreenHireDialogModule', 'WorldCombatDialog', 'WorldGameFinishScreen',
		'TacticalDialogScreen', 'TacticalCombatResultScreen', 'TacticalCombatResultScreenLootPanel',
		'CharacterScreenBrothersListModule', 'CharacterScreenPaperdollModule', 'CharacterScreenStatsModule',
		'CharacterScreenRightPanelModule', 'CharacterScreenInventoryListModule',
		'IndependentPerksScreenModule', 'IndependentPerksScreenPopup',
		'ScenarioMenuModule', 'MSUPopup', 'CharacterScreen', 'MainMenuScreen',
		'WorldScreenTopbarDayTimeModule'
	];
	var instalarClasesLegends = function ()
	{
		clases.forEach(function (_nombre)
		{
			if (typeof window[_nombre] === 'undefined') return;
			var proto = window[_nombre].prototype;
			if (!proto) return;
			['createDIV', 'show', 'queryData', 'queryLoad', 'queryRosterInformation', 'queryBlueprints',
				'loadFromData', 'updateDetailsPanel'].forEach(function (_metodo)
			{
				if (typeof proto[_metodo] !== 'function' || proto[_metodo].__legendsRuClase === true) return;
				var original = proto[_metodo];
				var envuelta = function ()
				{
					var ret = original.apply(this, arguments);
					try { traduceVista(this); } catch (e) {}
					try { if (this.mDayTimeText) refrescaDia(); } catch (e) {}
					try
					{
						if (this.mCurrentPopupDialog) { retoca(this.mCurrentPopupDialog, '*', D); retocaVariables(this.mCurrentPopupDialog); }
					} catch (e) {}
					return ret;
				};
				envuelta.__legendsRuClase = true;
				proto[_metodo] = envuelta;
			});
		});
	};

	// Таверна/магазин/выплаты: динамические строки в диалогах.
	if (typeof WorldTownScreenShopDialogModule !== 'undefined')
	{
		envuelveRet(WorldTownScreenShopDialogModule.prototype, 'getSwapConfirmationOptionsFromResult', function (_ret)
		{
			if (!_ret) return;
			_ret.Prompt = tr(D, _ret.Prompt);
			_ret.Text = tr(D, _ret.Text);
		});
	}

	// Модификаторы боя и обитатели: только то, что не проходит через Squirrel.
	if (typeof WorldTownScreenBarberDialogModule !== 'undefined')
	{
		var barberoMap = { 'Hair Color': 'Цвет волос', 'Head': 'Голова', 'Hair': 'Причёска', 'Beard': 'Борода', 'Body': 'Тело', 'Tattoo': 'Татуировка', 'Head Tattoo': 'Татуировка на голове' };
		var controlBarber = WorldTownScreenBarberDialogModule.prototype.createAppearanceControlDIV;
		if (typeof controlBarber === 'function')
		{
			WorldTownScreenBarberDialogModule.prototype.createAppearanceControlDIV = function (_label)
			{
				var args = Array.prototype.slice.call(arguments);
				args[0] = tr(barberoMap, _label);
				return controlBarber.apply(this, args);
			};
		}
	}

	if (typeof WorldCampfireScreenHireDialogModule !== 'undefined')
	{
		var protoHire = WorldCampfireScreenHireDialogModule.prototype;
		envuelve(protoHire, 'updateDetailsPanel', function ()
		{
			try { traduceVista(this); } catch (e) {}
			try { retoca(this.mDetailsPanel.RequirementsContainer, '*', { 'Fulfill one of the below requirements:': 'Выполните одно из следующих требований:' }); } catch (e) {}
		});
		if (typeof protoHire.updateDetailsPanel === 'function') protoHire.updateDetailsPanel.__legendsRuClase = true;
	}

	// Попапы настроек лекаря и собирателя (showHealer/GathererPopupDialog):
	// заголовок и кнопки рисуются в JS, а ID кнопок должны остаться
	// английскими — по ним Squirrel переключает режимы.
	var instalarDialogosCamp = function ()
	{
		if (typeof CampScreenCommanderDialogModule === 'undefined') return;
		var proto = CampScreenCommanderDialogModule.prototype;
		if (typeof proto.showHealerPopupDialog === 'function' && proto.showHealerPopupDialog.__legendsRuCamp !== true)
		{
			var originalHealer = proto.showHealerPopupDialog;
			var envueltaHealer = function ()
			{
				var ret = originalHealer.apply(this, arguments);
				try { retoca(this.mPopupDialog, '*', D); } catch (e) {}
				return ret;
			};
			envueltaHealer.__legendsRuCamp = true;
			proto.showHealerPopupDialog = envueltaHealer;
		}
		if (typeof proto.showGathererPopupDialog === 'function' && proto.showGathererPopupDialog.__legendsRuCamp !== true)
		{
			var originalGatherer = proto.showGathererPopupDialog;
			var envueltaGatherer = function ()
			{
				var ret = originalGatherer.apply(this, arguments);
				try
				{
					var popup = this.mPopupDialog;
					if (popup)
					{
						popup.find('.l-popup-button-175-43 > .ui-control').each(function ()
						{
							var boton = $(this), id = boton.data('ID');
							if (typeof id !== 'string' || !propio(D, id)) return;
							var pinta = function ()
							{
								boton.find('.label').text(D[id] + (boton.data('Enabled') ? ': вкл' : ': выкл'));
							};
							pinta();
							// Обработчик Legend'ы перезаписывает подпись английским ID —
							// наш добавлен после и возвращает русскую.
							boton.on('click', pinta);
						});
					}
				}
				catch (e) {}
				return ret;
			};
			envueltaGatherer.__legendsRuCamp = true;
			proto.showGathererPopupDialog = envueltaGatherer;
		}
	};
	instalarDialogosCamp();
	setTimeout(instalarDialogosCamp, 200);
	setTimeout(instalarDialogosCamp, 1000);

	if (typeof TacticalCombatResultScreen !== 'undefined')
	{
		envuelveRet(TacticalCombatResultScreen.prototype, 'createStashResizeHeader', function (_ret)
		{
			try
			{
				var e = _ret.find('.header-text');
				e.html(e.html().replace(/^By continuing you would delete the last (\d+) items in your stash\.$/,
					'Если продолжить, будут удалены последние $1 предметов в вашем обозе.'));
			} catch (e) {}
		});
	}

	// Обвинение/покупка у торговца, подписи обитателей.
	// Пауза: подпись «(Нажмите пробел)» приходит строкой, а JS Legends
	// разбивает строку на div по одному символу. Перерисовываем её одной
	// строкой (или по строкам \n) и расширяем узкий контейнер 12.8rem.
	// Ставим обёртку сразу и повторно, если файл Legends загрузился позже.
	var instalarPausa = function ()
	{
		if (typeof WorldScreenTopbarDayTimeModule === 'undefined') return;
		var proto = WorldScreenTopbarDayTimeModule.prototype;
		if (typeof proto.showMessage !== 'function') return;
		if (proto.showMessage.__legendsRuPausa === true) return;
		var original = proto.showMessage;
		var envuelta = function (_data)
		{
			var ret = original.apply(this, arguments);
			try
			{
				var centra = function (_d, _ancho)
				{
					if (!_d || !_d.length) return;
					_d.css({
						'text-align': 'center',
						'width': _ancho + 'rem',
						'margin-left': ((12.8 - _ancho) / 2) + 'rem',
						'margin-right': '0rem',
						'max-width': 'none'
					});
				};
				if (this.mPausedDiv)
				{
					var ht = this.mPausedDiv.text();
					if (propio(D, ht)) this.mPausedDiv.text(D[ht]);
					this.mPausedDiv.html(this.mPausedDiv.html().replace(/\n/g, '<br>'));
					retoca(this.mPausedDiv, '*', D);
					centra(this.mPausedDiv, 48);
				}
				if (this.mPausedSpacebarDiv)
				{
					var sub = _data ? _data.Subheader : null;
					if (typeof sub === 'string')
					{
						this.mPausedSpacebarDiv.empty();
						var lineas = sub.split('\n');
						for (var i = 0; i < lineas.length; i++)
							this.mPausedSpacebarDiv.append($('<div>' + tr(D, lineas[i]) + '</div>'));
					}
					else
					{
						retoca(this.mPausedSpacebarDiv, '*', D);
						this.mPausedSpacebarDiv.children().each(function ()
						{
							var e = $(this);
							if (e.children().length === 0 && propio(D, e.text())) e.text(D[e.text()]);
						});
					}
					centra(this.mPausedSpacebarDiv, 40);
				}
			}
			catch (e) {}
			return ret;
		};
		envuelta.__legendsRuPausa = true;
		proto.showMessage = envuelta;
	};
	instalarPausa();
	setTimeout(instalarPausa, 200);
	setTimeout(instalarPausa, 1000);
	setTimeout(instalarPausa, 2500);

	// Верхняя панель: «Day 1» собирается в JS Legends/базы ("Day " + номер).
	// Обёртка onTimeInformation может не сработать, если слушатель datasource
	// уже привязан к старой функции, поэтому дополнительно правим DOM.
	var arreglaDiaHtml = function (_html)
	{
		if (typeof _html !== 'string') return _html;
		return _html.replace(/^(\s*)Day /, '$1День ');
	};
	var refrescaNodoDia = function (_nodo)
	{
		try
		{
			var e = $(_nodo), html = e.html(), nuevo = arreglaDiaHtml(html);
			if (nuevo !== html) e.html(nuevo);
		}
		catch (e) {}
	};
	var refrescaDia = function ()
	{
		try
		{
			$('.topbar-daytime-module .text').each(function () { refrescaNodoDia(this); });
		}
		catch (e) {}
	};
	// Слушатель datasource мог привязаться к оригинальному onTimeInformation
	// до загрузки LateJS (и MutationObserver в старом движке игры может не быть).
	// Поэтому перехватываем запись HTML в сам счётчик: оригинал сразу пишет
	// «День N» одним изменением DOM, без гонки и мигания.
	var instalarHtmlDia = function ()
	{
		if (typeof $ === 'undefined' || !$.fn || typeof $.fn.html !== 'function' || $.fn.html.__legendsRuDiaHtml === true) return;
		var originalHtml = $.fn.html;
		var envueltaHtml = function (_val)
		{
			if (typeof _val === 'string' && _val.indexOf('Day ') === 0)
			{
				try
				{
					if (this && typeof this.closest === 'function' && this.closest('.topbar-daytime-module').length > 0)
					{
						var args = Array.prototype.slice.call(arguments);
						args[0] = arreglaDiaHtml(_val);
						return originalHtml.apply(this, args);
					}
				}
				catch (e) {}
			}
			return originalHtml.apply(this, arguments);
		};
		envueltaHtml.__legendsRuDiaHtml = true;
		$.fn.html = envueltaHtml;
	};
	instalarHtmlDia();
	setTimeout(instalarHtmlDia, 200);
	setTimeout(instalarHtmlDia, 1000);
	var instalarDia = function ()
	{
		if (typeof WorldScreenTopbarDayTimeModule !== 'undefined')
		{
			var proto = WorldScreenTopbarDayTimeModule.prototype;
			if (proto && typeof proto.onTimeInformation === 'function' && proto.onTimeInformation.__legendsRuDia !== true)
			{
				var originalDia = proto.onTimeInformation;
				var envueltaDia = function (_datasource, _data)
				{
					var ret = originalDia.apply(this, arguments);
					try
					{
						if (this.mDayTimeText)
						{
							var html = this.mDayTimeText.html();
							var nuevo = arreglaDiaHtml(html);
							if (nuevo !== html) this.mDayTimeText.html(nuevo);
						}
					}
					catch (e) {}
					return ret;
				};
				envueltaDia.__legendsRuDia = true;
				proto.onTimeInformation = envueltaDia;
			}
		}
		refrescaDia();
	};
	instalarDia();
	setTimeout(instalarDia, 200);
	setTimeout(instalarDia, 1000);
	setTimeout(instalarDia, 2500);

	// Подзаголовок списка павших («N men have fallen...») ставится уже после
	// отрисовки, поэтому переводим его в loadFromData вместе с экраном.
	if (typeof WorldObituaryScreen !== 'undefined')
	{
		envuelve(WorldObituaryScreen.prototype, 'loadFromData', function ()
		{
			try { traduceVista(this); } catch (e) {}
			try
			{
				var subtitulo = this.mDialogContainer.findDialogSubTitle();
				var texto = subtitulo.text();
				var m = /^(\d+) men have fallen since you took command$/.exec(texto);
				if (m) subtitulo.text('С тех пор как вы приняли командование, погибло бойцов: ' + m[1]);
				else if (texto === 'No one has fallen since you took command')
					subtitulo.text('С тех пор как вы приняли командование, никто не погиб');
				else if (texto === 'A single man has fallen since you took command')
					subtitulo.text('С тех пор как вы приняли командование, погиб один человек');
			} catch (e) {}
		});
		if (typeof WorldObituaryScreen.prototype.loadFromData === 'function')
			WorldObituaryScreen.prototype.loadFromData.__legendsRuClase = true;
	}

	// Несовместимая версия/отсутствующий DLC в списке сохранений.
	if (typeof $.fn.assignListCampaignDayName === 'function')
	{
		var diaPartida = $.fn.assignListCampaignDayName;
		$.fn.assignListCampaignDayName = function (_valor)
		{
			var args = Array.prototype.slice.call(arguments);
			args[0] = tr({
				'- Incompatible Version or DLC Missing -': '- Несовместимая версия или отсутствует дополнение -',
				'- Incompatible Version -': '- Несовместимая версия -'
			}, _valor);
			return diaPartida.apply(this, args);
		};
	}

	// У MSU-попапа ошибок заголовок/кнопка рисуются в JS.
	var ajustesMSU = {
		'Disabled': 'Отключено',
		'Enabled': 'Включено',
		'Disabled (Cosmetic)': 'Отключено (косметически)',
		'Enabled (Cosmetic)': 'Включено (косметически)',
		'Random': 'Случайный выбор',
		'Male': 'Мужской',
		'Female': 'Женский',
		'Level': 'Уровень',
		'Week in company': 'Недели в отряде',
		'Training': 'Тренировка',
		'Perks': 'Навыки',
		'Professions': 'Профессии',
		'Traits': 'Черты',
		'Left': 'Слева',
		'Middle': 'По центру',
		'Right': 'Справа',
		'Below': 'Снизу',
		'All Ingredients Available': 'Все ингредиенты доступны',
		'One Ingredient Available': 'Доступен один ингредиент',
		'Always': 'Всегда',
		'Default': 'По умолчанию',
		'Limited': 'Ограничено',
		'No': 'Нет',
		'Yes': 'Да'
	};
	var traduceBotonMSU = function (_ajuste)
	{
		try
		{
			if (!_ajuste || !_ajuste.button || !_ajuste.data || typeof _ajuste.data.value !== 'string') return;
			var valor = _ajuste.data.value;
			if (!propio(ajustesMSU, valor)) return;
			// Если в enum есть значения без перевода, кнопку оставляем как есть,
			// чтобы не получить смесь русского и английского.
			var valores = _ajuste.data.array;
			if (valores && valores.length)
			{
				for (var i = 0; i < valores.length; i++)
					if (typeof valores[i] === 'string' && !propio(ajustesMSU, valores[i])) return;
			}
			_ajuste.button.changeButtonText(ajustesMSU[valor]);
		}
		catch (e) {}
	};
	var instalarAjustesMSU = function ()
	{
		if (typeof EnumSetting !== 'undefined')
		{
			var pe = EnumSetting.prototype;
			if (pe.__legendsRuEnum !== true)
			{
				pe.__legendsRuEnum = true;
				envuelve(pe, 'cycle', function () { traduceBotonMSU(this); });
				envuelve(pe, 'updateValue', function () { traduceBotonMSU(this); });
			}
		}
		if (typeof ModSettingsScreen !== 'undefined')
		{
			var pm = ModSettingsScreen.prototype;
			if (pm.__legendsRuEnumPage !== true)
			{
				pm.__legendsRuEnumPage = true;
				envuelve(pm, 'switchToPage', function ()
				{
					try
					{
						this.mActiveSettings.forEach(function (_ajuste)
						{
							if (typeof EnumSetting !== 'undefined' && _ajuste instanceof EnumSetting) traduceBotonMSU(_ajuste);
						});
					}
					catch (e) {}
				});
			}
		}
	};
	instalarAjustesMSU();
	setTimeout(instalarAjustesMSU, 200);
	setTimeout(instalarAjustesMSU, 1000);
	setTimeout(instalarAjustesMSU, 2500);

	// MSU 1.9.0: у MSUPopup нет showRawText, но есть setForceQuit — он пишет
	// «Quit Game»/«Ok» напрямую в обход createTextButton/changeButtonText.
	// Обёртка showRawText оставлена на случай старого fallback-попапа Legends.
	var instalarPopupMSU = function ()
	{
		if (typeof MSUPopup === 'undefined') return;
		var proto = MSUPopup.prototype;
		if (typeof proto.setForceQuit === 'function' && proto.setForceQuit.__legendsRuPopup !== true)
		{
			var originalFQ = proto.setForceQuit;
			var envueltaFQ = function ()
			{
				var ret = originalFQ.apply(this, arguments);
				try
				{
					if (this.mOkButton)
					{
						var etiqueta = typeof this.mOkButton.findButtonText === 'function'
							? this.mOkButton.findButtonText() : this.mOkButton.find('.label');
						if (etiqueta && etiqueta.length) etiqueta.text(tr(D, etiqueta.text()));
					}
				}
				catch (e) {}
				return ret;
			};
			envueltaFQ.__legendsRuPopup = true;
			proto.setForceQuit = envueltaFQ;
		}
		if (typeof proto.setTitle === 'function' && proto.setTitle.__legendsRuPopup !== true)
		{
			var originalST = proto.setTitle;
			var envueltaST = function (_content)
			{
				var args = Array.prototype.slice.call(arguments);
				if (typeof _content === 'string') args[0] = tr(D, _content);
				var ret = originalST.apply(this, args);
				try { if (this.mTitle) this.mTitle.text(tr(D, this.mTitle.text())); } catch (e) {}
				return ret;
			};
			envueltaST.__legendsRuPopup = true;
			proto.setTitle = envueltaST;
		}
		if (typeof proto.showRawText === 'function' && proto.showRawText.__legendsRuPopup !== true)
		{
			var originalSRT = proto.showRawText;
			var envueltaSRT = function ()
			{
				var ret = originalSRT.apply(this, arguments);
				try { retoca(this.mFooterContainer, '.label', D); } catch (e) {}
				try { retoca(this.mContainer, '*', D); } catch (e) {}
				return ret;
			};
			envueltaSRT.__legendsRuPopup = true;
			proto.showRawText = envueltaSRT;
		}
	};
	instalarPopupMSU();
	setTimeout(instalarPopupMSU, 200);
	setTimeout(instalarPopupMSU, 1000);
	setTimeout(instalarPopupMSU, 2500);

	// Ставим общие обёртки классов после точечных, чтобы не наслаивать их
	// на уже обёрнутые методы (WorldObituaryScreen.loadFromData и др.).
	instalarClasesLegends();
	setTimeout(instalarClasesLegends, 200);
	setTimeout(instalarClasesLegends, 1000);
	setTimeout(instalarClasesLegends, 2500);
	setTimeout(instalarClasesLegends, 5000);

	// При включении позднего JS меню/экраны могли быть уже отрисованы.
	try
	{
		$('.world-town-screen, .camp-screen, .world-obituary-screen, .world-relations-screen, .character-screen').each(function ()
		{
			retoca($(this), '*', D);
			retocaVariables($(this));
		});
	} catch (e) {}
})();
