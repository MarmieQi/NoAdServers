#pragma once

#include "ll/api/mod/NativeMod.h"

namespace simpleserverlist {

class SimpleServerList {
public:
    static SimpleServerList& getInstance();

    SimpleServerList();
    ll::mod::NativeMod& getSelf() const;

    bool load();
    bool enable();
    bool disable();

private:
    ll::mod::NativeMod& mSelf;
};

} // namespace simpleserverlist
