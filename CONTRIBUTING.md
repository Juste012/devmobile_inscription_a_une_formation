# Contributing

Thank you for contributing. The same rules apply to people and to AI agents.

## Set up

```bash
git config core.hooksPath .githooks
```

## Rules

- Every change is justified, tested and documented.
- Never commit a secret, token or real personal data.
- An AI agent never approves its own pull request. A human gives the final approval.
- Tests follow [`.gouvernance/testing-governance.md`](.gouvernance/testing-governance.md).

## Branches and commits

- Branch: `feat/<name>`, `fix/<name>`, `docs/<topic>` or `refactor/<scope>`.
- Commits follow Conventional Commits: `type(scope): description`.
- Keep pull requests small: under 500 changed lines, 1000 at most.

## Checks that run automatically

| Hook | Checks |
| :-- | :-- |
| `pre-commit` | Secrets, `.env` files, suppression comments, format and lint of staged files |
| `commit-msg` | Commit message format |
| `pre-push` | Tests with coverage, then the whole repository |

## Pull requests

1. Fill in the pull request template.
2. Show the commands you ran and their real output.
3. Make sure CI passes and answer every review comment.

## Code of conduct

Be respectful, discuss the work rather than the person, and assume good faith.
