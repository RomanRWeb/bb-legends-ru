// Русские тексты MSU, зашитые в JS: кнопка «Настройки модов» и экран
// настроек. Файлы MSU не подменяются — методы оборачиваются, текст меняется
// после отрисовки; при изменении MSU скрипт просто ничего не трогает.
(function ()
{
	var subtitulo = 'Выберите мод из списка';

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

	if (typeof ModSettingsScreen !== 'undefined')
	{
		var pantalla = ModSettingsScreen.prototype;

		envuelve(pantalla, 'createDIV', function ()
		{
			this.mDialogContainer.findDialogTitle().html('Настройки модов');
			this.mDialogContainer.findDialogSubTitle().html(subtitulo);
			this.mContainer.find('.main-cancel-button').changeButtonText('Отмена');
			this.mContainer.find('.main-reset-button').changeButtonText('Сбросить');
			this.mContainer.find('.main-apply-button').changeButtonText('Применить');
			this.mContainer.find('.main-save-button').changeButtonText('Сохранить');
		});

		envuelve(pantalla, 'hide', function ()
		{
			this.mDialogContainer.findDialogSubTitle().html(subtitulo);
		});
	}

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
