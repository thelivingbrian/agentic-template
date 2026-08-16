# Services

Use this directory for reusable service-facing material that supports the workspace over time: curl requests, MCP configuration, setup notes, and small scripts. `clone-repos.rb` reads the local `repos.yml` manifest and clones missing codebases into `repos/`.

Keep credentials, tokens, and machine-specific overrides out of Git. Project-specific service code belongs with its project under `repos/`.
