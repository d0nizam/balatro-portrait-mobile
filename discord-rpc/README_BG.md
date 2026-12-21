# Balatro Discord RPC — native Android интеграция

**Изцяло в Balatro Portrait Mobile. Без компютър по време на игра. Без companion приложение. Без Discord user token.**

Тази интеграция е част от [`LoreanXavier/balatro-portrait-mobile`](https://github.com/LoreanXavier/balatro-portrait-mobile) и включва Steamodded мод, C++ обвивка за Discord Social SDK, Android Activity hook и инструменти за компилиране/вграждане в APK.

> **Статус:** сорс кодът, build hook-ът и SDK staging/build инструментите са в repository-то. Proprietary Discord AAR-ът и компилираните native библиотеки не са включени и се получават локално от Discord Developer Portal. Без тях стандартният build продължава като обикновен upstream build (`BALATRO_DISCORD_RPC=auto`).

## Как изглежда интеграцията

```text
Balatro (LÖVE / Android)
   ├─ Steamodded мод: BalatroDiscordRPC
   │    ├─ чете G.GAME / Blind / Round / Jokers
   │    ├─ използва localize() за активния език
   │    └─ вика FFI функциите на native bridge
   │
   ├─ Android DiscordRpcBootstrap
   │    └─ извиква DiscordSocialSdkInit от GameActivity.onCreate()
   │
   └─ libbalatro_discord_rpc.so
        └─ Discord Social SDK → Discord Android app → Rich Presence
```

Lua модът **не** се опитва да разговаря с Discord Gateway самостоятелно. C++ bridge използва официалния Discord Social SDK. За Android Rich Presence през RPC SDK 1.10+ не изисква OAuth `Authorize()` или `Connect()` — необходимо е Discord приложението да е инсталирано и вписано, както и вграденият в мода Discord Application ID (по подразбиране) или негов override. Виж [официалната документация за Rich Presence](https://docs.discord.com/developers/discord-social-sdk/development-guides/setting-rich-presence).

## Какво влиза в пакета

| Път | Предназначение |
|---|---|
| `src/install_mods/BalatroDiscordRPC/` | Steamodded мод и настройки на Rich Presence |
| `native/` | C++20 wrapper и CMake конфигурация |
| `android/` | Java bootstrap, извикан директно от `GameActivity.onCreate()` |
| `tools/stage_discord_sdk.py` | Намира официалния AAR в SDK ZIP/папка/директен `.aar` или private HTTPS URL, валидира ABI и записва SHA-256 |
| `assets/rich-presence/` | 1024×1024 PNG икони за Discord Rich Presence (`balatro_logo` от логото на играта; `icon_joker`, `icon_daily`, `icon_win`, `icon_lose` оригинални) |
| `tools/prepare_discord.py` | SDK staging и native build; има desktop и Termux режим |
| `tools/termux_setup.py` | Подготвя ARM64 Termux packages, NDK r25c и Google `android.jar` |
| `tools/termux-build.sh` | Една команда за Termux: setup → native build → оригинален Balatro APK build |
| `tools/build_native.py` | Компилира C++ bridge-а и подготвя native `.so` файловете |
| `tools/inject_apk.py` | Подготвя manifest, Activity hook и native библиотеки; генерира DEX payload отделно |
| `tools/add_dex_payload.py` | Добавя DEX payload-а към APK преди zipalign и подписване |
| `tools/patch_build.py` | AST-проверка и автоматично закачане към upstream `_sign_apk(signer)` |
| `tools/build_hook.py` | Пълният decode → inject → rebuild → DEX → validation етап преди signer-а |
| `tools/install_into_fork.py` | Копира източниците и включва hook-а в локален fork |
| `tests/` | Статични проверки на patch-а |

## 1. Добавяне към твоя fork

В това repository всичко вече е свързано: модът е в `src/install_mods/BalatroDiscordRPC/`
(проследяван от git чрез изключение в `.gitignore`), а `build.py` съдържа Discord hook-а
непосредствено преди `_sign_apk(signer)`. Не е нужен допълнителен install етап.

За по-стар fork без интеграцията може да се използва:

```bash
python3 discord-rpc/tools/install_into_fork.py /path/to/balatro-portrait-mobile
```

Скриптът копира мода в `src/install_mods/BalatroDiscordRPC/`, инструментите в
`discord-rpc/`, добавя Discord hook към `build.py` и прави оригинален backup
`build.py.balatro-discord-rpc.bak`. Повторното инсталиране е безопасно и не
създава дублиран hook.

`build.py` пакетира файловете от `src/` в `Game.love` чрез обхождане на директорията, включително `src/install_mods/`. Така Lua модът се включва в играта при следващото изграждане на APK. Само добавянето на Lua мода обаче не е достатъчно: native SDK частта също трябва да бъде включена в Android APK shell-а. Не променяме Steamodded loader-а и не добавяме отделен инсталатор за модове.

## 2. Discord Application ID и Discord Developer Portal

Модът идва с **вграден публичен Discord Application ID** (`1584301502133051394`) и работи без ръчно въвеждане. В настройките няма поле за Application ID. Крайният потребител не трябва да създава Discord приложение, нито да въвежда ID.

За да работи Rich Presence, приложението с този ID трябва да е регистрирано в Discord Developer Portal със Social SDK достъп. Това е еднократно условие за поддържащия мода.

Discord Developer Portal остава нужен само за изтеглянето на официалния proprietary Android C++ Social SDK ZIP (няма публичен Maven пакет или package manager, който легално да го достави). След като SDK ZIP-ът е наличен, `prepare_discord.py` автоматично намира AAR-а вътре в него, валидира Prefab header-а, Java класовете и ABI библиотеките, записва SHA-256 и го поставя в gitignored `discord-rpc/vendor/`.

1. Отвори [Discord Developer Portal](https://discord.com/developers/applications).
2. За нормален build не е нужен нов Application — вграденият ID вече е готов за ползване. Ако поддържаш собствено приложение, създай/избери Application и активирай/поискай достъп до **Discord Social SDK**.
3. Изтегли официалния Android C++ Social SDK ZIP от Downloads и го запази локално. Не го добавяй в Git.
4. Ако поддържащият смени default ID, обновява се само `DEFAULT_APPLICATION_ID` в `src/install_mods/BalatroDiscordRPC/lib/presence.lua`.

Application ID е публичен идентификатор, не парола. Не въвеждай user token, bot token, OAuth client secret или парола никъде в този мод.

**Не качвай AAR-а и proprietary SDK библиотеките в публичния fork**, освен ако актуалните условия на Discord изрично не позволяват това. Затова `.gitignore` ги изключва.

### Автоматично избиране: само „Discord Rich Presence? да/не“

Нормалният build вече пита един въпрос: **`Add Discord Rich Presence? [y/N]`** (в `termux-build.sh` и в интерактивния `build.py`).
- Отговор **не** → модът не се пакетира в `Game.love` и Discord инжекцията се пропуска.
- Отговор **да** → скриптът автоматично намира SDK-а, подготвя native bridge-а и инжектира интеграцията. Не е нужна отделна команда или флагове.

Автоматичният setup (`discord-rpc/tools/auto_setup.py`) търси SDK в този ред:
1. `BALATRO_DISCORD_SDK_ZIP` (ако е зададен);
2. `BALATRO_DISCORD_SDK_URL` (private артефакт, с `BALATRO_DISCORD_SDK_TOKEN` и `BALATRO_DISCORD_SDK_SHA256`);
3. свален файл в `~/storage/downloads/` (`DiscordSocialSdk*.zip`, `DiscordSocialSdk*.aar`, `discord_partner_sdk*.aar`);
4. вече stage-нат AAR в `discord-rpc/vendor/`.

Тези настройки не е нужно да се въвеждат всяка сесия: сложи ги в `~/.discord-sdk-env` или `discord-rpc/sdk.env` (и двата са gitignored; виж `discord-rpc/sdk.env.example`) и скриптът ги зарежда сам. Ако имаш зададени environment променливи, те имат приоритет.

### Частен SDK артефакт за твоя build / CI

Ако поддържаш собствен build (или CI), пази официалния SDK AAR/ZIP в **private** GitHub repo или private release asset — извън публичния fork. Пример за `~/.discord-sdk-env`:

```bash
BALATRO_DISCORD_SDK_URL="https://api.github.com/repos/<owner>/<private-repo>/releases/assets/<asset-id>"
BALATRO_DISCORD_SDK_TOKEN="<token with read access to that private repo>"
BALATRO_DISCORD_SDK_SHA256="<sha256 of the staged discord_partner_sdk.aar>"
```

След това просто пусни `bash termux-build.sh` и отговори `y` на въпроса за Discord Rich Presence. Ръчните флагове `--sdk-url`/`--sdk-sha256` и `discord-rpc/tools/termux-build.sh` остават налични за напреднали/скриптове.
Токенът се чете **само** от environment/локалния env файл, не от command line, не се записва в metadata/логове и не се изпраща при пренасочване към друг host. URL-ът трябва да е `https://` (или публично достъпен, ако не подаваш token).

`stage_discord_sdk.py` и `prepare_discord.py` приемат и локален **ZIP**, извлечена **папка** или директно гол **`.aar`** файл. За Termux reference APK-ът за `libc++_shared.so` проверката също се намира автоматично (свален `balatro-portrait-mobile.apk`, предишен build или upstream LÖVE base APK).

## 3. Изграждане директно в Termux (ARM64)

Този patch вече има отделен Termux pipeline. Не е необходим компютър, Android
Studio или desktop x86_64 SDK binary. Използва Termux packages за CMake/Ninja/JDK/D8/AAPT2,
Termux-hosted ARM64 NDK r25c и само `android.jar` от официалния Android SDK.

Еднократно изпълни `termux-setup-storage` и разреши достъпа до споделеното
хранилище. Дръж fork checkout-а в `~/` (не в `/sdcard`/`~/storage/shared`,
което е `noexec`). Копирай официалния Discord Social SDK ZIP и оригиналния Balatro APK в
`~/storage/downloads/` (можеш да използваш и други пътища). След това от root
на fork-а изпълни: 

```bash
bash discord-rpc/tools/termux-build.sh \
  --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" \
  --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk" \
  -- --steamodded
```

Първото изпълнение инсталира необходимите Termux пакети (избира OpenJDK 17, 21
или наличния `openjdk` според mirror-а), изтегля/проверява Termux NDK r25c,
взема официалния Google Android SDK Platform `android.jar`,
компилира Discord C++ bridge и след това извиква оригиналния `termux-build.sh` на проекта.
Така се запазват оригиналните въпроси за Steamodded, Readabletro, CRT и импорта на save, както и автоматичното копиране на готовия APK в Downloads. При липсваща SDK платформа ще поиска изрично приемане на Android SDK лиценза.
При GitHub NDK asset без публикувана SHA-256 digest ще покаже локално изчислената
сума и ще поиска интерактивно въвеждане на `TRUST`.

**Защо NDK r25c:** предоставеният базов APK съдържа C++ runtime от NDK r25c.
Затова скриптът изисква `libc++_shared.so` от избрания NDK да съвпада byte-for-byte
с библиотеката в `--reference-apk`. Ако не съвпада, build-ът спира безопасно;
не заменя runtime-а на играта на сляпо.

Подробните prerequisites, мрежови източници, опции и ограничения са описани в
[`docs/TERMUX_BUILD.md`](docs/TERMUX_BUILD.md). За ръчна подготовка можеш да
използваш `tools/prepare_discord.py --termux`; еднокомандният wrapper е
препоръчителният път.

## 3a. Desktop build (Windows/Linux/macOS)

На desktop можеш да използваш стандартния Android SDK/NDK и SDK Manager. Преди
първата употреба трябва еднократно да са инсталирани Android SDK Command-line
Tools; след това скриптът може да инсталира NDK/CMake/platform/build-tools с
`sdkmanager`. Лицензите се показват за потвърждение и никога не се приемат
автоматично:

```bash
python3 discord-rpc/tools/prepare_discord.py \
  --sdk ~/Downloads/DiscordSocialSdk-<version>.zip \
  --install-android-tools \
  --reference-apk /path/to/balatro-portrait-mobile.apk \
  --abi arm64-v8a
```

Ако Android SDK/NDK/CMake вече са инсталирани, не подавай
`--install-android-tools`; скриптът ще ги открие от `ANDROID_SDK_ROOT`,
`ANDROID_HOME`, `ANDROID_NDK_HOME` или `ANDROID_NDK_ROOT`. Ако AAR-ът вече е
stage-нат в `discord-rpc/vendor/`, пропусни `--sdk`. За повече от една
архитектура повтори `--abi`.

Скриптът създава `discord-rpc/build/discord-rpc/native/` и
`prepare_manifest.json`. Той подготвя native частта; крайният APK се сглобява
от съществуващия Balatro builder и hook-ът му.

## 4. Автоматично вграждане в Android APK

След еднократната SDK подготовка не е нужно ръчно да декодираш, инжектираш,
сглобяваш или подписваш APK. Инсталационният скрипт вече е закачил hook-а в
upstream `build.py`, а съществуващият build pipeline изпълнява следното преди
подписването:

1. Проверява SHA-256 на AAR-а спрямо SDK metadata и native build manifest.
2. Намира съществуващия APKTool JAR в `balatro-mobile-maker/`.
3. Декодира неподписания `balatro.apk` във временна папка.
4. Вмъква manifest, Discord `GameActivity` initialization hook и всички native
   `.so` библиотеки за подготвените ABI.
5. Компилира Java bootstrap/SDK classes чрез D8 и rebuild-ва APK.
6. Добавя DEX payload-а като следващите свободни `classesN.dex` записи.
7. Проверява ZIP целостта, bootstrap класа, ABI библиотеките и build marker.
8. Заменя базовия APK атомарно и връща управлението на оригиналния signer.

След това wrapper-ът стартира оригиналния `termux-build.sh` на проекта и препраща останалите аргументи. За Steamodded можеш да подадеш `-- --steamodded`; за останалите опции виж оригиналното ръководство на проекта.

По подразбиране режимът е `auto`: ако Discord SDK AAR не е наличен, Discord
hook-ът пропуска инжекцията и стандартният build продължава. За да направиш
Discord RPC задължителна част от този build:

```bash
BALATRO_DISCORD_RPC=1 python3 build.py
```

За временно изключване:

```bash
BALATRO_DISCORD_RPC=off python3 build.py
```

Когато SDK е наличен, но native payload/D8/Android platform липсва или е
изграден с различна версия на AAR, hook-ът спира преди подписването и показва
конкретна причина. APK оригиналът не се заменя при неуспешна инжекция.

При инсталиране в по-стар fork с `install_into_fork.py` backup-ът е
`build.py.balatro-discord-rpc.bak`. В това repository `build.py` вече съдържа
hook-а, така че за връщане към upstream builder просто премахни Discord блока
или възстанови `build.py` от upstream `main`.

Подробностите за реда на стъпките и диагностиката са в
`discord-rpc/docs/BUILD_INTEGRATION.md`.

## 5. Конфигурация вътре в Balatro

След като APK е изграден и стартиран:

1. Увери се, че Discord Android е инсталиран и си вписан в него.
2. Отвори Steamodded → Mods → Balatro Discord Rich Presence → Config.
3. Остави езика на **„Като езика на играта“** или избери някой от всички езици в списъка (вградените езици на играта и заредените от модове през Steamodded, напр. „Български“ от BalatroBulgarian).
4. Включи Discord Rich Presence.

Режимът „Като езика на играта“ взема директно стойностите от `localize()`. Така се използват активните преведени „Анте“, „Пари“, „Ръце“, „Изхвърляния“, имената на блайндовете и жокерите, включително когато играта е на език, добавен от мод (напр. BalatroBulgarian).

Списъкът с езици се взима динамично от `G.LANGUAGES` — това са всички вградени езици на играта плюс езиците, регистрирани от модове през Steamodded (`SMODS.Language`). При изрично избран вграден език, различен от активния език на играта, статус текстовете идват от вградените преводи на мода, а игровите термини и имената на блайндовете — от езиковия файл на избрания език.

### Икони в Discord Rich Presence

Модът подава `discordpp::ActivityAssets`: голяма картинка `balatro_logo` и малка иконка според състоянието — `icon_joker` (обикновена игра), `icon_daily` (Daily Challenge), `icon_win` (победа) или `icon_lose` (загуба). Tooltip-ът на голямата картинка показва колодата, залога (stake) и имената на активните жокери (всичко това може да се изключва от настройките). 1024×1024 PNG файловете са в `discord-rpc/assets/rich-presence/`: голямото лого е съставено от логото в текстурните файлове на играта (`resources/textures/2x/balatro.png`), а малките икони са оригинални.

Качи ги еднократно в Discord Developer Portal → твоето приложение (`1584301502133051394`) → **Rich Presence → Art Assets** с точните имена на файловете (без `.png`): `balatro_logo`, `icon_joker`, `icon_daily`, `icon_win`, `icon_lose`. Discord ги прави с малки букви автоматично. Ако иконите още не са качени, текстът и таймерът продължават да работят, просто без картинка. Подробности: `discord-rpc/assets/rich-presence/README.md`.

## 6. Примерен статус

```text
Играе Балатро
Анте 8 · Голям блайнд
Резултат: 125 430/250 000 · Пари: $42 · Ръце: 3 · Изхвърляния: 2 · Жокери: 5/5
```

Времето се показва от Discord като собствен брояч за изминало време, ако опцията е включена. Ако статусът достигне лимита на Discord, имената на жокерите се пропускат преди основните показатели.

Discord има ограничени текстови полета за `details` и `state`; затова модът сгъстява информацията в две линии и ограничава всяка до 128 UTF-8 байта без да реже кирилица по средата. По-маловажните полета и имената на жокерите се пропускат, когато няма достатъчно място, вместо да се прекъсват по средата. Активността се обновява при промяна на стойностите, с периодично ограничаване на честотата. Настройката „Показвай времето за игра“ използва вградения Discord таймер. Lua подава `os.time()` като Unix timestamp в секунди; native bridge подава същата стойност към `ActivityTimestamps::SetStart`, който според официалния Rich Presence guide приема секунди. Не се прави умножение по 1000.

## 6a. Език на статуса

Модът има вградени собствени езикови файлове `localization/bg.lua` и `localization/en-us.lua` за UI текстовете на настройките. В менюто за език на статуса се показват „Като езика на играта“ и всички езици от `G.LANGUAGES` (вградени + добавени от модове през Steamodded). Статус текстовете за вградените езици са в `lib/localization.lua`; изборът „Като езика на играта“ следва активната локализация на Balatro. За език, добавен от мод, пълният превод се вижда, когато той е активен език на играта (както е при BalatroBulgarian).

## 7. Готови проекти, които правят интеграцията по-лесна

Не започваме от нулата. Взимаме по една полезна част от три реални проекта, но не копираме сляпо чужда цяла архитектура:

- [`mornyeapp/Mornye`](https://github.com/mornyeapp/Mornye) има `mornye_discord` Android bridge към Discord Social SDK. Самият Mornye е Flutter приложение, а plugin-ът разчита на Flutter channel/lifecycle, затова не е директно plug-and-play за LÖVE. Използваме native Android частта като референция и я адаптираме към `GameActivity`.
- [`lokal-music/mobile`](https://github.com/lokal-music/mobile/blob/main/docs/DISCORD_PRESENCE.md) показва практичен SDK staging модел: проверка на SHA-256, ABI проверка и release workflow. Там е използван AES-криптиран SDK архив с GitHub Actions secret. Това е полезен пример за private CI, но няма да го копираме в публичния fork без изрично потвърждение, че Discord лицензът позволява такова разпространение. Самото криптиране не прави разпространението автоматично разрешено.
- [`blazium-games/discord-social-sdk`](https://github.com/blazium-games/discord-social-sdk) е публичен vendor mirror, който заявява разпространение по Discord partner terms. Не го използваме като безусловна публична зависимост: подходящ е само ако конкретната интеграция и лицензът/партньорските условия позволяват използването му.

Официалната документация на Discord показва Android SDK като локален `discord_partner_sdk.aar` dependency, с Prefab и CMake, а самия SDK download поставя в Developer Portal след enable на Social SDK за Application. Затова няма да заменяме официалния SDK с неофициален Maven/JitPack пакет или с Gateway wrapper.

Избраният модел за нашия fork е:

1. `balatro-portrait-mobile` остава основният APK builder и отговаря за пакетиране/подписване.
2. Mornye е референция за Android bridge lifecycle; интеграцията се адаптира към LÖVE `GameActivity`, без Flutter runtime.
3. Lokal е референция за възпроизводим SDK staging и CI проверки; proprietary AAR остава локален/private артефакт според Discord условията.
4. `tools/prepare_discord.py` обединява SDK staging, откриване на NDK/CMake и native CMake build в една команда след еднократното изтегляне.

Еднократната ръчна стъпка остава свалянето на официалния SDK от Developer Portal. Build helper не съхранява Discord пароли, user tokens или OAuth client secrets.

## 8. Проверки и известни ограничения

Пусни статичните проверки:

```bash
python3 -m unittest discover -s discord-rpc/tests -v
python3 -m py_compile discord-rpc/tools/*.py
```

**Проверките в repository-то са статични/fixture тестове и не заменят тест на реално Android устройство.** Proprietary SDK AAR-ът, NDK компилацията и подписаният APK не се съхраняват в git. След локална подготовка на SDK-а трябва да се изпълнят следните проверки:

- успешна компилация на `libbalatro_discord_rpc.so` за целевия ABI;
- успешна manifest/Activity инжекция, добавяне на DEX payload, zipalign и подписване на APK;
- нормално стартиране на играта без Discord инсталиран (graceful fallback);
- проверка, че C++ runtime-ът от native SDK е съвместим с вече пакетирания `libc++_shared.so`; injector-ът отказва да избира различни версии автоматично;
- статусът се публикува, когато Discord е инсталиран и вписан;
- меню, активна игра, магазин, избор на блайнд, пауза, победа и загуба;
- превключване между езиците в списъка (вградени и добавени от модове);
- затваряне на играта изчиства Rich Presence.

Ако native библиотеката липсва или Discord не е наличен, модът не трябва да спира играта — само Discord статусът остава изключен.

## Ресурси

- [Balatro Portrait Mobile](https://github.com/LoreanXavier/balatro-portrait-mobile)
- [Mornye](https://github.com/mornyeapp/Mornye) — източник на Android Discord bridge; Android частта е адаптирана в контекста на Flutter, затова е референтна реализация, а не drop-in plugin за LÖVE.
- [Lokal Discord Presence integration](https://github.com/lokal-music/mobile/blob/main/docs/DISCORD_PRESENCE.md) — документира използването на Mornye bridge и автоматизиран SDK staging/CI.
- [Discord Social SDK — Rich Presence](https://docs.discord.com/developers/discord-social-sdk/development-guides/setting-rich-presence)
- [Discord Social SDK — Android setup](https://github.com/discord/discord-api-docs/blob/main/developers/discord-social-sdk/development-guides/account-linking-on-mobile.mdx#android-setup)

## История на промените

Виж [`CHANGELOG_BG.md`](CHANGELOG_BG.md) за историята на версиите на patch-а.
