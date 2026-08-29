# devcontainer-templates

Reusable [Dev Container Templates](https://containers.dev/implementors/templates/),
published to `ghcr.io/mmunier/devcontainer-templates`, sibling to
[devcontainer-features](https://github.com/mmunier/devcontainer-features).
Each template under `templates/` is self-contained and published
independently -- this isn't limited to a single template.

## claude-code-base

`common-utils` + Node + Claude Code (with persisted login) on a base image of
your choice, plus the `devcontainer.env.example` convention for local
secrets. Captures the parts of a devcontainer.json worth reusing across
projects, so new projects don't start from a copy-pasted, project-specific
file.

## Layout

- **`templates/claude-code-base/`** -- the canonical [Dev Container
  Template](https://containers.dev/implementors/templates/), spec-compliant
  (`devcontainer-template.json` + `.devcontainer/`). Options: `projectName`,
  `baseImage`. Written using the official `${templateOption:...}` syntax so
  it stays publishable as-is.
- **`scripts/apply.sh`** -- a local scaffolder that mirrors the same two
  options without needing a registry. See "Using it today" below for why
  this exists alongside the template instead of just the CLI.
- **`.github/workflows/publish-templates.yaml`** -- publishes
  `templates/claude-code-base` to `ghcr.io` via
  [`devcontainers/action`](https://github.com/devcontainers/action). Manual
  trigger (`workflow_dispatch`) only.
- **`.devcontainer/`** (repo root) -- this repo's *own* dev environment (a Go
  POC example), unrelated to the reusable template above.

## Using it locally: `scripts/apply.sh`

`devcontainer templates apply` only resolves templates from a real,
network-reachable OCI registry over HTTPS -- confirmed by reading the CLI's
source (`containerCollectionsOCI.ts`): every fetch is a hardcoded
`https://<registry>/v2/...` request, with no fallback for a local filesystem
path, a local OCI layout, or an already-pulled Docker image, and no local
cache short-circuit. So even though this template is published (see below),
applying it always means a real round-trip to `ghcr.io` and requires the
`devcontainer` CLI to be installed.

For a quick local scaffold with zero dependencies, use the script instead:

```
./scripts/apply.sh <target-dir> [--name NAME] [--image IMAGE]
```

Refuses to run if `<target-dir>/.devcontainer` already exists. Example:

```
./scripts/apply.sh ../my-rust-app --name my-rust-app --image mcr.microsoft.com/devcontainers/rust:1-trixie
```

Then:

```
cp <target-dir>/.devcontainer/devcontainer.env.example <target-dir>/.devcontainer/devcontainer.env
```

and add `devcontainer.env` to that project's `.gitignore`. It's loaded
automatically via `runArgs` in the template's `devcontainer.json`.

## Using the published Template

`claude-code-base` is published at
`ghcr.io/mmunier/devcontainer-templates/claude-code-base`. Apply it with the
official tooling directly, e.g.:

```
devcontainer templates apply \
  -w <target-dir> \
  -t ghcr.io/mmunier/devcontainer-templates/claude-code-base:1.0.0 \
  -a '{"projectName":"my-app","baseImage":"mcr.microsoft.com/devcontainers/rust:1-trixie"}'
```

or through VS Code's "Add Dev Container Configuration" picker (search for
`mmunier/devcontainer-templates`).

## Publishing

1. Bump `"version"` in `templates/claude-code-base/devcontainer-template.json`
   (publishing a version that's already published is a no-op/fails).
2. Push to `main`.
3. Run the **Publish devcontainer templates** workflow manually from the
   Actions tab.

The workflow publishes to
`ghcr.io/mmunier/devcontainer-templates/claude-code-base` and commits the
auto-generated `templates/claude-code-base/README.md` back to `main`.
