# Референтни проекти и избрана build стратегия

## 1. Balatro Portrait Mobile — основният builder

Repository: https://github.com/LoreanXavier/balatro-portrait-mobile

Оставяме го като основа. Неговият `build.py` вече управлява JDK, APKTool, Android `aapt2`, `Game.love`, APK packaging и подписването, а upstream има Termux-specific build path. Нашият `discord-rpc/tools/termux-build.sh` обгръща този pipeline и добавя native Discord build преди оригиналното подписване. Не добавяме втори общ APK builder.

Интеграцията трябва да се закачи към upstream `build.py` преди финалното `_sign_apk()` повикване. Това е по-чисто от изграждане, повторно декодиране и повторно подписване на вече подписан APK.

## 1a. H4bbit/sdl3-termux-apk — Termux Android build pipeline

Repository: https://github.com/H4bbit/sdl3-termux-apk

Използваме го като референция за native Android build вътре в Termux: Termux CMake/Ninja/JDK/D8/AAPT2/signing packages, NDK за Bionic ARM64 host, Android SDK `android.jar` като compile-time stub и ръчно добавяне на DEX/native `.so`. Не копираме неговия SDL app template или APK assembler; запазваме Balatro builder-а.

## 1b. Termux-hosted Android NDK r25c

Release: https://github.com/zryyoung/openjdk-Termux/releases/tag/android-ndk-r25c

Този community release обявява Android NDK r25c за AArch64. Използва се само след проверка на `source.properties`, CMake toolchain, изпълнимостта на ARM64 `clang++` и byte-identical `libc++_shared.so` с reference APK. Ако host compiler-ът не стартира на устройството, setup-ът отказва да продължи.

## 2. Mornye — Android Discord bridge

Repository: https://github.com/mornyeapp/Mornye

Mornye поддържа отделен пакет `third_party/mornye_discord`, който е Android bridge към официалния Discord Social SDK. Публичната интеграция на Lokal посочва този bridge, MIT лиценза му и използването на SDK 1.10.x.

Важно ограничение: Mornye е Flutter приложение. Неговият bridge не е plug-and-play за Balatro/LÖVE, защото Flutter пакетът очаква Flutter plugin/channel lifecycle. Подходящо е да се използва Android native implementation като референция и да се адаптира към `org.love2d.android.GameActivity`, без да се вкарва Flutter runtime.

Преди директно копиране на source файлове трябва да се прегледат лицензът на конкретната папка, attribution notice и актуалният Android API. Този patch засега не твърди, че vendored Mornye код вече е включен.

## 3. Lokal — SDK staging и CI модел

Документация: https://github.com/lokal-music/mobile/blob/main/docs/DISCORD_PRESENCE.md

Lokal описва работещ модел: локално staging на официалния SDK, pinned SHA-256, проверки за ABI и SDK файлове, а за release CI — отделен защитен passphrase secret и декриптиране преди build. Това е полезен модел за възпроизводимост и проверка на артефактите.

Не копираме сляпо идеята за криптиран SDK архив в публичния fork. Криптирането не отменя условията за разпространение на proprietary SDK. По-безопасният default е SDK да бъде изтеглен от собственика от Developer Portal и stage-нат локално; CI автоматизация с private artifact е възможна само ако условията на Discord и настройките на private repository я позволяват.

## 4. Допълнителен SDK mirror — Blazium

Repository: https://github.com/blazium-games/discord-social-sdk

Този проект заявява, че разпространява Discord Social SDK под Discord partner terms и препоръчва Git submodule за game-engine проекти. Той показва, че submodule/vendor-layout подход е технически удобен. Не го добавяме като публична зависимост за нашия fork: това е proprietary binary mirror, а правото за използване/redistribution зависи от конкретното Discord партньорско разрешение. Ползвай го само ако Discord terms и твоята Application approval изрично покриват такова ползване.

## 5. Какво може да се автоматизира

Автоматизира се:

- намиране на AAR в SDK ZIP или извлечена SDK папка;
- при desktop SDK Manager: инсталиране на NDK 25.2.9519653, CMake 3.22.1, Android 35 platform и Build Tools 35.0.0;
- проверка на Prefab headers, Java classes и ABI native libraries;
- SHA-256 изчисляване и по желание проверка срещу pinned hash;
- native CMake build за избран Android ABI, след като са налични NDK/CMake;
- exact byte comparison на NDK `libc++_shared.so` с runtime-а в предоставен reference APK;
- manifest, Activity и DEX payload preparation;
- последващо APK rebuild, alignment, signing и APK integrity checks, след като интеграцията се закачи към upstream build pipeline.

Остава еднократно ръчно действие: да се влезе в Discord Developer Portal, да се активира Social SDK за Application и да се изтегли официалният SDK пакет. Няма публичен Maven dependency, който легално да замени това gated download.

## Текущо състояние на patch-а

- SDK stager вече приема ZIP или extracted SDK folder и създава SHA-256 metadata.
- `tools/prepare_discord.py` обединява staging, optional desktop SDK Manager setup, NDK/CMake discovery, runtime matching и native CMake build в една команда.
- Native bridge/Activity injector и Lua мод са подготвени като source.
- Installer-ът patch-ва upstream `build.py` идемпотентно и закача APK decode/inject/rebuild непосредствено преди signing.
- Termux helper проверява архитектурата, NDK revision, изпълнимостта на ARM64 clang++, Google SDK platform checksum и byte-identical C++ runtime.
- Не е компилирано с истинския Discord AAR/NDK и не е тествано на телефон; тези end-to-end проверки остават задължителни преди production PR.
