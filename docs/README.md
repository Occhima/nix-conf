# docs

MkDocs site for this config.

```bash
nix-shell -p 'python3.withPackages (ps: [ ps.mkdocs ])' --run 'mkdocs serve'
```

New pages need an entry in `mkdocs.yml`.
