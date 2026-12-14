#include "plugin/SimpleServerList.h"

#include "app/AppController.h"
#include "config/ServerUiPolicy.h"

#include "pl/cpp/Mod.hpp"
#include "pl/cpp/mod/RegisterHelper.hpp"

namespace simpleserverlist {

SimpleServerList& SimpleServerList::getInstance() {
    static SimpleServerList instance;
    return instance;
}

SimpleServerList::SimpleServerList() : mSelf(*pl::mod::NativeMod::current()) {}

pl::mod::NativeMod& SimpleServerList::getSelf() const { return mSelf; }

bool SimpleServerList::load() {
    pl::config::ConfigFile<ModConfig> configFile;
    if (!configFile.load()) {
        return false;
    }
    mConfig = configFile.value();
    return app::AppController::getInstance().load();
}

bool SimpleServerList::enable() {
    if (!mConfig.enabled) {
        getSelf().getLogger().info("SimpleServerList is disabled by config");
        return true;
    }
    config::ServerUiPolicy const policy{
        .hideFeaturedServers     = mConfig.hideFeaturedServers,
        .hideCreatorServers      = mConfig.hideCreatorServers,
        .hideConnectionWarning   = mConfig.hideConnectionWarning,
        .bypassMobileDataWarning = mConfig.bypassMobileDataWarning,
    };
    return app::AppController::getInstance().enable(policy);
}

bool SimpleServerList::disable() { return app::AppController::getInstance().disable(); }

bool SimpleServerList::unload() { return true; }

} // namespace simpleserverlist

PL_REGISTER_MOD(simpleserverlist::SimpleServerList, simpleserverlist::SimpleServerList::getInstance());
