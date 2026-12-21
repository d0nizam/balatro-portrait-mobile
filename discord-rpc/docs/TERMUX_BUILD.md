# Android build изцяло в Termux (ARM64)

Този режим е предназначен за Termux на ARM64 Android устройство. Не използва
Android Studio, Gradle или x86_64 Android SDK executables. Запазва
`balatro-portrait-mobile/build.py` като основен APK builder и добавя Discord
native build преди съществуващия pre-sign hook, след което делегира самия build на upstream
`termux-build.sh`.

## Какво използва

- Termux packages: `cmake`, `ninja`, `clang`, `d8`, `aapt2`,
  `apksigner`, `zipalign`, `zip`, `unzip`, `python`, `git`, `curl` и помощни
  инструменти. JDK се избира съвместимо с текущия mirror: първо `openjdk-17`,
  после `openjdk-21` и `openjdk`.
- Termux-hosted ARM64 Android NDK r25c (`25.2.9519653`) от [GitHub release-а
  `zryyoung/openjdk-Termux`](https://github.com/zryyoung/openjdk-Termux/releases/tag/android-ndk-r25c), tag `android-ndk-r25c`. Release asset-ът се избира
  през GitHub API, а `clang++` се стартира като проба, за да се установи, че
  архивът действително работи в текущия Termux.
- Официалният Google Android SDK Platform архив за `android.jar` (по подразбиране
  API 35). Използва се само compile-time platform stub; D8, AAPT2, zipalign и
  apksigner идват от Termux packages.
- Официалният `discord_partner_sdk.aar`, изтеглен еднократно от Discord
  Developer Portal от собственика на Discord Application.

**Защо NDK r25c?** В предоставения `balatro-portrait-mobile.apk` беше открит
C++ runtime от NDK r25c. Build-ът сравнява `libc++_shared.so` от избрания NDK с
тази в base APK byte-for-byte. Версията на NDK сама по себе си не е достатъчна:
ако файловете не съвпадат, скриптът спира преди APK injection. Не заменя runtime-а
на играта автоматично.

## Предварителни стъпки

1. Инсталирай Termux от официалния GitHub release или F-Droid build. Използвай
   ARM64 устройство и актуално Termux repository. Не използвай изоставения Google Play build.
2. Изпълни `termux-setup-storage` и разреши достъпа, ако ще държиш входните файлове в `~/storage/downloads/`.
   Дръж checkout-а на fork-а в `~/` (например `~/balatro-portrait-mobile`), а не в `/sdcard`/`~/storage/shared`: споделеното хранилище е `noexec` и не е подходящо за build директория.
3. Вграденият публичен Discord Application ID вече е в мода, така че за нормален
   build не е нужен нов Application. Discord Developer Portal е нужен само за
   изтегляне на официалния Social SDK ZIP (изисква приложение със Social SDK
   достъп); ако поддържаш собствено приложение, активирай Social SDK достъпа и
   смени default ID в мода.
4. Изтегли официалния Discord Social SDK C++ ZIP и го запази например в
   `~/storage/downloads/DiscordSocialSdk.zip`. Не го качвай в публичния fork.
   Можеш да подадеш и локален `.aar` файл, или — за собствен build/CI — да
   държиш SDK-а в private repo/release asset и да го теглиш ефимерно с
   `BALATRO_DISCORD_SDK_URL` + `BALATRO_DISCORD_SDK_TOKEN` (по избор
   `BALATRO_DISCORD_SDK_SHA256`), виж `README_BG.md`.
5. Копирай оригиналния Balatro Portrait Mobile APK на телефона, например като
   `~/storage/downloads/balatro-portrait-mobile.apk`. Той се използва само за
   проверка на C++ runtime-а.
6. Използвай checkout на repository-то (модът и `build.py` hook-ът вече са
   включени в него). Само за по-стар fork без интеграцията изпълни
   `python discord-rpc/tools/install_into_fork.py /path/to/balatro-portrait-mobile`.

## Една команда за целия build

От root на твоя fork е достатъчно да пуснеш обичайния Termux build:

```bash
bash termux-build.sh
```

Той пита `Add Discord Rich Presence? [y/N]` заедно с останалите опции.
При „да“ `auto_setup.py --termux` автоматично зарежда `~/.discord-sdk-env`
(или `discord-rpc/sdk.env`), намира SDK-а и reference APK-а и подготвя native
bridge-а преди обичайния build. При „не“ Discord модът и инжекцията се
пропускат напълно.

За ръчен/скриптов build с изрично подадени параметри може да се използва и
обгръщащият скрипт:

```bash
bash discord-rpc/tools/termux-build.sh \
  --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" \
  --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk" \
  -- --steamodded
```

Първото изпълнение:

1. Проверява Termux и `aarch64` архитектурата.
2. Изпълнява `pkg update` и инсталира необходимите пакети (ако не е подадено
   `--skip-package-install`).
3. Инсталира официалната Google SDK platform `android.jar` от Google repository
   и проверява checksum-а от repository metadata. Ще поиска изрично приемане на
   Android SDK лиценза, ако платформата още не е налична.
4. Намира и изтегля Termux-hosted NDK r25c от GitHub release API, проверява
   `source.properties`, CMake toolchain и изпълнимостта на ARM64 `clang++`.
5. Извлича AAR-а от предоставения Discord SDK ZIP, валидира header, Java
   classes и ABI native libraries.
6. Компилира `libbalatro_discord_rpc.so` чрез CMake/Ninja и проверява точния
   `libc++_shared.so` спрямо base APK.
7. Стартира оригиналния `termux-build.sh`, като препраща опциите след `--`.
   Самият upstream helper запазва настройките и въпросите си (включително Steamodded)
   и извиква `build.py`. Инсталираният hook вмъква manifest, GameActivity bootstrap,
   native `.so` и DEX преди оригиналното подписване.

Ако GitHub release asset-ът не публикува SHA-256 digest, скриптът показва
изчислената сума и изисква интерактивно въвеждане на `TRUST`. Това предотвратява
тихо приемане на недайджестнат community toolchain. След проверка може да се
подаде `--trust-unverified-ndk`, но това изключва допълнителната интерактивна
проверка и трябва да се използва само ако си проверил източника.

## Опции

```text
--sdk ZIP|DIR|AAR          Discord Social SDK ZIP, извлечена директория или discord_partner_sdk.aar
--sdk-url URL              Private HTTPS URL на SDK ZIP/AAR (токен от BALATRO_DISCORD_SDK_TOKEN)
--sdk-sha256 HEX           Очакван SHA-256 на stage-натия discord_partner_sdk.aar
--reference-apk APK        Оригинален Balatro Portrait Mobile APK (задължителен)
--ndk DIR                  Вече извлечен Termux NDK r25c
--ndk-archive FILE         Локален NDK r25c архив
--ndk-sha256 HEX           Очакван SHA-256 на NDK архива
--android-home DIR         SDK root (default: ~/android-sdk)
--android-api N            SDK platform API (default: 35)
--skip-package-install     Пропуска pkg update/install и изисква всички инструменти
--accept-android-sdk-license Приема лиценза без интерактивен prompt
--trust-unverified-ndk     Позволява GitHub asset без upstream SHA-256 digest
```

Ако SDK AAR вече е stage-нат в `discord-rpc/vendor/discord_partner_sdk.aar`,
`--sdk` може да бъде пропуснат. Ако NDK r25c вече е инсталиран, подай `--ndk`.

Приоритет на SDK източника: `--sdk` (локален файл/папка) → `--sdk-url`/`BALATRO_DISCORD_SDK_URL`
→ авто-открити файлове в `~/storage/downloads/` → вече stage-нат AAR. Токенът
за private URL се подава само през environment променливата
`BALATRO_DISCORD_SDK_TOKEN`; не се записва в metadata/логове и се маха при
пренасочване към друг host. Без токен URL-ът трябва да е публично достъпен.

## Използвани референтни проекти

- [H4bbit/sdl3-termux-apk](https://github.com/H4bbit/sdl3-termux-apk) — референция за нативен Android build в Termux, CMake/NDK, Java→DEX и използване на Termux пакетите вместо desktop SDK binaries.
- [zryyoung/openjdk-Termux — NDK r25c AArch64](https://github.com/zryyoung/openjdk-Termux/releases/tag/android-ndk-r25c) — community ARM64-hosted NDK r25c release, избран заради runtime версията на предоставения APK.
- [Google Android SDK repository](https://dl.google.com/android/repository/repository2-1.xml) — официалните platform archive metadata и checksum.

## Какво се изтегля

- Termux пакети от текущо конфигурираните Termux repositories.
- NDK r25c от `https://github.com/zryyoung/openjdk-Termux/releases/tag/android-ndk-r25c`.
- Android SDK platform archive от официалния Google repository metadata и
  `dl.google.com/android/repository/`.
- Discord Social SDK само от Developer Portal ZIP, който потребителят е свалил.

NDK r25c AArch64-hosted build е community release, не оригинален Android Studio
SDK installer. Скриптът проверява revision, наличието на CMake toolchain,
host `clang++`, и byte-identical C++ runtime с base APK. Тези проверки са
задължителни, но не заместват проверката на източника на community release-а.

## Проверки и ограничения

Локалните тестове покриват parsing на GitHub release asset metadata, избор на
NDK archive, безопасно извличане, Android platform repository parsing,
Termux command discovery и shell syntax. Те не изтеглят големи файлове и не
компилират proprietary Discord SDK.

Преди да приемеш PR-а за production-ready, изпълни на телефона:

```bash
python3 -m unittest discover -s discord-rpc/tests -v
python3 -m py_compile discord-rpc/tools/*.py
```

След това направи реалния `termux-build.sh` build. Успешна статична проверка не
е доказателство за успешна компилация с твоя Discord AAR или за Rich Presence
на устройството. Ако NDK r25c не стартира на конкретния Termux build, скриптът
ще спре с ясна грешка; той няма да използва desktop NDK или да подмени C++
runtime-а по предположение.
