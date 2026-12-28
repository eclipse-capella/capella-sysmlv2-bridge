# Case 27 — Replicable elements (REC and RPL)

Mapping section 27 (replicable elements), migration rule MIG-83. The REC and RPL were made with the Capella wizards "Create REC from selection" and "Instantiate RPL from REC"; the deviations were set through the API.

Dimensions: `re::CatalogElement` (kind, suffix, origin, currentCompliancy, defaultReplicaCompliancy, author, environment, purpose, version, tags, readOnly), `re::CatalogElementLink` (target, origin, unsynchronizedFeatures, suffixed), nature of the roots (component, function, allocation, port, part, property value), perspective, composed REC, RPL/REC deviations.

## Covered variants

| Variant | Rules | Where |
| --- | --- | --- |
| **V27.01** REC with three roots (a component and two functions), with allocations, ports, a sub-component, a property value | REC-01, REC-02, MIG-83 | LA, REC "Unit Network Adapter" |
| **V27.02** Source elements of the REC become typed usages; function ports and functional exchange outside the REC written in the usage | MIG-83, REC-04 | LA |
| **V27.03** Compliant RPL, suffix " - CMU", compliancy BLACK_BOX | REC-02, REC-06, REC-07 | LA, CMU |
| **V27.04** Modified RPL: port renamed (p1 → in1), value changed (rate 250), component added (Extra Unit), compliancy INHERITANCY_REUSE | REC-04, REC-07 | LA, PVDU |
| **V27.05** Unsuffixed root (Configure Network) renamed locally in the RPLs | REC-02 | LA |
| **V27.06** Link from an RPL to the rest of the model (Video Link on in1) | REC-03 | LA |
| **V27.07** Element of the REC missing from the RPL (p2 deleted), empty suffix, compliancy CONSTRAINT_REUSE — degraded | MIG-83, MIG-9 | LA, VSU |
| **V27.08** REC with a physical root and a physical port (Board), two RPLs suffixed "1" and "2" | REC-01, REC-02 | PA |
| **V27.09** REC composed of RPLs (Rack contains Board 1 and Board 2), and its RPL "Rack A" with an empty suffix | REC-08 | PA |
| **V27.10** Catalog, catalog package, compliancy definitions | REC-09, REC-07 | root |
| **V27.11** REC composed of an RPL of a composed REC (Cabinet contains Rack A), without RPL of its own (Capella warning) | REC-08, MIG-83 | PA, REC "Cabinet" |
| **V27.12** REC over two perspectives (LA component "Sensor" and the PA component realizing it, with the realization and the transition link), and its RPL "Sensor Unit - Aft"; homonym roots: second definition renamed | REC-01, REC-02, MIG-9 | LA and PA |
| **V27.13** Element outside the REC referenced by it: interface "Network Service" provided by p1 in the REC and in each RPL | REC-10, CP-06 | LA |
| **V27.14** Secondary fields: purpose, author, environment, version, tags, readOnly, `unsynchronizedFeatures` = name on the link of the renamed port; `suffixed` | REC-11, REC-12, REC-04, REC-06 | catalog |

## Missing variants

None.

## Deferred

| Variant | Reason |
| --- | --- |
| REC stored in a Capella library (REC-14) | Needs a second Capella project of library type; the corpus compares one file per case |

## Not feasible

- `REC_RPL` (REC-13): Capella only sets it when a link of a REC targets a catalog element (code read). The wizard is not offered when the selection holds an RPL, and a composed REC made from its elements links the elements, not the RPL. `REC_RPL` is handled as an RPL (not exercised by this case).
- `GROUPING` (REC-15): never set by Capella (code read).

## Findings

- Capella requires the part to have the name of its component: when the component of an RPL is suffixed but not its part, Validate Model reports an error.
- Two unsuffixed roots in the same parent give a name-conflict error: a REC whose functions are not suffixed has only one valid RPL per parent.
- A composed REC made by the wizard does not reference the included RPL; its links target the elements of the RPL.
- A REC over two perspectives carries the realization and the transition link; instantiation recreates the realization between the two roots of the RPL.

## Validity in Capella (Validate Model)

Degraded on purpose: 3 errors from V27.07 (catalog link without target, name conflicts in Root Logical Function twice). See `capella-validation.json`.
