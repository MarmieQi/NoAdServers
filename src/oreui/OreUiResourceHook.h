#pragma once

#include "config/ServerUiPolicy.h"

namespace simpleserverlist::oreui {

bool installResourceHook(config::ServerUiPolicy const& policy);
void uninstallResourceHook();

} // namespace simpleserverlist::oreui
