// Discord Social SDK Android bridge for Balatro Portrait Mobile.
// This translation unit is the ONLY place that defines DISCORDPP_IMPLEMENTATION.
#define DISCORDPP_IMPLEMENTATION
#if __has_include(<discord_partner_sdk/discordpp.h>)
#include <discord_partner_sdk/discordpp.h>
#elif __has_include(<discordpp.h>)
#include <discordpp.h>
#else
#error "Discord Social SDK header discordpp.h was not found"
#endif

#include <cerrno>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <memory>
#include <android/log.h>
#include <string>

namespace {
#define BDRPC_DIAG(...) __android_log_print(ANDROID_LOG_ERROR, "BalatroDiscordRPC", __VA_ARGS__)
std::shared_ptr<discordpp::Client> g_client;
std::string g_last_error;
bool g_initialized = false;

bool parse_application_id(const char* raw, uint64_t& value) {
    if (raw == nullptr || *raw == '\0') return false;
    for (const char* cursor = raw; *cursor != '\0'; ++cursor) {
        if (*cursor < '0' || *cursor > '9') return false;
    }
    errno = 0;
    char* end = nullptr;
    const unsigned long long parsed = std::strtoull(raw, &end, 10);
    if (errno == ERANGE || end == raw || end == nullptr || *end != '\0' || parsed == 0) return false;
    value = static_cast<uint64_t>(parsed);
    return true;
}
} // namespace

extern "C" {

__attribute__((visibility("default")))
int bdrpc_init(const char* application_id) {
    uint64_t app_id = 0;
    if (!parse_application_id(application_id, app_id)) {
        g_last_error = "Invalid Discord Application ID";
        return 0;
    }

    BDRPC_DIAG("NATIVE_INIT: called");
    try {
        g_client = std::make_shared<discordpp::Client>();
        g_client->SetApplicationId(app_id);
        g_initialized = true;
        g_last_error.clear();
        BDRPC_DIAG("NATIVE_INIT: client created and application ID set");
        return 1;
    } catch (...) {
        g_client.reset();
        g_initialized = false;
        g_last_error = "Discord Social SDK initialization failed";
        return 0;
    }
}

__attribute__((visibility("default")))
int bdrpc_update(const char* activity_name, const char* details, const char* state, long long start_time_seconds,
                 const char* large_image, const char* large_text, const char* small_image, const char* small_text) {
    if (!g_initialized || !g_client) {
        g_last_error = "Discord SDK is not initialized";
        return 0;
    }

    BDRPC_DIAG("UPDATE: called; initialized=%d", g_initialized ? 1 : 0);
    try {
        discordpp::Activity activity;
        activity.SetType(discordpp::ActivityTypes::Playing);
        // Mark this activity as Android-native so Discord treats the game as
        // running on the mobile platform.
        activity.SetSupportedPlatforms(discordpp::ActivityGamePlatforms::Android);
        // Discord's Activity::SetName accepts Unicode, allowing the game title
        // to appear as "Балатро" even if the Developer Portal name is English.
        activity.SetName(activity_name != nullptr && *activity_name != '\0' ? activity_name : "Balatro");
        activity.SetDetails(details != nullptr ? details : "Играе Балатро");
        activity.SetState(state != nullptr ? state : "В играта");

        const bool has_large = large_image != nullptr && *large_image != '\0';
        const bool has_small = small_image != nullptr && *small_image != '\0';
        if (has_large || has_small) {
            discordpp::ActivityAssets assets;
            if (has_large) {
                assets.SetLargeImage(large_image);
                if (large_text != nullptr && *large_text != '\0') assets.SetLargeText(large_text);
            }
            if (has_small) {
                assets.SetSmallImage(small_image);
                if (small_text != nullptr && *small_text != '\0') assets.SetSmallText(small_text);
            }
            activity.SetAssets(assets);
        }

        if (start_time_seconds > 0) {
            discordpp::ActivityTimestamps timestamps;
            // The Lua API passes os.time() as Unix seconds. Discord Social SDK
            // ActivityTimestamps::SetStart also expects Unix seconds.
            timestamps.SetStart(static_cast<uint64_t>(start_time_seconds));
            activity.SetTimestamps(timestamps);
        }

        BDRPC_DIAG("UPDATE: calling UpdateRichPresence");
        g_client->UpdateRichPresence(activity, [](discordpp::ClientResult result) {
            if (result.Successful()) {
                g_last_error.clear();
                BDRPC_DIAG("CALLBACK: SUCCESS");
            } else {
                g_last_error = "Rich Presence failed: " + result.ToString();
                BDRPC_DIAG("CALLBACK: FAILURE: %s", g_last_error.c_str());
            }
        });
        BDRPC_DIAG("UPDATE: request queued");
        return 1; // queued; asynchronous result is reflected by bdrpc_last_error()
    } catch (...) {
        g_last_error = "Exception while updating Discord Rich Presence";
        return 0;
    }
}

__attribute__((visibility("default")))
void bdrpc_run_callbacks(void) {
    if (!g_initialized) return;
    try {
        discordpp::RunCallbacks();
    } catch (...) {
        g_last_error = "Exception while processing Discord SDK callbacks";
        BDRPC_DIAG("CALLBACKS: exception");
    }
}

__attribute__((visibility("default")))
void bdrpc_clear(void) {
    if (g_initialized && g_client) {
        try {
            g_client->ClearRichPresence();
            g_last_error.clear();
        } catch (...) {
            g_last_error = "Could not clear Discord Rich Presence";
        }
    }
}

__attribute__((visibility("default")))
void bdrpc_shutdown(void) {
    if (g_initialized && g_client) {
        try { g_client->ClearRichPresence(); } catch (...) {}
    }
    g_client.reset();
    g_initialized = false;
}

__attribute__((visibility("default")))
const char* bdrpc_last_error(void) {
    return g_last_error.c_str();
}

} // extern "C"
