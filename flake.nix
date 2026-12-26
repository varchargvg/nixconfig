{
 description = "A simple flake for an atomic system";

 inputs = {
   nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
   nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
   nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";
   hyprland.url = "github:hyprwm/Hyprland";
   home-manager = {
     url = "github:nix-community/home-manager";
     inputs.nixpkgs.follows = "nixpkgs";
   };
   nix-index-database = {
     url = "github:nix-community/nix-index-database";
     inputs.nixpkgs.follows = "nixpkgs";
   };
   illogical-flake = {
     url = "git+https://github.com/soymou/illogical-flake";
     inputs.nixpkgs.follows = "nixpkgs";
   };

   # my personal repo
   nmcli-hotspot = {
     url = "github:varchargvg/nmcli-hotspot";
     inputs.nixpkgs.follows = "nixpkgs";
   };

   helium-flake = {
    url = "github:oxcl/nix-flake-helium-browser";
    inputs.nixpkgs.follows = "nixpkgs";
   };
 };

 outputs =
   {
     self,
     nixpkgs,
     ...
   }@inputs:
   let
     inherit (self) outputs;
     systems = [
       "x86_64-linux"
       "aarch64-linux"
     ];
     forAllSystems = nixpkgs.lib.genAttrs systems;
     mkHost =
       host:
       nixpkgs.lib.nixosSystem {
         # inherit system;
         system = forAllSystems (system: system);
         modules = [
           ./hosts/${host}/configuration.nix
         ];
         specialArgs = {
           overlays = import ./overlays { inherit inputs host; };
           inherit
             self
             inputs
             outputs
             host
             ;
         };
       };
   in
   {
     templates = import ./dev-shells;
     formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
     nixosConfigurations = {
       Default = mkHost "Default";
     };
   };
}
