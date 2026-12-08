# Database (`.modelisation/database/`)

## Merise models
1. **MCD** (conceptual): entities, associations, attributes, cardinalities, business rules.
2. **MLD** (logical): tables, primary and foreign keys, integrity constraints.
3. **MPD** (physical): types, indexes and the SQL schema.

## Source of truth
Name the file that defines the real schema (`schema.sql`, `schema.prisma`, migrations). When a model and that
file differ, report it.

## Changes
Every schema change goes through a migration that can be replayed, and updates the models above.
