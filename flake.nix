{
    description = "Phantomat: a zoomable, infinite-canvas window manager for Hyprland";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
        flake-parts = {
            url = "github:hercules-ci/flake-parts";
            inputs.nixpkgs-lib.follows = "nixpkgs";
        };
    };

    outputs = inputs @ {
        self,
        nixpkgs,
        flake-parts,
        ...
    }:
        flake-parts.lib.mkFlake {inherit inputs;} {
            systems = ["x86_64-linux"];

            perSystem = {
                config,
                pkgs,
                ...
            }: {
                packages.spatialoverview = pkgs.hyprlandPlugins.mkHyprlandPlugin {
                    hyprland = pkgs.hyprland;
                    pluginName = "spatialoverview";
                    version = self.shortRev or self.dirtyShortRev or "unknown";
                    src = ./.;

                    buildInputs = with pkgs; [
                        lua5_4
                        pango
                    ];

                    enableParallelBuilding = true;
                    dontUseCmakeConfigure = true;
                    dontUseMesonConfigure = true;

                    buildPhase = ''
                        runHook preBuild
                        export SCROLLOVERVIEW_BUILD_VERSION="${self.shortRev or self.dirtyShortRev or "unknown"}"
                        make -j"$NIX_BUILD_CORES" all
                        runHook postBuild
                    '';

                    installPhase = ''
                        runHook preInstall
                        mkdir -p "$out/lib" "$out/share/phantomat"
                        install -m 0755 spatialoverview.so "$out/lib/libspatialoverview.so"
                        install -m 0644 examples/spatialoverview.lua "$out/share/phantomat/spatialoverview.lua"
                        runHook postInstall
                    '';

                    meta = {
                        description = "Phantomat: a zoomable, infinite-canvas window manager for Hyprland";
                        homepage = "https://github.com/akizminet/phantomat";
                        license = pkgs.lib.licenses.bsd3;
                        platforms = pkgs.lib.platforms.linux;
                    };
                };

                packages.default = config.packages.spatialoverview;

                devShells.default = pkgs.mkShell {
                    name = "phantomat-dev";

                    inputsFrom = [config.packages.spatialoverview];

                    nativeBuildInputs = with pkgs; [
                        meson
                        clang-tools
                        ninja
                        pkg-config
                    ];
                };
            };
        };
}
