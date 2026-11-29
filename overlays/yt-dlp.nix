{ nixpkgs-unstable }:

_: prev: {
  # stable deno isn't cached and its rusty-v8 fails to build, drop once nixos-26.05 has a cached deno
  yt-dlp = prev.yt-dlp.override {
    jsRuntime = nixpkgs-unstable.legacyPackages.${prev.stdenv.hostPlatform.system}.deno;
  };
}
