#pragma once

#include "config/ServerUiPolicy.h"

namespace simpleserverlist::platform {

bool installAssetHook(config::ServerUiPolicy const& policy);
void uninstallAssetHook();

} // namespace simpleserverlist::platform
