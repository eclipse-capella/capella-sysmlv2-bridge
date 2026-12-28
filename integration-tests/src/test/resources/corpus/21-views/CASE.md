# Case 21 — Views

Mapping rows VIEW-01 to VIEW-09. Dimensions taken from Sirius (`viewpoint::DRepresentationDescriptor`: name, target, description; `diagram::DDiagram` and its elements). The diagrams are read from the `.aird` next to the `.capella`.

The model is the one of case `23-physical` with its `.aird`, to which diagrams were added. The expected file is the one of case 23 plus the views.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V21.01** Diagram attached to a component (SAB, PAB, PCBD), to a function (SDFB), to a package (MCB), to a physical path (PPD) | VIEW-01, VIEW-05 | SA, PA |
| **V21.02** Kinds InterconnectionView, ActionFlowView, GeneralView | VIEW-02, VIEW-03 | SA, PA |
| **V21.03** Diagram name; two diagrams with the same name on the same element | VIEW-04, MIG-9 | PA |
| **V21.04** Diagram named like its kind: type qualified `Arcadia::<kind>` | MIG-49 | SA, PA |
| **V21.05** Shown elements: components, component and physical ports, nested nodes, exchanges, physical links | VIEW-06 | SA, PA |
| **V21.06** Relations shown as edges (port allocations): not exposed | VIEW-06 | PA |
| **V21.07** Empty diagram | VIEW-01 | SA, PA |
| **V21.08** Layout and style: not translated | VIEW-07 | all |
| **V21.09** Matrix (Physical Components/Actors - Physical Functions) attached to the physical architecture: `view … : Matrix` in the perspective package, rows and columns exposed by qualified names | VIEW-09, VIEW-05, VIEW-06 | PA |
| **V21.10** Old "Modes and States" diagram on the default region of the system: not translated | VIEW-08 | SA |
| **V21.11** Diagrams on two physical paths (one reusing the two others) | VIEW-01, VIEW-05 | PA |
| **V21.12** Mode machine diagram (MSM) attached to the default region: view written in the machine | VIEW-05, MIG-51 | SA |
| **V21.13** Class diagram (CDB) attached to the Data package of the perspective | VIEW-05 | PA |
| **V21.14** Reference models with their `.aird` (IFE, Level Crossing): exercised by the reference models, not by this expected file | VIEW-01 to VIEW-09 | all |

## Missing variants

None. Covered elsewhere: diagram attached to a composite state (`22-modes-states-canonical`, V22M.39); IDB (`22-interface`, V22I.17); capability sub-package (`18-capability-mission`, V18.20); scenarios (`26-scenario`, `28-epbs`); CIBD (`28-epbs`, V28.16).

## Findings

- `expose` takes a qualified name (`'Main Board'::'Flex Socket'`), not a feature chain: the SysML v2 pilot implementation refuses `expose 'Main Board'.'Flex Socket'`.
- A diagram named like its kind (`view SAB : SAB`), or next to a view of that name, makes the view designate itself as its type: the type is qualified (MIG-49).
- A Capella matrix shows collapsed functions: only the root function is a column, so only it is exposed.

## Validity in Capella (Validate Model)

No error: the case reuses the project of `23-physical`. See `capella-validation.json`.
