# Discord Rich Presence

Статусът в Discord показва играта ти: анте, блайнд, резултат, пари, ръце, жокери, тесте,
време. Работи на всеки от езиците на играта и на български. Не иска Steamodded.

Вграден е в launcher-а и във всяко APK, което правят `build.py`, launcher-ът за компютър и
Termux. Няма какво да се сваля или настройва предварително:

1. На телефона трябва да е инсталиран и вписан Discord.
2. В играта: **Options → Settings → Discord → Показвай в Discord**.

Изключен е, докато не го включиш, и всяка част от статуса има свой превключвател. Discord го
позволява за хора на 13 и повече години, или повече, ако така е по закона на държавата. Какво се
праща и къде е описано в [PRIVACY.md](../PRIVACY.md).

Ако статусът не се показва, причината е в **Options → Diagnostics**, ред **Discord**.

## Как работи

`src/portrait_discord.lua` чете играта и вика библиотеката на Discord (Discord Social SDK) през
нейния C интерфейс. Библиотеката предава статуса на приложението Discord на същия телефон. Не се
ползват Discord парола, token на потребител или вход в профила. Application ID
(`1584301502133051394`) е публичен.

`tools/discord_sdk.py` слага библиотеката в APK файла. Discord позволява това като част от
приложение, но не позволява SDK-ът да се раздава отделно, затова го няма в това repo. При
сглобяване трите нужни файла се взимат от launcher-а в последното издание и се проверяват по
SHA-256. Ако ги няма, APK се прави без Discord. `--no-discord` го изключва нарочно.

**Нова версия на SDK-то**: свали я от
[Discord Developer Portal](https://discord.com/developers/applications) (Discord Social SDK →
Downloads, за C++), сложи `discord_partner_sdk.aar` в `balatro-mobile-maker/` и пусни
`python build.py --launcher`. Прикачи този launcher към изданието; следващите го взимат оттам.

Картинките за статуса са в [`assets/rich-presence`](assets/rich-presence/README.md). Качени са
веднъж в приложението с горния Application ID.
