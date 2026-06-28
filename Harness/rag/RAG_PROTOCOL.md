# RAG Protocol

Before a task:
1. Identify owner agent and task risk.
2. Retrieve only required files for that agent and task.
3. Create or update a context pack in `CONTEXT_PACKS/`.
4. Append retrieval details to `RETRIEVAL_LOG.md`.
5. If context confidence is low, stop unless the task is green and low-risk.

Conflict priority: human-approved product decisions, `AGENTS.md`, current assignment, roadmap, project status, memory files, older logs.
