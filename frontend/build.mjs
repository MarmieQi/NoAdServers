import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const candidates = [
  path.resolve(here, "node_modules/esbuild/lib/main.js"),
  "D:/我的世界服务端/插件开发/LL/LHolo/frontend/node_modules/esbuild/lib/main.js"
];

let esbuild;
for (const candidate of candidates) {
  if (fs.existsSync(candidate)) {
    esbuild = await import(pathToFileURL(candidate).href);
    break;
  }
}
if (!esbuild) {
  esbuild = await import("esbuild");
}

const distDir = path.join(here, "dist");
fs.mkdirSync(distDir, { recursive: true });

await esbuild.build({
  entryPoints: [path.join(here, "src", "index.tsx")],
  bundle: true,
  format: "iife",
  platform: "browser",
  target: ["es2019"],
  outfile: path.join(distDir, "simple-server-list.js"),
  jsx: "transform",
  jsxFactory: "__sslCreateElement",
  jsxFragment: "__sslFragment",
  banner: {
    js:
      "var __sslCreateElement=function(){var R=window.__SimpleServerListRuntime.React;return R.createElement.apply(R,arguments);};" +
      "var __sslFragment=window.__SimpleServerListRuntime.React.Fragment;"
  }
});

console.log("SimpleServerList-Android frontend built:", distDir);
