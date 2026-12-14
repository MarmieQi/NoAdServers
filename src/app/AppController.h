#pragma once

#include "config/ServerUiPolicy.h"

namespace simpleserverlist::app {

class AppController {
public:
    static AppController& getInstance();

    bool load();
    bool enable(config::ServerUiPolicy const& policy);
    bool disable();
};

} // namespace simpleserverlist::app
