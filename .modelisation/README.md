# `.modelisation/`

Specifications and design documents of the project. **The specification is authoritative: if the code
contradicts it, report the contradiction** instead of silently picking one.

Read the relevant module before an architecture change, a major refactoring or a schema change.

| Module | Content | Status |
| :-- | :-- | :-- |
| [Software](./logiciel/README.md) | Architecture, components, UML | Active |
| [Database](./database/README.md) | MCD, MLD, MPD, schema | Active |
| Product | Vision, backlog, stories | Not created |
| Design | Journeys, screens, design system | Not created |
| Decisions | Choices and their reasons | Not created |
| Acceptance | Given / When / Then scenarios, test list | Not created |

## Keeping it in sync

- New table, column or entity: update the database module.
- New subsystem or external API: update the software module.
- Structuring decision: record it, with the reason.
