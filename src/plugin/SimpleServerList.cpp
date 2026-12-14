#include "plugin/SimpleServerList.h"

#include "app/AppController.h"

#include "ll/api/mod/RegisterHelper.h"

namespace simpleserverlist {

SimpleServerList& SimpleServerList::getInstance() {
    static SimpleServerList instance;
    return instance;
}

SimpleServerList::SimpleServerList() : mSelf(*ll::mod::NativeMod::current()) {}

ll::mod::NativeMod& SimpleServerList::getSelf() const { return mSelf; }

bool SimpleServerList::load() { return app::AppController::getInstance().load(); }

bool SimpleServerList::enable() { return app::AppController::getInstance().enable(); }

bool SimpleServerList::disable() { return app::AppController::getInstance().disable(); }

} // namespace simpleserverlist

LL_REGISTER_MOD(simpleserverlist::SimpleServerList, simpleserverlist::SimpleServerList::getInstance());
