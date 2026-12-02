# Services

Use this directory for reusable service-facing material that supports the workspace over time: curl requests, MCP configuration, setup notes, and small scripts. `clone-repos.rb` reads the local `repos.yml` manifest and clones missing codebases into `repos/`.

Keep credentials, tokens, and machine-specific overrides out of Git. Project-specific service code belongs with its project under `repos/`.

## Droplet SSH access

Copy `connect-droplet.env.example` to the ignored `connect-droplet.env`, then run `./services/connect-droplet.sh`. It prompts for the SSH password and opens a temporary multiplexed session at the configured socket. Starting it again replaces the session and prompts again; `--check` reports status and `--close` ends access immediately. No reusable key is created or installed.
