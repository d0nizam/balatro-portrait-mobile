// Minimal host stub for the NDK logging header, used only by the local
// `-fsyntax-only` test in tests/test_patch.py. It is not shipped in the APK.
#pragma once

#define ANDROID_LOG_INFO 4
#define ANDROID_LOG_ERROR 6

static inline int __android_log_print(int, const char*, const char*, ...) { return 0; }
