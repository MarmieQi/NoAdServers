#pragma once

namespace simpleserverlist::app {

class AppController {
public:
    static AppController& getInstance();

    bool load();
    bool enable();
    bool disable();
};

} // namespace simpleserverlist::app
