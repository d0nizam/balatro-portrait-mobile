# Balatro Discord Rich Presence — native Android интеграция

## Какво добавя този PR

- Вграден Discord Social SDK Android bridge за Balatro Portrait Mobile (`discord-rpc/native/`).
- Steamodded Lua мод в `src/install_mods/BalatroDiscordRPC/`, който публикува състоянието на играта директно от Android устройството и се пакетира автоматично в `Game.love` от `build.py`.
- Discord Rich Presence, който използва активната локализация на Balatro; езикът на статуса може да е „Като езика на играта“ или всеки език от `G.LANGUAGES` (вградените езици на играта и добавените от модове през Steamodded).
- Вграден публичен Discord Application ID: модът работи без ръчно въвеждане и без поле за Application ID в настройките.
- Discord Rich Presence арт: `balatro_logo` (голяма картинка) и `icon_joker`/`icon_daily`/`icon_win`/`icon_lose` (малка иконка според състоянието), подавани през `discordpp::ActivityAssets`. Големият tooltip показва колодата, залога и активните жокери (с настройки за показване/скриване). 1024×1024 PNG файловете са в `discord-rpc/assets/rich-presence/` за качване в Developer Portal → Rich Presence → Art Assets; голямото лого е съставено от логото в файловете на играта (`resources/textures/2x/balatro.png`), а малките икони са оригинални.
- Автоматичен избор в build-а: `termux-build.sh`/`build.py` питат само `Add Discord Rich Presence? [y/N]`. При „да“ `auto_setup.py` зарежда локален env файл (`~/.discord-sdk-env`/`discord-rpc/sdk.env`), намира SDK-а (Downloads/private URL/staged AAR) и reference APK-а, подготвя native bridge-а и инжектира интеграцията; при „не“ модът не се пакетира и hook-ът се изключва.
- Java bootstrap, закачен към `org.love2d.android.GameActivity.onCreate()` чрез smali.
- Автоматичен build hook в `_sign_apk(signer)`: APKTool decode, manifest/Activity/native injection, rebuild, DEX append, payload validation и връщане към оригиналното подписване.
- SHA-256 проверка, че AAR-ът, Java DEX и native `.so` са от една и съща версия на Discord SDK.
- Без OAuth/user token, отделно companion приложение или PC bridge по време на игра.

## Инсталация и build

В това repository модът и hook-ът вече са налични; не е нужен `install_into_fork.py`.
Еднократно се stage-ва официалният Discord SDK (извън git) и се компилира native bridge-ът:

```bash
# Termux (ARM64), една команда:
bash discord-rpc/tools/termux-build.sh --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk" -- --steamodded

# Desktop:
python3 discord-rpc/tools/prepare_discord.py --sdk /path/to/DiscordSocialSdk.zip --reference-apk /path/to/balatro-portrait-mobile.apk --abi arm64-v8a
```

След това обикновеният `python3 build.py` инжектира Discord интеграцията преди подписване.
Официалният SDK AAR се изтегля от Discord Developer Portal и остава в gitignored `discord-rpc/vendor/`.
За собствен build/CI SDK-ът може да се тегли ефимерно от private repo/release asset чрез `BALATRO_DISCORD_SDK_URL` + `BALATRO_DISCORD_SDK_TOKEN` (+ `BALATRO_DISCORD_SDK_SHA256`) или `--sdk-url`/`--sdk-sha256`; токенът се чете само от environment и не се записва в repo/metadata. Локалните входове приемат ZIP, папка или директен `.aar`.
Ако SDK не е stage-нат, стандартният upstream build продължава без Discord инжекция (`BALATRO_DISCORD_RPC=auto`).
За задължителен build: `BALATRO_DISCORD_RPC=1`.

## Безопасност на build процеса

- `build.py` hook-ът е маркиран с BEGIN/END блокове и е идемпотентен.
- `discord-rpc/tools/patch_build.py` проверява AST, функцията и очакваните upstream символи; отказва да редактира непознат build pipeline (използва се само за по-стари fork-ове).
- APK се инжектира във временна директория и се заменя атомарно едва след валидиране.
- При грешка оригиналният unsigned APK остава непроменен и upstream signer не се изпълнява.
- Proprietary SDK файловете (AAR, `.so`, build output) не са част от repository-то и са в `.gitignore`.

## Проверки

- `python discord-rpc/tests/test_patch.py` — 35 теста за build hook-а, SDK metadata, Termux NDK selector, Android platform repository parser, JDK fallback, Play Store Termux detection, Activity smali hook, DEX append, Lua mod файлове и shell wrapper syntax.
- `python -m py_compile build.py tools/patches.py discord-rpc/tools/*.py`
- `python tests/patches_test.py && python tools/patches.py lint`
- LuaJIT syntax check на мода и `discord-rpc/tests/lua_presence_smoke.lua`.
- CI smoke build пакетира `install_mods/BalatroDiscordRPC/` в `Game.love`.

Тестовете не заменят компилация с реалния Discord AAR/NDK или тест на физическо устройство; това остава за среда с предоставен официален SDK и Android телефон.
