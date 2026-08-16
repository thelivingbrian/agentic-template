# Agentic Workspace Template

A small, versioned harness for agent-assisted development across one or more codebases. It keeps durable guidance, architecture decisions, dated learning notes, and reusable service helpers separate from the application repositories it coordinates.

This is deliberately a template. It contains no product source, cloned repository, service credential, or historical workspace note.

## Start A Workspace

1. Create a repository from this template and clone it locally.
2. Copy `repos.yml.example` to `repos.yml` and list the codebases needed for the work.
3. Run `ruby services/clone-repos.rb` to clone those codebases into `repos/`.
4. Keep enduring guidance in `agents.md` and `architecture.md`.
5. Record decisions, discoveries, and completed work in dated files under `notes/`.

## Layout

```text
agents.md          Guidance for people and coding agents
architecture.md    Workspace boundaries and conventions
notes/             Versioned, dated decisions and learning
repos/             Local clones of working codebases; ignored by Git
repos.yml          Local repository manifest; ignored by Git
repos.yml.example  Committed manifest schema and example
services/          Reusable curl, MCP, and service helper material
todo.md            Workspace-level task list
```

## Versioning Boundary

The harness documentation, notes, and reusable helpers are versioned here. The codebases under `repos/` and the machine-specific `repos.yml` manifest remain local. Each cloned codebase keeps its own Git history and remote.
