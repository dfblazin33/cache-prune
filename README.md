# cache-prune

Cache cleanup for model and package directories. Keeps large caches from growing forever by age, with a dry-run default and a TOML policy file.

## Behavior
- Reads `config/cache-prune.toml` by default; `--config` overrides.
- Targets are tables under `[targets.<name>]`.
- `--dry-run` is the default; pass `--apply` to delete.
- `--target <name>` limits the run to one target.
- `--json` prints machine-readable candidate records.
- Missing target directories are skipped, not treated as errors.
- Symlinks are not followed; only regular files are considered.
- Age is matched with `find -mtime +N`.

## Usage
```sh
bin/cache-prune --config config/cache-prune.toml --dry-run
bin/cache-prune --target huggingface --apply
bin/cache-prune --json | jq '.items | length'
```

Sample text output:
```text
huggingface	1.2G	/home/me/.cache/huggingface/models/old.bin
scanned=1 bytes=1288490188 dry_run=1
```

## Policy
```toml
[defaults]
older_than_days = 30

[targets.pip]
path = "~/.cache/pip"
older_than_days = 21
```

## Caveats
- Deletes files only, not empty directories.
- No network calls and no package-manager hooks.
- `--apply` is irreversible; run without it first.
- Paths are expanded for `~` only.

## Tests
```sh
tests/run-tests.sh
```
