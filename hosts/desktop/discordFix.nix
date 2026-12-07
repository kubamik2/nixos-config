({ config, inputs, ... }: {
  nixpkgs.overlays = [
    (
      final: prev:
      let
        stable = import inputs.nixpkgsStable {
          inherit (prev.stdenv.hostPlatform) system;
          config = config.nixpkgs.config;
        };
      in
      {
        inherit (stable) discord;
      }
    )
  ];
})
