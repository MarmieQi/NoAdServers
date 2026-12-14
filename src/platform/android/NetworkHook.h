#pragma once

#include "config/ServerUiPolicy.h"

namespace simpleserverlist::platform {

bool installNetworkHook(config::ServerUiPolicy const& policy);
void uninstallNetworkHook();

} // namespace simpleserverlist::platform
