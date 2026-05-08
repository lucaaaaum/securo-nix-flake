{
  description = "Securo — self-hosted personal finance manager";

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
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        src = pkgs.fetchFromGitHub {
          owner = "securo-finance";
          repo = "securo";
          rev = "v0.10.3";
          hash = "sha256-3cHB5YRIC4q8FIPucpnbqDK7woZ6BhHOVQiWnGmNKrs=";
        };

        fastapi-users-pkg = pkgs.python312.pkgs.buildPythonPackage rec {
          pname = "fastapi-users";
          version = "13.0.0";
          format = "pyproject";

          src = pkgs.fetchFromGitHub {
            owner = "fastapi-users";
            repo = "fastapi-users";
            rev = "v${version}";
            hash = "sha256-Mnduwqbzj8RUPGjF/kkQeKPDV85H2yRGRC1pHVSQ0/0=";
          };

          build-system = [ pkgs.python312.pkgs.hatchling ];

          dependencies = with pkgs.python312.pkgs; [
            fastapi
            sqlalchemy
            pydantic
            makefun
            httpx
            hatch-regex-commit
            email-validator
            pwdlib
            pyjwt
            python-multipart
          ];

          pythonRelaxDeps = true;
        };

        fastapi-users-db-sqlalchemy-pkg = pkgs.python312.pkgs.buildPythonPackage rec {
          pname = "fastapi-users-db-sqlalchemy";
          version = "7.0.0";
          format = "pyproject";

          src = pkgs.fetchFromGitHub {
            owner = "fastapi-users";
            repo = "fastapi-users-db-sqlalchemy";
            rev = "v${version}";
            hash = "sha256-VP//iYzyflqzCn/SkgeoSN+DjirLBWuH9yDJwtcCXCA=";
          };

          build-system = [ pkgs.python312.pkgs.hatchling ];
          pythonRelaxDeps = true;

          dependencies = with pkgs.python312.pkgs; [
            fastapi-users-pkg
            sqlalchemy
            asyncpg
          ];
        };

        pythonEnv = pkgs.python312.withPackages (
          ps: with ps; [
            fastapi
            uvicorn
            sqlalchemy
            alembic
            asyncpg
            pydantic
            pydantic-settings
            python-jose
            passlib
            httpx
            python-multipart
            ofxparse
            celery
            aiofiles
            redis
            pyotp
            yfinance
            fastapi-users-pkg
            fastapi-users-db-sqlalchemy-pkg
          ]
        );

        frontend = pkgs.buildNpmPackage {
          pname = "securo-frontend";
          version = "0.0.3";
          inherit src;
          sourceRoot = "source/frontend";
          npmDepsHash = pkgs.lib.fakeHash;
          installPhase = "cp -r dist $out";
        };

        backend = pkgs.stdenv.mkDerivation {
          pname = "securo-backend";
          version = "0.0.3";
          inherit src;

          nativeBuildInputs = [ pkgs.makeWrapper ];

          installPhase = ''
            mkdir -p $out/lib/securo $out/bin
            cp -r backend/. $out/lib/securo/

            makeWrapper ${pythonEnv}/bin/uvicorn $out/bin/securo-api \
              --add-flags "app.main:app --host 127.0.0.1 --port 8000" \
              --chdir "$out/lib/securo" \
              --set PYTHONPATH "$out/lib/securo"

            makeWrapper ${pythonEnv}/bin/alembic $out/bin/securo-migrate \
              --add-flags "upgrade head" \
              --chdir "$out/lib/securo" \
              --set PYTHONPATH "$out/lib/securo"
          '';
        };

      in
      {
        packages.default = backend;
        packages.frontend = frontend;
        packages.backend = backend;

        apps.default = {
          type = "app";
          program = "${backend}/bin/securo-api";
        };
      }
    );
}
