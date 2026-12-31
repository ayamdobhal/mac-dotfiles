{ pkgs, ... }:
let
  # The Vercel CLI is not in nixpkgs (nodePackages was removed), so this runs a
  # pinned release through npx. Bump the version here to update.
  vercel = pkgs.writeShellScriptBin "vercel" ''
    exec ${pkgs.nodejs_22}/bin/npx --yes vercel@69.12.0 "$@"
  '';
in
{
  home.packages = with pkgs; [
    nodejs_22
    pnpm
    python313
    vercel
  ];
}
