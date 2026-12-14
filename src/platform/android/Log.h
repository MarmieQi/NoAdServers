#pragma once

#include <android/log.h>

namespace simpleserverlist::platform {

inline void logInfo(char const* fmt, ...) {
    va_list args;
    va_start(args, fmt);
    __android_log_vprint(ANDROID_LOG_INFO, "SimpleServerList", fmt, args);
    va_end(args);
}

inline void logError(char const* fmt, ...) {
    va_list args;
    va_start(args, fmt);
    __android_log_vprint(ANDROID_LOG_ERROR, "SimpleServerList", fmt, args);
    va_end(args);
}

} // namespace simpleserverlist::platform
