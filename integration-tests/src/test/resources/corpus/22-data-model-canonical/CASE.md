# Case 22 canonical — Data model (valid Capella model)

Canonical counterpart of `22-data-model`. Intended errors fixed in Capella:

- I_19 twice: the enumeration `Galley` renamed `Galley Kind`; the exchange item element `galley` renamed `galley 2`.
- DWF_D_16 (dependency cycle between `Cabin` and `Passenger`): the role `Passenger.cabin` deleted, so `DataAssociation3` is navigable one way only.

## Covered variants

All the variants of `22-data-model`, except V22D.26 (enumeration with the same name as a class), the homonym element of V22D.28 (`galley` / `Galley`) and V22D.31 (association navigable both ways).

Also covered here: data realizations (EI-05, DATA-28: V22D.23c, V22D.23d); reflexive association with a non-navigable role (DATA-06: V22D.32); abstract enumeration and enumeration generalizing it (DATA-08, MIG-97: V22D.34); bounded property `scores : Integer [0..*]` (DATA-20: V22D.35); property `slots : Integer [2..4]` with null value `0` (DATA-21: V22D.36).

## Missing variants

None.

## Not feasible (canonical)

| Variant | Reason |
| --- | --- |
| Homonyms (MIG-9), element homonym of its sibling, association with two navigable roles (MIG-9, MIG-12, MIG-50) | A homonym is a Capella validation error by nature. Covered, with their intended errors, by `22-data-model` |

## Findings

- Exchange item realizations are created in Capella through the property sheet ("Realized Exchange Items", Transfer Dialog).

## Validity in Capella (Validate Model)

No error; 20 warnings (DWF_D_06 properties typed by a class, DWF_D_11, DWF_D_12, DWF_D_14, DWF_D_18 collection `Roster` without type, TC_I_02, TC_I_06 exchange mechanism not defined). The input project only has the `.capella`. See `capella-validation.json` and `capella-validation-report.html`.
