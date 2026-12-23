# История на промените

## v0.5.0 — Вградено в играта

- Rich Presence е таб в Options → Settings → Discord. Steamodded не е нужен.
- Endless вече не показва „Победа“ до края, а загубата там е загуба.
- Options в главното меню вече не показва „Пауза“ и Ante 1.
- Discord е вътре в launcher-а и във всяко APK от Python и Termux. Няма файл за сваляне и няма стъпки.
- Изключен е, докато играчът не го включи.
- Нищо не се компилира: играта вика библиотеката на Discord направо. NDK, Android SDK и отделните скриптове отпаднаха.
- Options → Diagnostics показва защо Discord не е тръгнал.
- Един и същ статус не се праща на всеки 5 секунди. Когато Discord липсва, нов опит има на 30 секунди.
- „Български“ е винаги в списъка с езици за статуса.
- Думите в българския статус са като в превода на играта: „Тесте“, „Готов за нова партия“, „Предизвикателство на деня“.
- Инструментите за вграждане в по-стар fork са премахнати.

## v0.4.0 — Termux ARM64 еднокоманден build

- Добавен е `tools/termux_setup.py` за автоматична подготовка на Termux пакетите, NDK r25c за ARM64 host, Android SDK platform `android.jar` и инструмента D8.
- Добавено е директно инсталиране на Android SDK Platform от официалния Google repository XML с проверка на checksum; Google SDK лицензът се потвърждава изрично от потребителя.
- Добавено е откриване на Termux NDK r25c release asset чрез GitHub API, проверка на ревизията и пробно стартиране на `clang++`.
- Добавен е `tools/termux-build.sh`: SDK staging → Termux native build → оригиналният upstream `termux-build.sh` (с препращане на опциите) → съществуващият pre-sign injection hook. Запазват се Steamodded/CRT/Readabletro prompts и копирането в Downloads.
- Native CMake build избира Termux Ninja, когато е наличен.
- Termux режимът изисква base APK за byte-identical `libc++_shared.so` проверка; несъвместим NDK runtime се отхвърля преди APK инжекцията.
- Proprietary Discord AAR и компилираните Discord `.so` файлове остават извън публичния patch.
- Добавени са unit тестове за NDK release asset подбор, SDK platform metadata, Termux проверки и shell wrapper syntax, JDK fallback и засичане на изоставения Play Store build (35 теста общо).

## v0.3.0 — Автоматичен pre-sign build hook

- Инсталаторът автоматично patch-ва upstream `build.py` чрез AST-проверка.
- Hook-ът се изпълнява в началото на `_sign_apk(signer)`, преди desktop/Termux signer-а.
- Нов `build_hook.py` обединява APKTool decode, Activity/manifest/native injection, rebuild, DEX append и payload проверки.
- Използва съществуващия APKTool от LMM `WORKDIR`; не добавя втори APK builder.
- SDK AAR/native/DEX SHA-256 consistency gate.
- Временна работна папка и атомарна замяна на APK само след успех.
- Режими `BALATRO_DISCORD_RPC=auto|1|off`; стандартният build не е блокиран, когато AAR не е stage-нат.
- Windows D8 `.bat` поддръжка.
- Root `.gitignore` защита за SDK/vendor/build и backup файловете.
- Нови тестове за patcher idempotence, hook order, SDK-absent fallback, APKTool discovery и fork installer.

## v0.2.0

- SDK staging and native build automation.
- Android Activity bootstrap and DEX payload tools.
- Bulgarian localization and Lua presence smoke tests.
