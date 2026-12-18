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

          theme = pkgs.stdenvNoCC.mkDerivation {
            pname = name;
            version = "1.0";

            outputs = [ "out" "tex" "texdoc" "texsource" ];

            src = self;

            nativeBuildInputs = [
              tex
              pkgs.gnumake
              pkgs.bash
            ];

            passthru.tlDeps = ps: [
              ps.beamer
            ];

            buildPhase = ''
              runHook preBuild
              make all
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              install -Dm644 build/${name}.sty \
                "$tex/tex/latex/${name}/${name}.sty"

              install -Dm644 src/${name}.dtx \
                "$texsource/source/latex/${name}/${name}.dtx"

              install -Dm644 build/${name}.pdf \
                "$texdoc/doc/latex/${name}/${name}.pdf"

              mkdir -p "$out"

              runHook postInstall
            '';
          };
        in
        {
          default = theme;

          texlive = pkgs.texliveBasic.withPackages (_: [
            theme
          ]);
        });
    };
}
