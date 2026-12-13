import type { NextConfig } from "next";

// Static export for GitHub Pages, served under /sisjar-game.
// cacheComponents and partialPrefetching are not supported with output: "export".
const basePath = process.env.NEXT_PUBLIC_BASE_PATH ?? "";

const nextConfig: NextConfig = {
  output: "export",
  basePath,
  images: { unoptimized: true },
};

export default nextConfig;
