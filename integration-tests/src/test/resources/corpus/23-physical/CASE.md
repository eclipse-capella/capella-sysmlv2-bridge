# Case 23 — Physical links and paths, deployment

Mapping rows PHYS-01 to PHYS-14 and DEPL-01 to DEPL-05. Dimensions taken from the Capella metamodel (`cs::PhysicalPort`, `cs::PhysicalLink`, `cs::PhysicalPath` and its involvements, `fa::ComponentPortAllocation`, `fa::ComponentExchangeAllocation`, `cs::PhysicalLinkCategory`, `pa::deployment::PartDeploymentLink`).

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V23.01** Physical port of a node, a contained node, a deployed node, an actor, the system | PHYS-01 | SA, PA |
| **V23.02** Physical port with one and two component port allocations; without allocation | PHYS-02, MIG-99 | PA |
| **V23.03** Link between two sibling nodes; between a node and a node it contains; between a deployed node and a contained node | PHYS-03 | PA |
| **V23.04** Link between a node of the system and an actor (written in the package); between the system and an actor in SA | PHYS-03, MIG-47 | SA, PA |
| **V23.05** Link carrying two component exchanges, and one | PHYS-04 | PA |
| **V23.06** Empty physical path | PHYS-05 | PA |
| **V23.07** Physical link category "Cables", written like the other categories | PHYS-10 | PA |
| **V23.08** Realization of a physical link and of physical ports, created by the SA to LA actor transition | PHYS-11, PHYS-12 (Deferred) | LA |
| **V23.09** Behavior component deployed on a node and on an actor; node deployed on a node | DEPL-01, DEPL-02, DEPL-03 | PA |
| **V23.13** Path with two links in order, one of them a link of a node; traversed components not written | PHYS-05, PHYS-06, PHYS-07 | PA |
| **V23.14** Component exchange removed from a link and allocated to a path | PHYS-04 | PA |
| **V23.15** Path reusing two paths, in order | PHYS-08 | PA |
| **V23.16** Exchange allocated to the system-actor link in SA, with the port allocations created by Capella | PHYS-04, PHYS-02 | SA |
| **V23.17** Property values on a component exchange, a component port, a physical port, a physical link, a physical path, a mode | ELEM-09, PV-01 | SA, PA |
| **V23.18** Mode machine of the system with one mode (for the MSM diagram of case 21) | MS-01, MS-02 | SA |

Exercised by the reference models only (no line in this expected file):

| Variant | Rules | Model |
| --- | --- | --- |
| **V23.10** Link owned by a component that does not contain both its ends: written in the common ancestor | PHYS-03, MIG-11 | Level Crossing |
| **V23.11** Package exchange allocated to a path of a component | MIG-47 | Level Crossing |
| **V23.12** Paths with ordered links, and exchange allocated to a path | PHYS-04, PHYS-06 | Level Crossing |

## Not applicable

| Variant | Reason |
| --- | --- |
| Function port allocation to a physical port (PHYS-13), interfaces of a physical port (PHYS-14) | Not translated; not offered by the Capella editors |
| Deployment aspects and configurations (DEPL-05) | Not translated (legacy); no Capella tool creates them |
| Inherited attributes | Translated by a mapping row or not translated by decision; a residual value is reported (MIG-80) |

## Missing variants

None.

## Not feasible

| Variant | Reason |
| --- | --- |
| Link end through a part (PHYS-09) | Capella only creates a `PhysicalLinkEnd` in multipart mode, not used by the corpus ("Not translated – multipart mode") |
| Realization of a path (PHYS-11) | A path is drawn between nodes, in PA: there is no SA or LA path to transition |

## Findings

- Capella itself allocates component ports to physical ports when exchanges and links are drawn ("Flex Socket" receives "Status In" and "Data In").
- A behavior component deployed on an actor has its part in the system, not in the actor.
- Capella stores in the system a link between a node of the system and an actor (Level Crossing); the mapping wants it in the package (MIG-47).
- In Level Crossing, a package exchange and a system exchange have the same name ("Emergency stop"): MIG-47.

## Validity in Capella (Validate Model)

No error (36 warnings, including DWF_DC_03 empty path, intended, V23.06). Canonical case; `21-views` reuses its project. See `capella-validation.json`.
