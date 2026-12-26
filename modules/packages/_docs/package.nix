{
  python311Packages,
  writeShellApplication,
}:
writeShellApplication {
  name = "nixos-docs";

  runtimeInputs = with python311Packages; [
    mkdocs
    mkdocs-material
  ];

  text = ''
    #!/usr/bin/env bash
    echo "Starting MkDocs server..."
    cd "$FLAKE/docs"
    echo "Starting cleaning build ... "
    mkdocs serve
  '';
}
