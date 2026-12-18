{
  description = "NUS Beamer colour theme";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = f:
        nixpkgs.lib.genAttrs systems
          (system: f nixpkgs.legacyPackages.${system});

      name = "beamercolorthemenus";
    in
    {
      packages = forAllSystems (pkgs:
        let
          tex = pkgs.texliveBasic.withPackages (ps: with ps; [
            beamer
            hypdoc
          ]);
        in
        {
          default = pkgs.stdenvNoCC.mkDerivation {
            pname = name;
            version = "1.0";

            src = self;

            nativeBuildInputs = [
              tex
              pkgs.gnumake
              pkgs.bash
            ];

            buildPhase = ''
              runHook preBuild
              make all
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              dest="$out/share/texmf"

              install -Dm644 build/${name}.sty \
                "$dest/tex/latex/${name}/${name}.sty"

              install -Dm644 src/${name}.dtx \
                "$dest/source/latex/${name}/${name}.dtx"

              install -Dm644 build/${name}.pdf \
                "$dest/doc/latex/${name}/${name}.pdf"

              runHook postInstall
            '';
          };
        });
    };
}
