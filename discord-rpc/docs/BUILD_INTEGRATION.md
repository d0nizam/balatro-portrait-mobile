# Автоматична интеграция в build pipeline-а

Този patch добавя Discord инжекцията към съществуващия builder на
`balatro-portrait-mobile`. Не въвежда втори APK builder и не променя неговия
signer.

## Поток на изграждане

```text
src/install_mods/BalatroDiscordRPC/       Lua модът (влиза в Game.love)
                     |
                     v
       upstream build.py генерира balatro.apk
                     |
                     v
       _sign_apk(signer) започва
                     |
                     v
       _balatro_discord_rpc_before_sign()
          |-- няма официален AAR: пропуска (auto)
          |-- има AAR: проверява SHA-256 и prepare manifest
          |-- apktool d -f: декодира APK в временна папка
          |-- inject_apk.py: manifest + GameActivity smali + native .so + DEX
          |-- apktool b: сглобява временен unsigned APK
          |-- add_dex_payload.py: добавя SDK classesN.dex
          |-- ZIP / DEX / native library проверки + build marker
          |-- атомарно заменя balatro.apk само при успех
                     |
                     v
          оригиналният _sign_apk продължава
                     |
                     v
             подписан APK
```

Hook-ът е поставен след генерирането на неподписания `balatro.apk` и преди
оригиналното подписване. Това е общата точка за desktop и Termux пътя в
upstream `build.py`. При Termux той използва `_setup_termux_aapt2()` от проекта.

## Интеграция в repository-то

В това repository модът е проследяван в `src/install_mods/BalatroDiscordRPC/`,
инструментите са в `discord-rpc/`, а `build.py` вече съдържа hook-а в
`_sign_apk(signer)`. Не е нужен допълнителен install етап.

За по-стар fork без интеграцията може да се използва:

```bash
python3 discord-rpc/tools/install_into_fork.py /path/to/balatro-portrait-mobile
```

Инсталаторът:

- копира мода в `src/install_mods/BalatroDiscordRPC/`;
- копира native/Android/build tooling в `discord-rpc/`;
- модифицира `build.py` с AST-проверка и вмъква hook в `_sign_apk(signer)`;
- създава еднократен оригинален backup `build.py.balatro-discord-rpc.bak`;
- добавя vendor/build/backup пътищата и `!/src/install_mods/` към root `.gitignore`.

Пачърът е идемпотентен: повторно изпълнение не добавя втори hook. Ако upstream
промени сигнатурата или структурата на `_sign_apk`, инсталацията спира вместо да
редактира непознат build pipeline. При инсталация в по-стар fork може да се
върнеш към оригиналния builder с:

```bash
cp build.py.balatro-discord-rpc.bak build.py
```

## Изцяло Termux ARM64 build

За Termux не използвай desktop Android SDK executables. Пусни единния wrapper от
root на fork-а:

```bash
bash discord-rpc/tools/termux-build.sh \
  --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" \
  --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk"
```

Wrapper-ът подготвя Termux packages (CMake, Ninja, OpenJDK 17/21 fallback, D8, AAPT2,
apksigner и zipalign), инсталира официалната Google SDK platform `android.jar`
след изрично приемане на лиценза, подготвя ARM64-hosted NDK r25c и компилира
Discord native bridge-а. След това извиква оригиналния upstream `termux-build.sh`
и препраща останалите аргументи (например `-- --steamodded`). Така не се
заобикалят оригиналните интерактивни настройки и копирането на APK в Downloads.
Pre-sign hook-ът от диаграмата прави APK инжекцията и оставя подписването на
upstream signer-а. Подробности и troubleshooting: `docs/TERMUX_BUILD.md`.

Termux режимът изисква base APK чрез `--reference-apk`, защото проверява
`libc++_shared.so` byte-for-byte. Така новата библиотека не може тихо да замени
C++ runtime-а на LÖVE.

## Еднократна подготовка на Discord SDK

Модът вече идва с вграден публичен Discord Application ID, без поле за ID в
настройките; Developer Portal тук е нужен само за изтегляне на proprietary SDK
пакета.

Изтегли официалния Android C++ Social SDK ZIP от Discord Developer Portal
(или го дръж в private repo/release asset и го подай с `--sdk-url` +
`BALATRO_DISCORD_SDK_TOKEN`, по избор с `--expected-sha256`/`BALATRO_DISCORD_SDK_SHA256`).
`--sdk` приема ZIP, извлечена папка или директен `.aar` файл.
Постави SDK-а извън публичния repository и изпълни от root на fork-а:

