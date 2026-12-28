# Case 08 canonical — Function (valid Capella model)

Canonical counterpart of `08-function`. Intended errors fixed in Capella: the Route function `Dispatch` has a single output port (rule DWF_DF_02) in SA and LA, and the two output ports of `Emit` have distinct names (`Out`, `Out 2`).

## Covered variants

All the variants of `08-function`, except the degraded forms of V08.09, V08.10 and V08.16, replaced by their canonical forms.

## Missing variants

| Variant | Rules | Comment |
| --- | --- | --- |
| Degraded variants V08.09, V08.10, V08.16 | FUNC-03, MIG-4 | Covered by `08-function` |

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Function available in a mode or state | FUNC-05 | 22-modes-states |

## Validity in Capella (Validate Model)

No error. Warnings only (DCOV_10, TJ_PA_04, completeness, dataflows). See `capella-validation.json`.
