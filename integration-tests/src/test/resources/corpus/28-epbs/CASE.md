# Case 28 — EPBS

Mapping section 28 (EPBS), migration rules MIG-84 and MIG-85. The part of the model outside the EPBS (OA to PA) follows the rules of the other cases.

Dimensions: `epbs::ConfigurationItem` (kind: 8 values, itemIdentifier, ownedConfigurationItems, parts and their multiplicity, ownedPhysicalArtifactRealizations to PhysicalComponent / PhysicalLink / PhysicalPort, number of parts), `epbs::ConfigurationItemPkg` (in a configuration item), default structure of the EPBS.

## Covered variants

| Variant | Rules | Where |
| --- | --- | --- |
| **V28.01** Root configuration item (SystemCI) and its realization of the root physical component | CI-01, CI-02, CI-06, STRUCT-12 | System |
| **V28.02** Default structure of the EPBS without Functions, Interfaces, Data | CI-10, STRUCT-03/06/07/11 | EPBS |
| **V28.03** Kinds PrimeItemCI, HWCI, CSCI, COTSCI, InterfaceCI, NDICI, SystemCI, and unset | CI-02 | all |
| **V28.04** Identifiers (one with a space and a dot: "SW 2.1") as short names | CI-03 | Board, Control Software, Power Supply |
| **V28.05** Tree: prime item and its items | CI-04 | Main Assembly |
| **V28.06** Number of instances: [2], [0..3], 1 by default | CI-05 | Sensor, Board, Spare |
| **V28.07** Realization of Node and Behavior components, of several components by one item, of a physical link, of physical ports | CI-06 | Sensor, Board, Ethernet Cable, Port Kit, software |
| **V28.08** Configuration item with two parts ("Reuse Configuration Item"): definition and two usages, with number of instances — degraded | CI-07 | Board |
| **V28.09** Configuration item package in a configuration item, and an item in it | CI-08, PKG-09 | Accessories |
| **V28.10** Leaf configuration item without realization (Capella warning) | CI-01 | Software, Spare, Mounting Kit |
| **V28.11** NDI item, reported | CI-02, MIG-85 | Display Software |
| **V28.12** EAB view | VIEW | System |
| **V28.13** EPBS capability with an interface scenario (IS) and two configuration item lifelines; Capella allows no message in EPBS | CAP-01, CAP-04, CAP-08, SC-01, SC-21, SC-31 | Assemble Mouse |
| **V28.14** Constraint "x 2" (without text) on the part of Power Supply, as in Level Crossing (number of instances written as text, not interpreted) | ELEM-12, MIG-81, CI-05 | System |
| **V28.15** State machine "Supply States" on the configuration item Power Supply: not translated, reported | CI-11 | Power Supply |
| **V28.16** CIBD view "[CIBD] System" (product tree) | VIEW-01, VIEW-02, VIEW-05 | System |

## Missing variants

None. Ports and exchanges on a configuration item (rest of CI-11): neither the EAB palette nor the creation menu of an item offers them.

## Not feasible

- Realization by a configuration item of an element that is not a component, link or physical port: refused by Capella (validation error).

## Findings

- The EAB palette offers "Reuse Configuration Item" in single-part mode: an item can have several parts (basis of CI-07).
- A constraint set on the part of an item (or component) with a single part designates the usage (`about System::'Power Supply'`).

## Validity in Capella (Validate Model)

Degraded on purpose: 1 error from V28.08 ("should not have multiple parts when the project approach is in default mode": an item with several parts is only valid in the "reusable" project mode). 12 warnings. See `capella-validation.json`.
