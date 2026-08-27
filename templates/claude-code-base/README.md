
# Claude Code base devcontainer (claude-code-base)

Common-utils + Node + Claude Code (with persisted login) on a configurable base image, plus the devcontainer.env.example convention for local secrets.

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| projectName | Value used for devcontainer.json's top-level "name". | string | my-project |
| baseImage | Base devcontainer image. Pick a language-specific one up front if you already know the stack, otherwise leave the plain base image. | string | mcr.microsoft.com/devcontainers/base:trixie |



---

_Note: This file was auto-generated from the [devcontainer-template.json](https://github.com/MMunier/devcontainer-templates/blob/main/templates/claude-code-base/devcontainer-template.json).  Add additional notes to a `NOTES.md`._
