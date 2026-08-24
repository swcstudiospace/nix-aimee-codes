{
  description = "Aimee Codes CLI, installed from GitHub Releases";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      version = "0.0.0";
      repo = "swcstudiospace/aimeecodes";

      targets = {
        x86_64-linux = "x86_64-unknown-linux-gnu";
        aarch64-linux = "aarch64-unknown-linux-gnu";
        x86_64-darwin = "x86_64-apple-darwin";
        aarch64-darwin = "aarch64-apple-darwin";
      };

      # Zero hashes are bootstrap placeholders; update-flake.sh fills them
      # from the published release assets on the first tag.
      hashes = {
        x86_64-linux = "0000000000000000000000000000000000000000000000000000000000000000";
        aarch64-linux = "0000000000000000000000000000000000000000000000000000000000000000";
        x86_64-darwin = "0000000000000000000000000000000000000000000000000000000000000000";
        aarch64-darwin = "0000000000000000000000000000000000000000000000000000000000000000";
      };
    in
    {
      packages = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system}; in rec {
          aimee = pkgs.stdenvNoCC.mkDerivation {
            pname = "aimee";
            inherit version;
            src = pkgs.fetchurl {
              url = "https://github.com/${repo}/releases/download/v${version}/aimee-${targets.${system}}";
              sha256 = hashes.${system};
            };
            dontUnpack = true;
            dontConfigure = true;
            dontBuild = true;
            nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [
              pkgs.autoPatchelfHook
            ];
            buildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [
              pkgs.stdenv.cc.cc.lib
              pkgs.openssl
            ];
            installPhase = ''
              runHook preInstall
              install -Dm755 $src $out/bin/aimee
              runHook postInstall
            '';
            meta = with pkgs.lib; {
              description = "Aimee Codes - agentic coding assistant CLI";
              homepage = "https://github.com/${repo}";
              license = licenses.asl20;
              mainProgram = "aimee";
              platforms = builtins.attrNames targets;
            };
          };
          default = aimee;
        });

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/aimee";
        };
      });
    };
}
