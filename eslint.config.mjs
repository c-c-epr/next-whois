import { defineConfig, globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

export default defineConfig([
  ...nextVitals,
  ...nextTs, // 純 JS 專案可移除
  globalIgnores([".next/**", "out/**", "build/**", "next-env.d.ts"]),
]);
