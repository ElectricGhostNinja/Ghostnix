# lazygit bundled with its config: one package that behaves the same anywhere.
{ inputs, ... }:
{
  perSystem = { pkgs, ... }:
    let
      config = (pkgs.formats.yaml { }).generate "lazygit.yml" {
        gui.nerdFontsVersion = "3";
      };
    in
    {
      packages.lazygit = pkgs.writeShellApplication {
        name = "lazygit";
        runtimeInputs = [ pkgs.git ];
        text = ''exec ${pkgs.lazygit}/bin/lazygit --use-config-file ${config} "$@"'';
      };
    };

  flake.modules.nixos.lazygit = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.lazygit
    ];
  };
}
