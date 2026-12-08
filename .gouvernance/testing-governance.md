# Testing rules

These rules apply to this project, for people and AI agents alike.

## Test pyramid

| Level | Share | Covers | Constraints |
| :-- | :-- | :-- | :-- |
| Unit | about 70% | Business logic, calculations, invariants | No network, disk or real database. Whole suite under 5 seconds when possible. |
| Integration | about 20% | Adapters, persistence, API contracts, webhooks | Temporary database, mocked external HTTP. |
| End-to-end | about 10% | Critical user journeys and acceptance criteria in `.modelisation/recette/` | May run only before deployment. |

## Coverage

Enforced automatically by `.githooks/_common/run-tests.sh` (pre-push and CI):

- 80% minimum on the whole repository for Python, Go and Rust (`COVERAGE_MIN`).
- Node: the `coverage` script in `package.json` runs the tests and enforces the threshold (80% or more).
- JVM, .NET and PHP: configure the threshold in the build. The runner reports it as not checked.

Review criteria (not automated): 90% lines on core domain code, 80% on application services.

## Rules

1. Every bug fix comes with a test that fails without the fix.
2. Arrange, Act, Assert: keep the three phases visibly separate.
3. Tests share no mutable state and pass in any order.
4. No fixed sleeps. Wait on a condition with a bounded timeout.
5. Mock only at system boundaries (network, I/O, clock). Never mock the logic under test.
6. Never delete, skip or weaken a test to make a gate pass. Report the problem instead.

## The `test-architect` sub-agent

Delegate to it: designing and writing unit, integration and end-to-end tests, running the full suite,
and analysing coverage. Clients without sub-agents follow this file directly.
