{
  description = "A Nix flake for the python package darglint.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/26.05";
  };
  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
      commonShellHook = ''
        echo "-----------------------"
        echo "🌈 Your Dev Environment is prepared."
        echo "To run darglint use the command:"
        echo ""
        echo " nix run .# "
        echo ""
        echo "📒 Note:"
        echo "-----------------------"
        echo "We provide a ready-to-use"
        echo "VSCode environment which you"
        echo "can start like this:"
        echo ""
        echo "scripts/vscode.sh"
        echo "-----------------------"
        pre-commit clean > /dev/null
        pre-commit install --install-hooks > /dev/null
        pre-commit run --all-files || true
      '';
    in
    {
      packages.${system} = {
        darglint =
          let
            pname = "darglint";
            version = "1.8.1";
          in
          pkgs.python3Packages.buildPythonPackage {
            inherit pname version;
            pyproject = true;

            src = pkgs.python3Packages.fetchPypi {
              inherit pname version;
              sha256 = "sha256-CA1RBt8UmxmYIufufeucAStJiRU48UoRvmgQRPC7INo=";
            };
            nativeBuildInputs = [
              pkgs.python3Packages.poetry-core
              pkgs.python3Packages.pythonRelaxDepsHook
            ];
            pythonRelaxDeps = [ "poetry" ];
            postPatch = ''
              substituteInPlace pyproject.toml \
                --replace-fail 'poetry.masonry.api' 'poetry.core.masonry.api' \
                --replace-fail "poetry>=0.12" "poetry-core"
            '';
            propagatedBuildInputs = [ ];
            catchConflicts = false;
            doCheck = false;
          };
        default = self.packages.${system}.darglint;
      };
      devShells.${system} = {
        default = pkgs.mkShell {
          name = "darglint-dev-shell";
          shellHook = commonShellHook;
          packages = [
            pkgs.cspell
            pkgs.jq
            pkgs.markdownlint-cli
            pkgs.nixfmt
            pkgs.shellcheck
            pkgs.vscode
            (pkgs.python3.withPackages (ps: [
              ps.python
              ps.pre-commit-hooks
            ]))
          ];
        };
      };

    };

}
