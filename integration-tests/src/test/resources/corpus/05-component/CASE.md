# Case 05 — Component

Mapping sections: COMP, NODE, PKG-05. Dimensions taken from the Capella metamodel (`cs::Component`, `pa::PhysicalComponent`, `cs::Part`).

Every value of every dimension is covered at least once, and every pair of dimensions that interact (pairwise coverage), not every combination.

This case is **degraded**: it holds Capella errors on purpose (MIG-52). Its valid counterpart is `05-component-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V05.01** Entity that is neither actor nor human; entity containing an entity | COMP-01, COMP-09 | OA |
| **V05.02** Human actor | COMP-02, COMP-03 | OA, SA, LA, PA |
| **V05.03** Non-human actor | COMP-02 | OA, SA |
| **V05.04** Human component that is not an actor | COMP-03 | LA |
| **V05.05** Human component with a sub-component (breaks a tooling rule, migrated as it is) | COMP-03, COMP-09 | LA |
| **V05.06** System root (Capella name other than `system`) | STRUCT-12, NODE-03, MIG-1 | SA, LA, PA |
| **V05.07** Sub-component on two levels | COMP-09 | LA |
| **V05.08** Actor containing a component; component containing an actor | COMP-09 | LA |
| **V05.09** Component package owned by a component | PKG-05 | LA |
| **V05.10** Package inside a package of the structure (Capella only offers actors there) | PKG-05 | LA |
| **V05.11** Abstract actor (nothing written) | COMP-06 (Deferred) | LA |
| **V05.12** Node, Behavior | COMP-04, NODE-01, NODE-02 | PA |
| **V05.13** Node in a Node, Behavior in a Behavior | COMP-09, NODE-01, NODE-02 | PA |
| **V05.14** Physical actor of nature Node (default) and Behavior | NODE-01, NODE-02 | PA |
| **V05.15** Actor created in a Behavior component: Capella gives it the Behavior nature | NODE-02 | PA |
| **V05.16** Kind HARDWARE, SOFTWARE (not translated) | COMP-05 | PA |
| **V05.17** Function allocated to a component and to an actor; several functions allocated; function in a function package | COMP-08, PKG-01 | OA, SA, LA, PA |
| **V05.18** Component realization created by the LA to PA transition (a real `ComponentRealization`) | REAL-01 | PA |
| **V05.19** Default realizations of the roots | STRUCT-13, REAL-01 | SA to EPBS |
| **V05.20** Transition traces (not translated) | REAL-05 | SA, PA |
| **V05.21** Sibling homonyms (error I_19), the second one renamed | MIG-4 | LA |
| **V05.22** Name with double quotes, apostrophe, accent and trailing space | ELEM-02 | LA |
| **V05.23** Component typed by two parts (reuse) | COMP-09, MIG-6 | LA |
| **V05.24** Generalization: actor "Computer User" specializes "Generic Host" (nothing written) | COMP-07 (Deferred) | LA |
| **V05.25** Role "Support Role" allocated to the entity "Office" (nothing written) | COMP-10 (Not translated) | OA |
| **V05.26** Empty interface and data packages owned by a component: not translated | PKG-12 | LA |

## Not applicable

Inherited or secondary metamodel attributes that the mapping does not list (`ownedCommunicationLinks`, `in/outExchangeLinks`, `namingRules`, generic `ownedTraces`…): either translated by a mapping row or not translated by decision; a residual value is reported (MIG-80, tested in `10-functional-chain`, V10.22).

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Component available in a mode or state | MS-14 | 22-modes-states |
| Physical links and physical ports | PHYS-01, PHYS-04 | 23-physical |
| Provided and required interfaces | CP-06, IF-03 | 22-interface |

Deployment, ports, exchanges, description, status and property values of components are tested by the cases of their own sections.

## Not feasible in Capella 7.1

- Sub-component of the system in System Analysis: Capella does not offer it.
- Part and component with different names: Capella keeps the names synchronized. Only old models or models modified outside Capella can have it.
- Non-root physical component of unset nature: no longer creatable, but present in the official IFE sample (MIG-7).

## Findings

- An operational actor is created human by default: "Is Human" must be unticked for a non-human actor.

## Validity in Capella (Validate Model)

Degraded on purpose: 4 errors, all from intended variants (MIG-52).

| Capella error | Cause | Variant |
| --- | --- | --- |
| DWF_DC_36 "Controller is HUMAN and cannot be decomposed" | Controller is human and contains Watchdog | V05.05 |
| I_19 (twice) "contains 2 elements with conflicting names" | Two sibling components and two parts named Sensor | V05.21 |
| "The type Wheel Part should not have multiple parts" | Second part of the same component | V05.23 |

Warnings are method warnings (missing realizations, actors without entity, PA components not realized). See `capella-validation.json`.
