/* A stand-in for libdiscord_partner_sdk.so with the same C interface, as Discord's own
 * discordpp.h calls it. It keeps what it is given, prints it and counts what is not given back. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { const uint8_t *ptr; size_t size; } Discord_String;
typedef struct { void *opaque; } Handle;
typedef struct { char text[8][200]; long numbers[4]; } Data;
typedef void (*Callback)(Handle *result, void *data);

static int alive;
static struct { Callback done; void (*free_data)(void *); void *data; } waiting[16];
static int count, updates;
static uint64_t application;

static void init(Handle *h) { h->opaque = calloc(1, sizeof(Data)); alive++; }
static void drop(Handle *h) { free(h->opaque); h->opaque = NULL; alive--; }
static Data *data(Handle *h) { return h->opaque; }
static void keep(Handle *h, int n, const Discord_String *s) { snprintf(data(h)->text[n], 200, "%.*s", s ? (int)s->size : 1, s ? (const char *)s->ptr : "-"); }

void Discord_Client_Init(Handle *h) { init(h); }
void Discord_Client_Drop(Handle *h) { drop(h); printf("drop, %d left\n", alive); }
void Discord_Client_SetApplicationId(Handle *h, uint64_t id) { application = id; }
void Discord_Client_ClearRichPresence(Handle *h) { puts("clear"); }
int32_t Discord_Client_GetVersionMajor(void) { return 1; }
int32_t Discord_Client_GetVersionMinor(void) { return 11; }
int32_t Discord_Client_GetVersionPatch(void) { return 25943; }

void Discord_Activity_Init(Handle *h) { init(h); }
void Discord_Activity_Drop(Handle *h) { drop(h); }
void Discord_Activity_SetType(Handle *h, int32_t type) { data(h)->numbers[0] = type; }
void Discord_Activity_SetSupportedPlatforms(Handle *h, int32_t platforms) { data(h)->numbers[1] = platforms; }
void Discord_Activity_SetName(Handle *h, Discord_String s) { keep(h, 0, &s); }
void Discord_Activity_SetDetails(Handle *h, Discord_String *s) { keep(h, 1, s); }
void Discord_Activity_SetState(Handle *h, Discord_String *s) { keep(h, 2, s); }
void Discord_Activity_SetAssets(Handle *h, Handle *assets) { memcpy(data(h)->text[3], data(assets)->text[3], 800); }
void Discord_Activity_SetTimestamps(Handle *h, Handle *times) { data(h)->numbers[2] = data(times)->numbers[2]; }

void Discord_ActivityAssets_Init(Handle *h) { init(h); }
void Discord_ActivityAssets_Drop(Handle *h) { drop(h); }
void Discord_ActivityAssets_SetLargeImage(Handle *h, Discord_String *s) { keep(h, 3, s); }
void Discord_ActivityAssets_SetLargeText(Handle *h, Discord_String *s) { keep(h, 4, s); }
void Discord_ActivityAssets_SetSmallImage(Handle *h, Discord_String *s) { keep(h, 5, s); }
void Discord_ActivityAssets_SetSmallText(Handle *h, Discord_String *s) { keep(h, 6, s); }
void Discord_ActivityTimestamps_Init(Handle *h) { init(h); }
void Discord_ActivityTimestamps_Drop(Handle *h) { drop(h); }
void Discord_ActivityTimestamps_SetStart(Handle *h, uint64_t start) { data(h)->numbers[2] = (long)start; }

void Discord_Client_UpdateRichPresence(Handle *h, Handle *activity, Callback done, void (*free_data)(void *), void *user) {
    Data *a = data(activity);
    printf("%llu type=%ld on=%ld start=%ld", (unsigned long long)application, a->numbers[0], a->numbers[1], a->numbers[2]);
    for (int i = 0; i < 7; i++) printf("|%s", a->text[i]);
    puts("");
    waiting[count].done = done;
    waiting[count].free_data = free_data;
    waiting[count++].data = user;
}

/* The second update fails, as with Discord closed. */
void Discord_RunCallbacks(void) {
    for (int i = 0; i < count; i++) {
        Handle result;
        init(&result);
        data(&result)->numbers[0] = ++updates != 2;
        waiting[i].done(&result, waiting[i].data);
        waiting[i].free_data(waiting[i].data);
    }
    count = 0;
}
bool Discord_ClientResult_Successful(Handle *h) { return data(h)->numbers[0]; }
void Discord_ClientResult_Drop(Handle *h) { drop(h); }
void Discord_ClientResult_ToString(Handle *h, Discord_String *out) {
    const char *text = "Discord is not running";
    out->ptr = (const uint8_t *)strdup(text);
    out->size = strlen(text);
    alive++;
}
void Discord_Free(void *p) { if (p) alive--; free(p); }
