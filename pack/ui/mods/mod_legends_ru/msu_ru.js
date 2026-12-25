// Русские тексты MSU, зашитые в JS: кнопка «Настройки модов» и экран
// настроек. Файлы MSU не подменяются — методы оборачиваются, текст меняется
// после отрисовки; при изменении MSU скрипт просто ничего не трогает.
(function ()
{
	// Точечный словарь экрана настроек MSU и настроек Legends, которые MSU
	// показывает по ID (без отдельной подписи): DefaultTooltip, ProgressBarValues…
	var ETIQUETAS = {
		'Mod Settings': 'Настройки модов',
		'MOD SETTINGS': 'Настройки модов',
		'Select a Mod From the List': 'Выберите мод из списка',
		'Cancel': 'Отмена',
		'Reset': 'Сбросить',
		'Apply': 'Применить',
		'Save': 'Сохранить',
		'Keybinds': 'Клавиши',
		'Campaign Options': 'Настройки кампании',
		'Map Options': 'Настройки карты',
		'New Campaign': 'Новая кампания',
		'Start Campaign': 'Начать кампанию',
		'DefaultTooltip': 'Стандартная подсказка',
		'ProgressBarValues': 'Значения на полосах',
		'Items': 'Предметы',
		'ItemDurability': 'Прочность предметов',
		'Skills': 'Навыки',
		'Stats': 'Характеристики'
	};

	var propio = function (_obj, _clave) { return Object.prototype.hasOwnProperty.call(_obj, _clave); };

	// Подсказки MSU к кнопкам футера и окна привязки клавиш (BasicTooltip).
	// Строки приходят из Squirrel и рисуются TooltipModule через XBBCODE;
	// переводим их перед разбором разметки, с запасом по пробелам/тегам.
	var TOOLTIPS_MSU = {
		'Cancel': 'Отмена',
		"Don't save changes.": 'Не сохранять изменения.',
		'Reset': 'Сбросить',
		'Resets all settings on this page.': 'Сбрасывает все настройки на этой странице.',
		'Apply': 'Применить',
		'Save all changes from every page without closing the screen.': 'Сохраняет все изменения со всех страниц, не закрывая экран.',
		'Save all changes': 'Сохранить все изменения',
		'Save all changes from every page and close the screen.': 'Сохраняет все изменения со всех страниц и закрывает экран.',
		'Add': 'Добавить',
		'Add another keybind.': 'Добавить ещё одну привязку клавиши.',
		'Save': 'Сохранить',
		'Save changes.': 'Сохранить изменения.',
		'Modify': 'Изменить',
		'Modify this keybind.': 'Изменить эту привязку клавиши.',
		'Delete': 'Удалить',
		'Delete this keybind.': 'Удалить эту привязку клавиши.'
	};
	var traducirTextoMSU = function (_s)
	{
		if (typeof _s !== 'string' || _s === '') return _s;
		if (propio(TOOLTIPS_MSU, _s)) return TOOLTIPS_MSU[_s];
		var limpio = _s.replace(/[\u200b-\u200d\ufeff]/g, '').replace(/\s+/g, ' ').replace(/^\s+|\s+$/g, '');
		if (propio(TOOLTIPS_MSU, limpio)) return TOOLTIPS_MSU[limpio];
		var sinTags = limpio.replace(/<[^>]*>/g, '').replace(/\s+/g, ' ').replace(/^\s+|\s+$/g, '');
		if (propio(TOOLTIPS_MSU, sinTags)) return TOOLTIPS_MSU[sinTags];
		var minus = sinTags.toLowerCase();
		for (var k in TOOLTIPS_MSU)
		{
			if (propio(TOOLTIPS_MSU, k) && k.toLowerCase() === minus) return TOOLTIPS_MSU[k];
		}
		return _s;
	};
	var instalarTooltipsMSU = function ()
	{
		if (typeof TooltipModule === 'undefined' || !TooltipModule.prototype) return;
		var proto = TooltipModule.prototype;
		var envuelveMetodo = function (_nombre)
		{
			if (typeof proto[_nombre] !== 'function' || proto[_nombre].__legendsRuMSU === true) return;
			var original = proto[_nombre];
			var envuelta = function (_parent, _data)
			{
				try
				{
					if (_data && typeof _data === 'object' && typeof _data.text === 'string')
					{
						var t = traducirTextoMSU(_data.text);
						if (t !== _data.text) _data.text = t;
					}
				}
				catch (e) {}
				return original.apply(this, arguments);
			};
			envuelta.__legendsRuMSU = true;
			proto[_nombre] = envuelta;
		};
		envuelveMetodo('addHeaderTitleDiv');
		envuelveMetodo('addHeaderDescriptionDiv');
		if (typeof proto.buildFromData === 'function' && proto.buildFromData.__legendsRuMSU !== true)
		{
			var original = proto.buildFromData;
			var envuelta = function (_data)
			{
				try
				{
					if (jQuery.isArray(_data))
					{
						for (var i = 0; i < _data.length; i++)
						{
							var e = _data[i];
							if (e && typeof e === 'object' && typeof e.text === 'string')
							{
								var t = traducirTextoMSU(e.text);
								if (t !== e.text) e.text = t;
							}
						}
					}
				}
				catch (e) {}
				return original.apply(this, arguments);
			};
			envuelta.__legendsRuMSU = true;
			proto.buildFromData = envuelta;
		}
	};
	var instalarXBBCODEMSU = function ()
	{
		if (typeof XBBCODE === 'undefined' || !XBBCODE || typeof XBBCODE.process !== 'function' || XBBCODE.process.__legendsRuMSU === true) return;
		var original = XBBCODE.process;
		var envuelta = function (_data)
		{
			try
			{
				if (_data && typeof _data === 'object' && typeof _data.text === 'string')
				{
					var t = traducirTextoMSU(_data.text);
					if (t !== _data.text) _data.text = t;
				}
			}
			catch (e) {}
			return original.apply(this, arguments);
		};
		envuelta.__legendsRuMSU = true;
		XBBCODE.process = envuelta;
	};
	var instalarHtmlTooltipMSU = function ()
	{
		if (typeof $ === 'undefined' || !$.fn || typeof $.fn.html !== 'function' || $.fn.html.__legendsRuTooltipMSU === true) return;
		var originalHtml = $.fn.html;
		var envueltaHtml = function (_val)
		{
			if (typeof _val === 'string' && this && typeof this.closest === 'function' && this.closest('.tooltip-module').length > 0)
			{
				try
				{
					var nuevo = _val;
					for (var k in TOOLTIPS_MSU)
					{
						if (!propio(TOOLTIPS_MSU, k)) continue;
						// Длинные фразы-описания заменяем и внутри HTML-разметки XBBCODE.
						if (k.length > 7 && nuevo.indexOf(k) !== -1)
							nuevo = nuevo.split(k).join(TOOLTIPS_MSU[k]);
					}
					var limpio = nuevo.replace(/<[^>]*>/g, '').replace(/^\s+|\s+$/g, '');
					if (propio(TOOLTIPS_MSU, limpio)) nuevo = nuevo.replace(limpio, TOOLTIPS_MSU[limpio]);
					if (nuevo !== _val)
					{
						var args = Array.prototype.slice.call(arguments);
						args[0] = nuevo;
						return originalHtml.apply(this, args);
					}
				}
				catch (e) {}
			}
			return originalHtml.apply(this, arguments);
		};
		envueltaHtml.__legendsRuTooltipMSU = true;
		$.fn.html = envueltaHtml;
	};
	var arreglaTooltipDOM = function ()
	{
		try
		{
			if (typeof $ === 'undefined') return;
			// Ищем во всех контейнерах подсказок (на случай нескольких/скрытых).
			var raices = $('.tooltip-module');
			if (!raices || raices.length === 0) return;
			raices.find('*').each(function ()
			{
				var e = $(this);
				if (e.children().length > 0) return;
				var texto = e.text();
				if (typeof texto !== 'string' || texto === '') return;
				var t = traducirTextoMSU(texto);
				if (t !== texto) e.text(t);
			});
			// Запасной вариант: подписи, если контейнер не имеет класса tooltip-module.
			$('.description-font-small, .description, .title-text').each(function ()
			{
				var e = $(this);
				if (e.children().length > 0) return;
				var texto = e.text();
				if (typeof texto !== 'string' || texto === '') return;
				var t = traducirTextoMSU(texto);
				if (t !== texto) e.text(t);
			});
		}
		catch (e) {}
	};
	instalarTooltipsMSU();
	instalarXBBCODEMSU();
	instalarHtmlTooltipMSU();
	setTimeout(instalarTooltipsMSU, 200);
	setTimeout(instalarTooltipsMSU, 1000);
	setTimeout(instalarTooltipsMSU, 2500);
	setTimeout(instalarXBBCODEMSU, 200);
	setTimeout(instalarXBBCODEMSU, 1000);
	setTimeout(instalarXBBCODEMSU, 2500);
	setTimeout(instalarHtmlTooltipMSU, 1000);
	setInterval(arreglaTooltipDOM, 100);
	try
	{
		document.addEventListener('mouseover', function ()
		{
			setTimeout(arreglaTooltipDOM, 0);
			setTimeout(arreglaTooltipDOM, 200);
			setTimeout(arreglaTooltipDOM, 450);
		}, true);
	}
	catch (e) {}

	var traduceArbol = function (_raiz)
	{
		if (!_raiz || !_raiz.find) return;
		_raiz.find('*').each(function ()
		{
			var e = $(this);
			if (e.children().length > 0) return;
			// Не трогаем поля ввода и значения настроек (enum-кнопки, попапы
			// массивов): там могут встречаться те же слова «Items», «Skills».
			if (e.is('input, textarea, select, script, style')) return;
			if (e.closest('.setting-content-container').length > 0) return;
			var texto = e.text();
			var clave = typeof texto === 'string' ? texto.trim() : '';
			if (clave !== '' && propio(ETIQUETAS, clave)) e.text(ETIQUETAS[clave]);
		});
	};

	var traducePantalla = function (_m)
	{
		if (!_m) return;
		try { if (_m.mContainer) traduceArbol(_m.mContainer); } catch (e) {}
	};

	// Rosetta переводит имя страницы (Campaign Options -> Настройки кампании),
	// а msu_new_campaign_dialog.js сравнивает его с английским. Поэтому
	// оформление окна новой кампании определяем по id страницы (он не
	// переводится) и заново выставляем после оригинального switchToPage.
	var aplicaDialogo = function (_m)
	{
		if (!_m || !_m.mActivePage || !_m.mDialogContainer) return;
		var pagina = _m.mActivePage;
		var id = pagina.id || '';
		var nombre = pagina.name || '';
		var esCampana = id === 'Campaign Options' || id === 'Map Options'
			|| nombre === 'Campaign Options' || nombre === 'Map Options'
			|| nombre === 'Настройки кампании' || nombre === 'Настройки карты';
		try
		{
			var dialogo = _m.mDialogContainer;
			var titulo = typeof dialogo.findDialogTitle === 'function'
				? dialogo.findDialogTitle() : dialogo.find('.title');
			var botonGuardar = dialogo.find('.main-save-button .label');
			var contenido = (_m.mContainer && typeof _m.mContainer.findDialogContentContainer === 'function')
				? _m.mContainer.findDialogContentContainer() : _m.mContainer;
			var lista = contenido.find('.l-list-container');
			var panelPagina = contenido.find('.l-page-container');
			if (esCampana)
			{
				if (titulo && titulo.length) titulo.text(ETIQUETAS['New Campaign']);
				if (botonGuardar && botonGuardar.length) botonGuardar.text(ETIQUETAS['Start Campaign']);
				if (lista && lista.length) lista.hide();
				if (panelPagina && panelPagina.length) panelPagina.css('left', '13rem');
			}
			else
			{
				if (titulo && titulo.length) titulo.text(ETIQUETAS['Mod Settings']);
				if (botonGuardar && botonGuardar.length) botonGuardar.text(ETIQUETAS['Save']);
				if (lista && lista.length) lista.show();
				if (panelPagina && panelPagina.length) panelPagina.css('left', '26rem');
			}
		}
		catch (e) {}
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

	var instalarMSU = function ()
	{
		if (typeof ModSettingsScreen === 'undefined') return;
		var pantalla = ModSettingsScreen.prototype;
		if (pantalla.__legendsRuMSU === true) return;
		pantalla.__legendsRuMSU = true;
		var refresca = function ()
		{
			traducePantalla(this);
			aplicaDialogo(this);
			var self = this;
			setTimeout(function () { traducePantalla(self); aplicaDialogo(self); }, 0);
			setTimeout(function () { traducePantalla(self); aplicaDialogo(self); }, 100);
		};
		envuelve(pantalla, 'createDIV', refresca);
		envuelve(pantalla, 'show', refresca);
		envuelve(pantalla, 'switchToPanel', refresca);
		envuelve(pantalla, 'switchToPage', refresca);
		envuelve(pantalla, 'updateSetting', refresca);
	};
	instalarMSU();
	setTimeout(instalarMSU, 200);
	setTimeout(instalarMSU, 1000);
	setTimeout(instalarMSU, 2500);

	// Кнопка «Mod Options» на главном экране уже отрисована к моменту загрузки
	// этого файла; в остальных меню она создаётся позже через createTextButton.
	try
	{
		$('.ui-control .label').filter(function () { return $(this).text() === 'Mod Options'; })
			.html('Настройки модов');
	}
	catch (e) {}

	if (typeof MainMenuModule !== 'undefined'
		&& typeof MainMenuModule.prototype.addModOptionsButton === 'function')
	{
		var addModOptionsButton = MainMenuModule.prototype.addModOptionsButton;
		MainMenuModule.prototype.addModOptionsButton = function ()
		{
			var createTextButton = $.fn.createTextButton;
			$.fn.createTextButton = function (_text)
			{
				var args = Array.prototype.slice.call(arguments);
				if (_text === 'Mod Options') args[0] = 'Настройки модов';
				return createTextButton.apply(this, args);
			};
			try { return addModOptionsButton.apply(this, arguments); }
			finally { $.fn.createTextButton = createTextButton; }
		};
	}
})();
