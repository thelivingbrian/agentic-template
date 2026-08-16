# Workspace Architecture

This repository is a development harness for coordinating work across projects and preserving the context that outlives an individual coding session.

- `agents.md` contains operating guidance for coding agents and collaborators.
- `architecture.md` defines this workspace's purpose and boundaries.
- `notes/` contains versioned workspace-level decisions, discoveries, and learning. Each note has a dated filename and H1 title.
- `repos/` contains locally cloned or checked-out codebases. Its contents are ignored because each codebase has independent version control.
- `repos.yml` is a local manifest for the repositories needed in one harness instance. `repos.yml.example` documents its shape, and `services/clone-repos.rb` clones its entries.
- `services/` accumulates reusable service configuration, curl requests, MCP material, and small operational helpers. Never commit secrets.
- `todo.md` holds workspace-level work that does not belong to a particular cloned repository.

This harness owns coordination material, not product implementation. Product source and its project-specific configuration belong in the relevant repository under `repos/`.
