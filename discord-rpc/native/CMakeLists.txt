cmake_minimum_required(VERSION 3.22.1)
project(balatro_discord_rpc LANGUAGES CXX)

if(NOT ANDROID)
    message(FATAL_ERROR "This bridge must be built with the Android NDK toolchain.")
endif()
if(NOT DEFINED DISCORD_SDK_ROOT)
    message(FATAL_ERROR "Set -DDISCORD_SDK_ROOT to the extracted Discord Social SDK AAR contents.")
endif()

find_path(DISCORD_SDK_INCLUDE_DIR
    NAMES discordpp.h
    PATHS
        "${DISCORD_SDK_ROOT}/prefab/modules/discord_partner_sdk/include"
        "${DISCORD_SDK_ROOT}/include"
        "${DISCORD_SDK_ROOT}"
    PATH_SUFFIXES discord_partner_sdk public
    NO_DEFAULT_PATH
    NO_CMAKE_FIND_ROOT_PATH
)
if(NOT DISCORD_SDK_INCLUDE_DIR)
    message(FATAL_ERROR "discordpp.h was not found inside DISCORD_SDK_ROOT.")
endif()

find_library(DISCORD_SDK_LIBRARY
    NAMES discord_partner_sdk
    PATHS
        "${DISCORD_SDK_ROOT}/prefab/modules/discord_partner_sdk/libs/android.${ANDROID_ABI}"
        "${DISCORD_SDK_ROOT}/jni/${ANDROID_ABI}"
        "${DISCORD_SDK_ROOT}/lib/${ANDROID_ABI}"
    NO_DEFAULT_PATH
    NO_CMAKE_FIND_ROOT_PATH
)
if(NOT DISCORD_SDK_LIBRARY)
    message(FATAL_ERROR "libdiscord_partner_sdk.so is missing for ABI ${ANDROID_ABI} in the supplied AAR.")
endif()

add_library(discord_partner_sdk SHARED IMPORTED GLOBAL)
set_target_properties(discord_partner_sdk PROPERTIES IMPORTED_LOCATION "${DISCORD_SDK_LIBRARY}")

add_library(balatro_discord_rpc SHARED discord_rpc_bridge.cpp)
target_include_directories(balatro_discord_rpc PRIVATE "${DISCORD_SDK_INCLUDE_DIR}")
target_compile_features(balatro_discord_rpc PRIVATE cxx_std_20)
target_compile_options(balatro_discord_rpc PRIVATE -Wall -Wextra -Wpedantic -fvisibility=hidden -fexceptions -frtti)
target_link_libraries(balatro_discord_rpc PRIVATE discord_partner_sdk android log)

set_target_properties(balatro_discord_rpc PROPERTIES
    OUTPUT_NAME "balatro_discord_rpc"
    CXX_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN YES
)
