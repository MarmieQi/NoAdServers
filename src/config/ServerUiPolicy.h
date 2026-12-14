#pragma once

namespace simpleserverlist::config {

struct ServerUiPolicy {
    bool hideFeaturedServers{true};
    bool hideCreatorServers{true};
    bool hideConnectionWarning{true};
    bool bypassMobileDataWarning{true};
};

} // namespace simpleserverlist::config
