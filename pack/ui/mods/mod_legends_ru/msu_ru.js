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
		'DefaultTooltip': 'Стандартная подсказка',
		'ProgressBarValues': 'Значения на полосах',
		'Items': 'Предметы',
		'ItemDurability': 'Прочность предметов',
		'Skills': 'Навыки',
		'Stats': 'Характеристики'
	};

	var propio = function (_obj, _clave) { return Object.prototype.hasOwnProperty.call(_obj, _clave); };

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
			var self = this;
			setTimeout(function () { traducePantalla(self); }, 0);
			setTimeout(function () { traducePantalla(self); }, 100);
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
