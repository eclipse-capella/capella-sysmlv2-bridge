# Case 05 canonical — Component (valid Capella model)

Canonical counterpart of `05-component`: the same model with its intended Capella errors fixed in Capella.

- `Sensor (2)` renamed `Sensor 2` (no homonym, I_19).
- The second part typed by `Wheel Part` deleted.
- `Controller` no longer human (it has a sub-component).

## Covered variants

All the variants of `05-component`, except V05.05, V05.21 and V05.23, which are replaced by their canonical forms: V05.05c (Controller not human), V05.21c (distinct names), V05.23c (one part per component).

## Missing variants

| Variant | Rules | Comment |
| --- | --- | --- |
| Degraded variants V05.05, V05.21, V05.23 | COMP-03, MIG-4, COMP-09 | Covered by `05-component` |

## Validity in Capella (Validate Model)

No error. Warnings only (DCOV_06, DWF_DC_07, "should be HUMAN", I_41, TC_*, TJ_*). See `capella-validation.json`.
