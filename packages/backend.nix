{ source, pkgs, ... }:
let
  ps = pkgs.python312.pkgs;

  fastapi-users-pkg = ps.buildPythonPackage rec {
    pname = "fastapi-users";
    version = "13.0.0";
    format = "pyproject";

    src = pkgs.fetchFromGitHub {
      owner = "fastapi-users";
      repo = "fastapi-users";
      rev = "v${version}";
      hash = "sha256-Mnduwqbzj8RUPGjF/kkQeKPDV85H2yRGRC1pHVSQ0/0=";
    };

    build-system = [ ps.hatchling ];

    dependencies = with ps; [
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

  fastapi-users-db-sqlalchemy-pkg = ps.buildPythonPackage rec {
    pname = "fastapi-users-db-sqlalchemy";
    version = "7.0.0";
    format = "pyproject";

    src = pkgs.fetchFromGitHub {
      owner = "fastapi-users";
      repo = "fastapi-users-db-sqlalchemy";
      rev = "v${version}";
      hash = "sha256-VP//iYzyflqzCn/SkgeoSN+DjirLBWuH9yDJwtcCXCA=";
    };

    build-system = [ ps.hatchling ];
    pythonRelaxDeps = true;

    dependencies = with ps; [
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
      pgvector
      fastapi-users-pkg
      fastapi-users-db-sqlalchemy-pkg
    ]
  );
in
pkgs.stdenv.mkDerivation {
  pname = "securo-backend";
  version = "0.11.0";
  src = source;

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
}
