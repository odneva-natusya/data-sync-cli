# data-sync-cli

Checksum-verified dataset sync for CSV exports. `bin/data-sync` wraps `rsync` with a manifest check so a partial copy never replaces a good local dataset.

## Quick start

```sh
./bin/data-sync --config config/datasets.conf --dataset csv-exports --dry-run
./bin/data-sync --config config/datasets.conf --dataset csv-exports --apply
```

The first run creates a manifest after a successful sync. Later runs verify that manifest before and after transfer.

## Flags

| Flag | Value | Purpose |
| --- | --- | --- |
| `--config` | path | Shell config with dataset arrays. Default: `config/datasets.conf`. |
| `--dataset` | name | Dataset key from the config. Required. |
| `--dry-run` | none | Print the rsync command without changing files. |
| `--apply` | none | Run rsync and refresh the manifest. |
| `--verify` | none | Check the existing manifest only. |
| `--help` | none | Show usage. |

Exactly one of `--dry-run`, `--apply`, or `--verify` is required.

## Environment

| Variable | Default | Meaning |
| --- | --- | --- |
| `DATA_SYNC_CACHE` | `${XDG_CACHE_HOME:-$HOME/.cache}/data-sync` | Manifest directory. |
| `DATA_SYNC_RSYNC` | `rsync` | Rsync binary to invoke. |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success. |
| `1` | Usage or config error. |
| `2` | Manifest verification failed. |
| `3` | Required command missing. |
| `4` | Rsync failed. |

## Sample output

```text
$ ./bin/data-sync --config config/datasets.conf --dataset csv-exports --dry-run
dataset: csv-exports
source:  /srv/exports/current/
dest:    /srv/datasets/csv-exports/
manifest /home/me/.cache/data-sync/csv-exports.sha256
rsync -az --partial --delete-delay /srv/exports/current/ /srv/datasets/csv-exports/
```

## Tests

```sh
bash tests/run-tests.sh
```

Tests use temporary directories and do not touch the network.
