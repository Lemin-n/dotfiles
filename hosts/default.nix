{
  inputs,
  withSystem,
  ...
}:
{
  flake.nixosConfigurations = withSystem "x86_64-linux" (
    {
      system,
      config,
      self',
      ...
    }:
    let
      inherit (inputs.nixpkgs.lib) nixosSystem;
      baseConfig =
        module: useHonkers:
        nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs;
          };
          modules = [
            {
              imports = if useHonkers then [ inputs.aagl.nixosModules.default ] else [ ];
              #programs.anime-game-launcher.enable = useHonkers; # Adds launcher and /etc/hosts rules
              #programs.anime-games-launcher.enable = useHonkers;
              #programs.honkers-railway-launcher.enable = useHonkers;
              #programs.honkers-launcher.enable = useHonkers;
            }
            inputs.hm.nixosModules.default
            module
            {
              environment = {
                systemPackages = [
                  #config.packages.xwaylandvideobridge
                  inputs.bedrock-on-linux.packages.x86_64-linux.default
                  inputs.nixpkgs.legacyPackages.${system}.slurp
                ];
              };
            }
          ];
        };
    in
    {
      nixzen = baseConfig ./nixzen false;
      lenarth = baseConfig ./lenarth false;
      kalimdar = baseConfig ./kalimdar false;
    }
  );
}
