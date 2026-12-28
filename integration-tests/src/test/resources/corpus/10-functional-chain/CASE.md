# Case 10 — Functional chain

Mapping rows FC-01 to FC-15. Dimensions taken from the Capella metamodel (`fa::FunctionalChain`, `oa::OperationalProcess`, `fa::FunctionalChainInvolvementFunction`, `fa::FunctionalChainInvolvementLink`, `fa::FunctionalChainReference`, `fa::SequenceLink`, `fa::ControlNode`).

Two more dimensions: **validity** (canonical: no structural error; degraded: saved but invalid, tolerated by the migration, MIG-52) and **topology** (shape of the control nodes).

The model has no Capella error; the degraded variants V10.19, V10.20 and V10.22 only raise warnings.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V10.01** Chain owned by the root function; by a sub-function | FC-01 | LA |
| **V10.02** Operational process | FC-01 | OA |
| **V10.03** Empty chain (written, not omitted) | FC-01 | LA |
| **V10.04** Function involvements; function involved twice (numbered references) | FC-02 | LA |
| **V10.05** Links to exchanges without exchange item, with two exchange items (FE-06), with one exchange item written with `of` | FC-03, FC-13 | LA |
| **V10.06** Link carrying only one of the exchange items of the exchange | FC-13 | LA |
| **V10.07** Exchange context of a link (free-text Capella constraint) | FC-08, MIG-82 | LA |
| **V10.08** Composite chain: reference to a chain, link from a function of the referenced chain | FC-04, FC-03, MIG-91 | LA |
| **V10.09** Two referenced chains joined by a common function | FC-11 | LA |
| **V10.10** Sequence link between two functions | FC-05 | LA |
| **V10.11** Control nodes OR (fork with two conditions), AND (one node that splits, one that joins, two conditions), canonical ITERATE (entry node and exit node with a back link) | FC-12, FC-14 | LA |
| **V10.12** Link to a function repeated in a loop: the function stays reachable directly | FC-03, FC-12 | LA |
| **V10.13** Kind COMPOSITE (not translated); precondition (not translated) | FC-07, FC-06 | LA |
| **V10.14** Chain with the same name as a function of the same function (renamed) | MIG-9 | LA |
| **V10.15** OR node that merges (several inputs, one output); nested nodes (OR after AND) | FC-12 | LA |
| **V10.16** Chain referenced twice in a composite chain (numbered references) | FC-04 | LA |
| **V10.17** Sequence link associated with an involvement link (not translated) | FC-15 | LA |
| **V10.18** Chain in the Physical Architecture created by transition, realizing the LA chain | FC-01, REAL-01 | PA |
| **V10.19** Saved empty chain (DWF_DF_03): migrated, not skipped — degraded | FC-01, MIG-52 | LA |
| **V10.20** Sequence link without exchange nor associated involvement link (DWF_DF_15, DWF_DF_03) — degraded | FC-05, MIG-52 | LA |
| **V10.21** Condition in text with a link to an element, exchange context in text with a link, condition of a sequence link without control node: text kept in `doc` (of the node, the link, the succession), links replaced by names | FC-08, FC-14, MIG-81, MIG-82 | LA |
| **V10.22** Residual attribute `isMulticast = true` on the exchange `Probe`: absent from the user interface, not translated, reported — degraded | MIG-80 | LA |

## Not applicable

Inherited metamodel attributes: translated by a mapping row or not translated by decision; a residual value is reported (MIG-80, V10.22).

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Chain owned by a capability | FC-01, CAP-03 | 18-capability-mission |
| Chain available in a mode or state | FC-10 | 22-modes-states |

## Not feasible with the Capella tools

- Sequence link between two chain references: refused ("Feature source expects SequenceLinkEnd"); a sequence link only joins function involvements and control nodes.

## Findings

- ITERATE: Capella builds it with two nodes (entry and exit joined by a back link). It is written as `merge` / `decide` with a back succession, which is standard SysML v2.
- Capella does not name control nodes: the textual notation names them "OR 1", "AND 2", "ITERATE 1" (MIG-17, textual only).
- A sequence-link condition and an exchange context are free-text constraints in Capella: the text is kept in `doc` (MIG-82); the `decide` stays without guard.

## Validity in Capella (Validate Model)

No error; 81 warnings.

| Rule | Count | Classification |
| --- | --- | --- |
| DWF_DF_16 (empty condition) | 19 | intended: links without condition |
| DWF_DF_15, DWF_DF_17 (back link between adjacent nodes) | 2 | intended: inherent to the canonical ITERATE shape (same as IFE) |
| DWF_DF_15 + DWF_DF_03, DWF_DF_03 | 3 | intended: degraded variants V10.19, V10.20 |
| I_36 (unused constraint) | 10 | Capella noise: the conditions are referenced by their sequence links (checked by query) |
| DCOM_03, TJ_*, TC_* | 47 | expected (functions not allocated, transitions) |

See `capella-validation.json`.
