# purrpush-deploy

A handy little action you can use in Forgejo Actions or GitHub CI runners to deploy a site to a `purrblish` host. Not that you have to use this, you can just use `curl` or something else. You do you. For now, this **only works on Linux amd64**, but that might change in the future.

**Security warning**: This action downloads and runs a binary version of the `purrblish` CLI tool. The download URL and checksum of the dowloaded file is pinned in each version of this action, but you still should treat this as an untrusted action. Don't give this action access to any security details, tokens, or anything that you don't want to be public (well, besides the purrblish password, of course).

## Basic Usage

### Forgejo

```yaml
- uses: https://github.com/purrblish/deploy-action@v26.12.0
  with:
    url: https://example.com/
    password: ${{ secrets.PURRPUSH_PASSWORD }}
    source: dist
    compress: true
```

I recommend setting up a local mirror of the action repo so you can run even if GitHub is down yet again. :)

### GitHub

```yaml
- uses: purrblish/deploy-action@v26.12.0
  with:
    url: https://example.com/
    password: ${{ secrets.PURRPUSH_PASSWORD }}
    source: dist
    compress: true
```

## Inputs

| Input              | Default        |                                                                                         |
| ------------------ | -------------- | --------------------------------------------------------------------------------------- |
| `url`              |                | Site to deploy to.                                                                      |
| `password`         |                | One of the site's deploy passwords. Pass it from a secret.                              |
| `source`           | workspace root | Directory whose contents the site should end up with. A `.purrignore` in it is honored. |
| `skip-compression` | `false`        | Do not automatically compress assets where it makes sense.                              |
| `max-batch`        |                | Split the push into uploads of at most this many MiB.                                   |
| `dry-run`          | `false`        | Show what would change without changing anything.                                       |
| `install-only`     | `false`        | Only install purrpush and put it on the `PATH`.                                         |
| `args`             |                | Extra arguments for purrpush, split on whitespace.                                      |

If you leave `url`, `password`, `source` or `max-batch` empty, the matching
`PURRPUSH_*` environment variable is used instead, so you can set them on the
job or workflow.

## Outputs

| Output |                                        |
| ------ | -------------------------------------- |
| `path` | Absolute path of the installed binary. |

## Running purrpush yourself

In case you only want to use this action to download the binary and then call it yourself, you can do that:

```yaml
- uses: purrblish/action@v26.12.0
  with:
    install-only: true
- run: purrpush --source dist
  env:
    PURRPUSH_URL: https://example.com/
    PURRPUSH_PASSWORD: ${{ secrets.PURRPUSH_PASSWORD }}
```
