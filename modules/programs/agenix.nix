{
  config,
  helpers,
  lib,
  agenixRegistry,
  pkgs,
  inputs,
  ...
}:
let
  privateKeyDefinitions = builtins.mapAttrs (name: value: value.private) agenixRegistry.keys;
in
helpers.mkOptionalModule config {
  path = "programs.agenix";
  description = "Enable Agenix";
  options = {
    enabledKeys = {
      type = with lib.types; listOf str;
      description = "List of enabled key names";
      default = [ ];
    };
    enabledSecrets = {
      type = with lib.types; listOf str;
      description = "List of enabled secret names";
      default = [ ];
    };
  };
  moduleConfig = {
    age.secrets = lib.attrsets.mergeAttrsList [
      (lib.attrsets.filterAttrs (
        name: value: builtins.elem name config.modules.programs.agenix.enabledKeys
      ) privateKeyDefinitions)

      (lib.attrsets.filterAttrs (
        name: value: builtins.elem name config.modules.programs.agenix.enabledSecrets
      ) agenixRegistry.secrets)
    ];

    environment.systemPackages = [ inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
