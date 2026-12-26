# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 RS-Key contributors

{
  description = "RS-Key SDK for Python";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachSystem [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ] (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        inherit (pkgs) lib;
        project = (builtins.fromTOML (builtins.readFile ./pyproject.toml)).project;
        py = pkgs.python3Packages;
        sdk = py.buildPythonPackage {
          pname = project.name;
          inherit (project) version;
          pyproject = true;
          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./pyproject.toml
              ./MANIFEST.in
              ./src
              ./tests
              ./contracts
              ./examples
              ./README.md
              ./LICENSE
              ./NOTICE
            ];
          };
          build-system = [ py.setuptools ];
          optional-dependencies.pytest = [ py.pytest ];
          nativeCheckInputs = [ py.pytestCheckHook ];
          preCheck = ''
            (cd contracts && sha256sum -c SHA256SUMS)
          '';
          pythonImportsCheck = [
            "rs_key"
            "rs_key.async_api"
          ];
          meta = {
            inherit (project) description;
            license = lib.licenses.agpl3Only;
          };
        };
      in
      {
        packages = {
          default = sdk;
          rs-key-sdk = sdk;
        };
        checks.rs-key-sdk = sdk;
        devShells.default = pkgs.mkShell {
          packages = [
            (pkgs.python3.withPackages (ps: [
              sdk
              ps.build
              ps.setuptools
              ps.wheel
              ps.pytest
              ps.mypy
            ]))
            pkgs.ruff
          ];
        };
        formatter = pkgs.nixfmt;
      }
    );
}
