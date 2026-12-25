# Security policy

This is a learning project; it has no production deployment.

- Report a vulnerability (for example a leaked key or a vulnerable dependency) through GitHub's private vulnerability reporting on this repository rather than a public issue.
- Never commit credentials. Device-cloud user names and keys belong in CI secrets and environment variables; `.env` is ignored by git.
- Dependabot opens weekly update PRs for gems, npm packages and GitHub Actions.
