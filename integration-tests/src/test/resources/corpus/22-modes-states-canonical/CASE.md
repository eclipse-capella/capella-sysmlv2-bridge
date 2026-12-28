# Case 22 canonical — Modes and states (valid Capella model)

Canonical counterpart of `22-modes-states`, with the single change that Validate Model requires: DWF_SM_01 (two initial states in the two regions of the machine `Sensor States`): the initial state and its transition are removed from the region `Watchdog`, in SA and LA.

## Covered variants

All the variants of `22-modes-states`, except V22M.07 with a region without initial state (Watchdog: no `transition first start then …`, MS-04). Fork, join, terminate, general fork to a non-initial state (`dispatch`) and entry and exit points with transitions are included (V22M.30, V22M.37).

| Variant | Rules |
| --- | --- |
| **V22M.39** Diagrams of the model (`.aird` in the input): 9 views (6 MSM, SDFB, SAB, empty LAB), including "MSM precise" attached to the region of the composite mode `precise`: the view is owned by the state `precise`. Machine views expose states, the transient state of an initial choice (MIG-44), the states of entry points, exit points and terminate (MS-16), and named transitions, including those with a generated name. Not exposed: function ports, regions, pseudo-states (initial, final, history, fork, join, choice). The 18 unnamed transitions, or merged in a choice, are reported (loss) | VIEW-01 to VIEW-06, MIG-51, MIG-65 |

## Missing variants

None except the degraded variant (concurrent regions with two initial states), covered by `22-modes-states`.

## Validity in Capella (Validate Model)

No error (warnings: DCOM_03/13, DCOV_06/09, DWF_DC_35, DWF_SM_14, TC_DF_10, TJ_*). The input project has the `.capella` and the `.aird`. See `capella-validation.json`.