```bash
python3 discord-rpc/tools/prepare_discord.py \
  --sdk /path/to/DiscordSocialSdk.zip \
  --install-android-tools \
  --reference-apk /path/to/balatro-portrait-mobile.apk \
  --abi arm64-v8a
```

Командата stage-ва `discord_partner_sdk.aar` в gitignored
`discord-rpc/vendor/`, записва SHA-256 metadata, изгражда C++ bridge и подготвя
`android.jar`, D8 и `prepare_manifest.json`. Тя изисква еднократното приемане на
Android SDK лицензите от SDK Manager. Ако Android SDK/NDK/CMake вече са налични,
пропусни `--install-android-tools` и укажи съответните пътища чрез аргументите
на скрипта или environment variables.

За повторно изграждане след актуализация на SDK се използва същата команда с
`--force`, след което native bridge-ът трябва да бъде компилиран наново. Hook-ът
сравнява SHA-256 на AAR-а с metadata и отказва да комбинира Java DEX от една
версия с native `.so` от друга.

## Обикновено изграждане след подготовката

### Автоматичен избор в build-а

`bash termux-build.sh` (и интерактивният `python3 build.py`) питат
`Add Discord Rich Presence? [y/N]`. При „да“ `discord-rpc/tools/auto_setup.py`
автоматично зарежда `~/.discord-sdk-env`/`discord-rpc/sdk.env`/`discord-sdk.env`/`~/storage/downloads/discord-sdk.env`, намира SDK-а
(локален ZIP/AAR в Downloads, private URL или вече stage-нат AAR), взима
reference APK за Termux runtime проверката (локален APK, предишен build или
upstream LÖVE base APK) и извиква `prepare_discord.py --termux`. При „не“
модът не се пакетира в `Game.love`, а Discord hook-ът се изключва.

След еднократната подготовка на SDK просто използвай нормалния upstream build
процес:

```bash
python3 build.py
```

Hook-ът се изпълнява автоматично преди подписването, когато AAR-ът и
`prepare_manifest.json` са налични. За да изискаш Discord интеграцията и да
получиш грешка, ако SDK или native payload липсва:

```bash
BALATRO_DISCORD_RPC=1 python3 build.py
```

За временно изключване:

```bash
BALATRO_DISCORD_RPC=off python3 build.py
```

Поведение по подразбиране е `auto`: ако няма `discord_partner_sdk.aar`, hook-ът
пропуска Discord инжекцията и upstream build/sign продължава непроменен. Ако
AAR е stage-нат, но липсват native output, Android platform или D8, build-ът
спира преди подписването с обяснение какво трябва да се подготви.

## APK инжекцията и проверки

`build_hook.py` използва съществуващия APKTool JAR от `balatro-mobile-maker/`
(или `BALATRO_DISCORD_RPC_APKTOOL_JAR` / `BALATRO_DISCORD_RPC_APKTOOL` като
override). Той не изтегля втори APKTool и не прави повторно подписване.

Инжекцията работи във временна директория вътре в `WORKDIR`. Оригиналният
`balatro.apk` се заменя атомарно едва след като са успешни всички стъпки:

1. APKTool decode без `--no-src`, за да бъдат налични smali файловете.
2. Manifest merge, package visibility query за `com.discord` и минимум API 24.
3. Директен `DiscordSocialSdkInit.setEngineActivity(this)` hook в
   `org.love2d.android.GameActivity.onCreate(Bundle)` след `invoke-super`.
4. Копиране на всички SDK native зависимости за съответния ABI.
5. APKTool rebuild, следвано от добавяне на D8 DEX payload като следващи
   свободни `classesN.dex` файлове.
6. Проверка на ZIP целостта, bootstrap DEX, всички native библиотеки и build
   marker `assets/balatro-discord-rpc-build.json`.

Ако Activity класът/методът се различава от очакваното, ако има конфликт на
native library, или ако SDK хешовете не съвпадат, hook-ът спира. Той не заменя
оригиналния APK при неуспех, така че signer-ът не получава частично инжектиран
файл.

## ABI и C++ runtime

Изграждай само ABI, които присъстват в AAR-а и на които ще работи APK. За
предоставения проект първоначалната цел е `arm64-v8a`. LÖVE вече има
`libc++_shared.so`; bridge builder и injector изискват byte-identical runtime,
вместо да заменят съществуваща библиотека на сляпо.

Този hook обединява APK инжекцията и upstream подписването, но не прави
невъзможна проверката на истинския Discord SDK: официалният AAR трябва да бъде
изтеглен от Developer Portal. Синтактичните и fixture тестове на patch-а не са
равнозначни на реална NDK/SDK компилация или тест на физически Android телефон.
