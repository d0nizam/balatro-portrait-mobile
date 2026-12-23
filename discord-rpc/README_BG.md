# Discord Rich Presence

Статусът в Discord показва играта ти: анте, блайнд, резултат, пари, ръце, жокери, колода,
време. Настройва се в **Options → Settings → Discord**, на всеки от езиците на играта и на
български. Не иска Steamodded. На телефона трябва да е инсталиран и вписан Discord.

## Как се включва

Трябва един файл, Discord Social SDK, който дава само Discord. Безплатен е и се сваля веднъж:

1. Отвори [Discord Developer Portal](https://discord.com/developers/applications) и влез.
2. **New Application**: името може да е всякакво.
3. В приложението: **Discord Social SDK → Getting Started**, попълни формата и натисни **Submit**.
4. После **Downloads**: най-новата версия, за **C++**. Остави файла в Downloads.

| Как играеш | Какво правиш после |
|---|---|
| **Launcher на телефона** | Задръж иконата на Balatro → **Launcher**. Същите стъпки са и там. Launcher-ът намира файла и включва Discord. Иска се Android 10 или по-нов. |
| **Launcher на компютъра** | Отметката Discord се появява, когато файлът е в Downloads. |
| **Termux** | `bash termux-build.sh` и отговори `y` на въпроса за Discord. |
| **Python** | `python build.py --discord-rpc` |

Файлът може да е целият zip от Discord или само `discord_partner_sdk.aar` от него. Нищо не се
компилира и не трябват нито Android SDK, нито NDK.

### SDK в твое частно repo

Вместо файла става и `discord-sdk.env` (образец: [`sdk.env.example`](sdk.env.example)): адрес
на твое копие, ключ за четене и SHA-256. Launcher-ът го намира в Downloads, а `build.py` и в
папката на проекта. Ключът се праща само на адреса от файла. Launcher-ът не го пази.

SDK-ът е на Discord. Не го качвай публично, нито APK, направено с `--discord-rpc`.

## Как работи

- `src/portrait_discord.lua` чете играта и вика библиотеката на Discord през нейния C интерфейс.
- Launcher-ът взима от SDK-то библиотеката за телефона и превръща Java класовете му във формата
  на Android ([android/README.md](../android/README.md)). `tools/discord_sdk.py` прави същото при
  сглобяване.
- `GameActivity.onCreate` подава екрана на играта на SDK-то, както иска документацията му.
- Не се ползват Discord парола, token на потребител или вход в профила. Application ID
  (`1584301502133051394`) е публичен.
- Без SDK-то табът го няма и играта работи както винаги.

Ако статусът не се показва, причината е в **Options → Diagnostics**, ред **Discord**.

Картинките за статуса са в [`assets/rich-presence`](assets/rich-presence/README.md). Качени са
веднъж в приложението с горния Application ID.
