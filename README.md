# Gothic 1 Remake па-беларуску

Поўны аматарскі пераклад тэксту гульні **[Gothic 1 Remake](https://store.steampowered.com/app/1297900/)** на беларускую мову (клясычны правапіс, тарашкевіца). Перакладзена ўсё, што чытае гулец: субтытры дыялёгаў і кат-сцэнаў, выбары ў размовах, фонавыя рэплікі, заданьні і дзёньнік, кнігі і лісты, прадметы, уменьні, імёны, загрузачныя экраны, мэню і налады (42 906 радкоў). Агучка застаецца арыгінальнай. Грубая мова вязьняў і мат не зьмякчаліся.

**Аўтар перакладу:** mashninski · Telegram: [t.me/mashninski](https://t.me/mashninski)

**Вэрсія перакладу:** 1.1 · **Гульня:** Steam build 26394867, Windows · **[⬇️ Спампаваць](https://github.com/mashninski/Gothic1Remake-belarusizatar/releases/latest/download/Gothic1Remake_Belarusian_v1.1.zip)** (1,2 МБ)

<br>

### Як усталяваць

1. Спампуй архіў і распакуй у любую папку (лепш не ў папку гульні).
2. Зачыні гульню і двойчы пстрыкні `Install.bat`. Усталёўшчык сам знойдзе гульню ў Steam. Калі ня знойдзе, спытае папку з `G1R-Win64-Shipping.exe` (Steam: правая кнопка на гульні → Кіраваньне → Прагледзець лякальныя файлы).
3. Запусьці гульню і выберы Налады → Гульня → Мова тэксту → «Беларуская». Мова агучкі (English, Deutsch, Polski, Русский…) выбіраецца там жа, асобна.

Без скрыптоў: скапіюй папку `BelarusianTranslation` з архіва ў `<папка гульні>\G1R\Mods\` (калі папкі `Mods` няма, ствары яе).

<br>

### Што зьмяняецца ў папцы гульні

Дадаецца толькі папка мода `G1R\Mods\BelarusianTranslation`. Пераклад падключаецца праз афіцыйны Gothic 1 Remake Modkit: файлы гульні не перапісваюцца, захаваньні не чапаюцца. Гульня сама будуе кэш перакладу `G1R\Story\Cache\AlkimiaLocalization_<лічбы>.lcache`. Копія пакета і журнал — у `%LOCALAPPDATA%\G1R-Belarusian`.

Пераклад прывязаны да ідэнтыфікатараў радкоў гульні, таму пасьля абнаўленьняў Steam ён звычайна працуе далей: новыя радкі проста будуць па-ангельску, пакуль ня выйдзе новая вэрсія перакладу.

<br>

### Калі нешта ня так

- **«Беларускай» няма ў сьпісе моваў.** Steam пры праверцы цэласнасьці ці пераўсталёўцы прыбраў папку `Mods`. Запусьці `Reapply.bat`. `Check.bat` паказвае, ці ўсталяваны пераклад і на якой вэрсіі гульні ты гуляеш.
- **«Спачатку закрыйце гульню».** Зачыні гульню і правер у Дыспэтчары задач, што `G1R-Win64-Shipping.exe` не працуе.
- **«Доступ забаронены».** Гульня ў `C:\Program Files (x86)`: запусьці `Install.bat` (ці `Reapply.bat`, `Uninstall.bat`) ад імя адміністратара.
- **SmartScreen ці антывірус папярэджвае пра скрыпты.** Так бывае са скрыптамі з інтэрнэту. `patch.ps1` можна прачытаць у Нататніку. У SmartScreen: «Падрабязьней» → «Выканаць у любым выпадку».
- **Частка тэксту па-ангельску.** Гэта новыя ці зьмененыя радкі з абнаўленьня гульні, іх дадасьць наступная вэрсія перакладу.
- **Steam Deck / Linux.** Не правяралася: усталёўшчык зроблены для Windows. Ручная ўсталёўка (капіяваньне папкі `BelarusianTranslation` у `G1R\Mods\`) павінна працаваць і там.

<br>

### Як выдаліць

Зачыні гульню і двойчы пстрыкні `Uninstall.bat` (з архіва або з `%LOCALAPPDATA%\G1R-Belarusian\kit`). Папка мода і кэш перакладу пойдуць у Кошык, захаваньні і налады застануцца. Калі ў наладах была выбраная «Беларуская», выберы мову нанова.

<br>

### Вядомыя абмежаваньні

- Назвы на вокладках кніг гульня не малюе для кірыліцы (дэкаратыўны шрыфт без кірылічных літар). Так і ў расейскай вэрсіі гульні. Тэкст старонак — па-беларуску.
- У фінальных тытрах пераклад ня згаданы: гульня чытае тытры толькі са свайго файла. Аўтар перакладу пазначаны ў апісаньні налады «Мова тэксту».
- Ці ўплывае мод на дасягненьні Steam — невядома.
- Назвы старых захаваньняў застаюцца на той мове, на якой іх рабілі.
- Пра памылкі пішы ў [Issues](https://github.com/mashninski/Gothic1Remake-belarusizatar/issues): месца ў гульні, цытата, па магчымасьці скрыншот.

<br>

### Па-расейску / In English

<details>
<summary>Как установить</summary>

1. Скачайте архив по ссылке «Спампаваць» выше и распакуйте в любую папку (лучше не в папку игры).
2. Закройте игру и дважды щёлкните `Install.bat`. Установщик сам найдёт игру в Steam или спросит папку с `G1R-Win64-Shipping.exe`.
3. Запустите игру: Настройки → Игра → Язык текста → «Беларуская». Язык озвучки выбирается отдельно.

Добавляется только папка мода `G1R\Mods\BelarusianTranslation` (официальный Modkit), файлы игры и сохранения не затрагиваются. Без скриптов: скопируйте папку `BelarusianTranslation` из архива в `<папка игры>\G1R\Mods\`. Удаление: `Uninstall.bat`. Если после проверки файлов Steam язык пропал: `Reapply.bat`. «Отказано в доступе»: запустите `Install.bat` от имени администратора.
</details>

<details>
<summary>How to install</summary>

1. Download the archive via the «Спампаваць» link above and extract it to any folder (not the game folder).
2. Close the game and double-click `Install.bat`. It finds the game in your Steam libraries or asks for the folder with `G1R-Win64-Shipping.exe`.
3. Start the game: Settings → Game → Text language → «Беларуская». The voice-over language is chosen separately.

Only the mod folder `G1R\Mods\BelarusianTranslation` is added (official Modkit); game files and saves are not touched. Manual install: copy the `BelarusianTranslation` folder from the archive into `<game folder>\G1R\Mods\`. Uninstall: `Uninstall.bat`. If the language disappears after Steam verifies files: `Reapply.bat`. "Access denied": run `Install.bat` as administrator. Book-cover titles are not drawn for Cyrillic (same in the Russian version); the final credits do not mention the translation. Windows only for the installer.
</details>

<br>

### Пра праект

Пераклад зроблены з ангельскай па глясарыі з 342 артыкулаў (Сьпячы, Стары лягер, рудны барон, найміт і г.д.). Вычытка: моўны праход па ўсіх 25 727 адзінках, скан 19 384 словаформаў, літаратурны праход па 23 391 адзінцы, асобная праверка інтэрфэйсу і незалежная выбарка. Праблем у фінальнай выбарцы: 0,7 істотных на 1000 радкоў. Для вэрсіі 1.1 увесь тэкст яшчэ двойчы перачытаны цалкам, радок за радком побач з арыгіналам, і зьвераны па слоўніках; выпраўлена каля 1900 рэплік і надпісаў.

Мод афіцыйнага фармату Gothic 1 Remake Modkit: новы набор моваў «Беларуская» без агучкі і YAML-файлы з беларускімі радкамі па ідэнтыфікатарах. У рэпазыторыі: `BelarusianTranslation/` — сам мод (тое ж, што ў архіве), `installer/` — усталёўшчык (PowerShell; чакае папку `BelarusianTranslation` побач з сабой, як у архіве рэліза). Арыгінальных тэкстаў і файлаў гульні тут няма.

<br>

### Ліцэнзіі

Усталёўшчык і канфігурацыя мода — MIT ([LICENSE.md](LICENSE.md)). Беларускія радкі — вытворны ад гульні зьмест: паводле THQ Nordic Modding Policy яны распаўсюджваюцца толькі бясплатна і працуюць толькі з купленай гульнёй. Тэрміналёгія абапіраецца на «[Дапаможнік для перакладчыкаў фэнтэзі](https://docs.google.com/document/d/1UXVF6uktrqd1EcK4CvzN9iXP7y7oxuxtvQg0EbRbygg/)» (вэрсія 0.5, CC BY-SA 4.0). Правапіс — «Беларускі клясычны правапіс. Збор правілаў» (2005), праверка — hunspell spell-be-tarask.

This is an unofficial modification. It is not made, endorsed or supported by THQ Nordic.

Gothic 1 Remake © THQ Nordic GmbH, распрацоўка — Alkimia Interactive. Неафіцыйны аматарскі праект. Аўтар перакладу — mashninski.
