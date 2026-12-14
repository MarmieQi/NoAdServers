var __sslCreateElement=function(){var R=window.__SimpleServerListRuntime.React;return R.createElement.apply(R,arguments);};var __sslFragment=window.__SimpleServerListRuntime.React.Fragment;
(() => {
  // SimpleServerList/frontend/src/runtime.ts
  function getRuntime() {
    return window.__SimpleServerListRuntime;
  }
  function getPolicy() {
    return window.__SSL_POLICY__;
  }

  // SimpleServerList/frontend/src/ServerTabPage.tsx
  function unwrapOr(rt, facet, fallback) {
    const val = rt.Facet.useFacetUnwrap(facet);
    return val === rt.Facet.NO_VALUE ? fallback : val;
  }
  function ServerTabPage(props) {
    const rt = getRuntime();
    const policy = getPolicy();
    const { useEffect } = rt.React;
    const { useSharedFacet, useFacetMap } = rt.Facet;
    const history = rt.useHistory();
    const externalFacet = useSharedFacet(rt.Facets.externalServers);
    const detailsFacet = useSharedFacet(rt.Facets.networkDetails);
    const serversFacet = useFacetMap(
      (s) => s.externalServerWorlds || [],
      [],
      [externalFacet]
    );
    const detailsMapFacet = useFacetMap(
      (s) => s.networkDetails,
      [],
      [detailsFacet]
    );
    const servers = unwrapOr(rt, serversFacet, []);
    const details = unwrapOr(rt, detailsMapFacet, null);
    useEffect(() => {
      if (!policy.hideFeaturedServers || !policy.hideCreatorServers) return;
      if (servers.length === 0) return;
      const currentId = details && details.id;
      const isExternalSelected = servers.some((s) => s.id === currentId);
      if (!isExternalSelected) {
        const prefix = props && props.routePrefix || "/play";
        history.replace(
          `${prefix}/servers/${servers[0].id}/${rt.formatRouteType(rt.Facets.serverType.External)}`
        );
      }
    }, [servers, details && details.id]);
    const OriginalServersTab = rt.OriginalServersTab;
    return /* @__PURE__ */ __sslCreateElement(
      OriginalServersTab,
      {
        routePrefix: props && props.routePrefix,
        showFeaturedServers: !policy.hideFeaturedServers,
        showCreatorServers: !policy.hideCreatorServers
      }
    );
  }

  // SimpleServerList/frontend/src/index.tsx
  window.__SimpleServerListPage = ServerTabPage;
})();
