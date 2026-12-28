# Case 22 — Data model

Mapping rows DATA-01 to DATA-29 and EI-03 to EI-09. Dimensions taken from the Capella metamodel (`information`: Class, Property, Service, Parameter, Association, Collection, Union, Unit, ExchangeItemElement, InformationRealization; `datatype`; `datavalue`).

This case is **degraded** (MIG-52). Its valid counterpart is `22-data-model-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V22D.01** Class, primitive class, abstract class, final class, Domain Element | DATA-01, DATA-02, DATA-08, DATA-24, MIG-27 | OA, SA, LA |
| **V22D.02** Generalization of a class (two levels) and of a data type | DATA-08 | LA |
| **V22D.03** Property typed by: predefined type, model type, primitive class, enumeration, Boolean, quantity, collection, no type | DATA-03, DATA-16, MIG-26 | LA |
| **V22D.04** Composition (with and without association), association, aggregation, class property without aggregation kind | DATA-04, DATA-05, DATA-07, MIG-25 | LA |
| **V22D.05** Association kept: composition, named association with non-navigable role, aggregation; default name | DATA-06, MIG-29, ELEM-02 | LA |
| **V22D.06** Cardinalities 1, 0..1, 1..*, 0..*; ordered; "Is Unique" ticked and not ticked | DATA-09, DATA-10 | LA |
| **V22D.07** Default value (literal, reference, enumeration, with unit); derived; read-only; read-only with default | DATA-11 | LA |
| **V22D.08** Visibilities PUBLIC, PROTECTED, PRIVATE, PACKAGE of a property; private type | DATA-12 | LA |
| **V22D.09** Bounded integer type (Natural), bounded real, unbounded integer, bounded string with pattern, unbounded string; excluded bounds (both, or minimum only); excluded maximum without maximum | DATA-13, DATA-22, DATA-25, MIG-21 | SA, LA |
| **V22D.10** Boolean with named literals | DATA-14 | LA |
| **V22D.11** Enumeration without values (literal `end`, reserved word), with values and domain type | DATA-15, MIG-16 | LA |
| **V22D.12** Package "Predefined Types": each predefined type replaced or kept; kept types used (SA) and unused (LA) | DATA-16, MIG-20 | SA, LA |
| **V22D.13** Collection of a data type typing two properties (kept, index not translated) | DATA-17 | LA |
| **V22D.14** Collection of classes typing two properties (not kept: multiplicity of each property) | DATA-17, MIG-24 | LA |
| **V22D.15** Union with discriminant and default property | DATA-18 | LA |
| **V22D.16** Named values: literal, string, reference, binary expression, unary NOT and SUC, enumeration, Boolean, complex value, collection value; values owned by a class and by a type | DATA-19, MIG-22, MIG-32 | LA |
| **V22D.17** Default value and null value of a type | MIG-34, DATA-21, MIG-33 | LA |
| **V22D.18** Bounds of a property: "inclusive" boxes unticked (Capella default), ticked, only one ticked; lengths | DATA-20, MIG-21 | LA |
| **V22D.19** Null value of a property | DATA-21 | LA |
| **V22D.20** Operation: parameters IN, OUT, INOUT, RETURN, EXCEPTION; by reference; asynchronous; abstract | DATA-23, DATA-29, MIG-30 | LA |
| **V22D.21** Static, final, key property | DATA-29, DATA-24, DATA-26 | LA |
| **V22D.22** Physical quantities with standard unit (Pa, h); numeric type bounded in a non-standard unit (Km/h) | DATA-27, MIG-23, MIG-77 | LA |
| **V22D.23** Exchange item realization (`Flight Info`, one to one): unnamed `allocation def :> Realization` in the realizing exchange item | EI-05 | LA |
| **V22D.23b** Realization of a class (`Flight`) and of a numeric type (`Altitude`): not translated, listed in the report; realizations of predefined types disappear with them (DATA-16) | DATA-28, DATA-16, MIG-78 | LA |
| **V22D.23c** Exchange item realizations: one SA item realized by two LA items; one LA item realizing two; chain SA, LA, PA | EI-05 | SA, LA, PA |
| **V22D.23d** Data realizations, all not translated and listed in the report: enumeration, Boolean type, string type, primitive LA class realizing two SA classes | DATA-28, MIG-78 | SA, LA |
| **V22D.24** Exchange item in Data and in a sub-package; abstract and final | EI-01, EI-04 | LA |
| **V22D.25** Exchange item elements: data type, composite class or not, direction IN, OUT, INOUT, UNSET, kind MEMBER, referenced properties, no type | EI-03, EI-06 to EI-09, MIG-26 | LA |
| **V22D.26** Class and enumeration with the same name in a package | MIG-9 | LA |
| **V22D.27** Class with the same name as its package; two properties without name (written without name, unless an association or a constraint must designate them) | PKG-04, MIG-31 | LA |
| **V22D.28** Property and exchange item element with the same name as their type (and sibling element typed by this type) | MIG-12, MIG-93 | LA |
| **V22D.29** Exception and Message in a data package (not in the mapping) | finding | LA |
| **V22D.30** Standard library imports | MIG-28 | SA, LA |
| **V22D.31** Association navigable both ways (the role moves to the class) | DATA-05, DATA-06, MIG-50 | LA |
| **V22D.32** Reflexive association (Passenger to Passenger): Capella names `passenger` both the navigable property and the non-navigable role; both ends take the class name, the second with the homonym suffix; the non-navigable role is renamed too | DATA-05, DATA-06, MIG-29, MIG-79 | LA |
| **V22D.33** Model types `String` and `Boolean` without constraint in package `Library`: not written, their usages take the standard types; model type `Integer` bounded (≤ 600): kept, `ScalarValues::Integer` qualified | DATA-13, DATA-16, MIG-89 | LA |
| **V22D.34** Abstract enumeration `Alert Level` and enumeration `Cabin Alert Level` generalizing it: neither the abstract flag nor the generalization are written, each enumeration keeps its own literals; reported. Capella reports nothing | DATA-08, DATA-15, MIG-97 | LA |
| **V22D.35** Multi-valued bounded property `scores : Integer [0..*]` (0 to 100, inclusive): bounds on each value, `scores->ControlFunctions::forAll { in v; v >= 0 and v <= 100 }` | DATA-20 | LA |
| **V22D.36** Property `slots : Integer [2..4]` with null value `0`: lower bound brought to 0 (`[0..4]`), value kept in `doc` | DATA-21, MIG-33 | LA |

## Not applicable

| Variant | Reason |
| --- | --- |
| Realization of a collection (DATA-28) | Capella has no realization field on a collection |
| Inherited attributes (`visibleInDoc`…) | Translated by a mapping row or not translated by decision; a residual value is reported (MIG-80) |

## Missing variants

None. DATA-06 (every association is written as a `connection def`) is covered by V22D.04, V22D.05, V22D.31 and V22D.32.

## Not feasible

| Variant | Reason |
| --- | --- |
| Unary operator NEG | Does not exist in Capella (`UnaryOperator`: NOT, POS, VAL, SUC, PRE) |
| Class with two generalizations | The Capella diagram tool refuses a second generalization on a class |
| Specialization of a final class | Refused by Capella |

## Findings

- Capella sets direction IN and kind MEMBER on the elements of an exchange item whose mechanism becomes OPERATION; the migration writes `in` on them (EI-07).
- `minInclusive` / `maxInclusive` are true by default on a numeric type and false by default on a Capella property: the default of a property gives excluded bounds when the modeler never opened the boxes (MIG-21).
- IFE: a class Media in a package Media; six unnamed roles (MIG-31). Level Crossing: exchange item elements with the same name as their type (MIG-12).
- In the IFE, 20 data realizations out of 26 are on classes or types (Level Crossing: none).
- Exchange item realizations are created in Capella through the property sheet ("Realized Exchange Items", Transfer Dialog).
- In `end <role> [m] item <end> : <class>`, the role is a feature of the class of the other end: with Capella default names on a reflexive association, the SysML v2 pilot implementation reports "Duplicate of inherited member name" (pilot only), hence MIG-79.

## Validity in Capella (Validate Model)

Degraded on purpose: 3 intended errors and 18 warnings.

| Capella error | Variant |
| --- | --- |
| I_19 enumeration and class with the same name ("Cabin Data": Galley / Galley) | V22D.26 |
| I_19 homonym element ("Galley Status": galley / Galley) | V22D.28 |
| DWF_D_16 dependency cycle between classes | V22D.31 |

See `capella-validation.json` and `capella-validation-report.html`.
