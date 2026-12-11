## Code Style

- Write strictly idiomatic code according to library conventions
- Use the project's generators (Alembic, type gen; see Makefile and package.json scripts). Never hand-edit generated files.

### Comments

- Only include a comment when the *why* is non-obvious (a hidden constraint, a workaround, a subtle invariant). Default to no comment.
- Never reference tickets, PRs, or in-flight features in comments (no "for PLAT-123", "added for the auth rewrite", "part of the migration"). That context belongs in the PR description.
- Never use temporal or historical language ("used to", "previously", "now that we…", "after the refactor"). Comments describe the code as it is.

### Tests

- Name tests by the observable outcome or behavior under test, not by the code mechanics. A reader should understand *what the system does* from the test name alone — not *which function is called*.
  - Good: `it("rejects login when the password is expired")`
  - Bad: `it("calls validatePassword and returns 401")`
