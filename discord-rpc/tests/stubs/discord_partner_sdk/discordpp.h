// Minimal API-shaped stub used only for local C++ syntax checking.
// This is NOT a copy of Discord's SDK and cannot be used for linking/runtime.
#pragma once
#include <cstdint>
#include <string>

namespace discordpp {

enum class ActivityTypes { Playing };
enum class ActivityGamePlatforms { Android };

class ActivityTimestamps {
public:
    void SetStart(std::uint64_t) {}
};

class ActivityAssets {
public:
    void SetLargeImage(const char*) {}
    void SetLargeText(const char*) {}
    void SetSmallImage(const char*) {}
    void SetSmallText(const char*) {}
};

class Activity {
public:
    void SetType(ActivityTypes) {}
    void SetSupportedPlatforms(ActivityGamePlatforms) {}
    void SetName(const char*) {}
    void SetDetails(const char*) {}
    void SetState(const char*) {}
    void SetTimestamps(const ActivityTimestamps&) {}
    void SetAssets(const ActivityAssets&) {}
};

class ClientResult {
public:
    bool Successful() const { return true; }
    std::string ToString() const { return {}; }
};

class Client {
public:
    void SetApplicationId(std::uint64_t) {}
    template <typename Callback>
    void UpdateRichPresence(const Activity&, Callback callback) { callback(ClientResult{}); }
    void ClearRichPresence() {}
};

inline void RunCallbacks() {}

} // namespace discordpp
