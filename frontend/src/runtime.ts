export interface ExternalServerWorld {
  id: string;
  name: string;
}

export interface NetworkWorldDetails {
  id: string;
  type: number;
}

export interface SimpleServerListPolicy {
  hideFeaturedServers: boolean;
  hideCreatorServers: boolean;
}

export interface SimpleServerListRuntime {
  React: {
    createElement: (...args: any[]) => any;
    Fragment: any;
    useEffect: (fn: () => void | (() => void), deps?: any[]) => void;
  };
  Facet: {
    useSharedFacet: (facet: any) => any;
    useFacetMap: <T>(mapper: (...args: any[]) => T, deps: any[], facets: any[]) => any;
    useFacetUnwrap: <T>(facet: any) => T | symbol;
    NO_VALUE: symbol;
  };
  Facets: {
    externalServers: any;
    networkDetails: any;
    serverType: { External: number };
  };
  useHistory: () => {
    replace: (path: string) => void;
  };
  formatRouteType: (type: number) => string;
  OriginalServersTab: (props: {
    routePrefix?: string;
    showFeaturedServers?: boolean;
    showCreatorServers?: boolean;
  }) => any;
}

export function getRuntime(): SimpleServerListRuntime {
  return (window as any).__SimpleServerListRuntime as SimpleServerListRuntime;
}

export function getPolicy(): SimpleServerListPolicy {
  return (window as any).__SSL_POLICY__ as SimpleServerListPolicy;
}
