# Case 20 — Property values and common element attributes

Mapping rows PV-01 to PV-07, and ELEM-03, ELEM-07, ELEM-12, ELEM-17. Dimensions taken from the Capella metamodel (`capellacore::StringPropertyValue`, `IntegerPropertyValue`, `FloatPropertyValue`, `BooleanPropertyValue`, `EnumerationPropertyValue`, `PropertyValueGroup`, `EnumerationPropertyType`, `EnumerationPropertyLiteral`, `PropertyValuePkg`, `appliedPropertyValues`).

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V20.01** Integer, real, string and Boolean values on a component; string and real values on two functions | PV-01, MIG-48 | SA |
| **V20.02** Negative integer; string with double quotes; reserved name (`'part'`) | PV-01, MIG-16 | SA |
| **V20.03** Integer value without stored value (Capella displays 0) | MIG-48 | SA |
| **V20.04** Description of a value | PV-04 | SA |
| **V20.05** Group, nested group, empty group | PV-03 | SA |
| **V20.06** Enumeration value typed by a type of a Property Value Pkg; by a type owned by the element; without value, with the same name as its type | PV-05 | SA |
| **V20.07** Enumeration type without literal, in a sub-package | PV-05 | SA |
| **V20.08** Property Value Pkg and sub-package | PV-05, PKG-11 | SA |
| **V20.09** Shared value and group (owned by the package, applied to the system): not translated, rarely used | PV-06 | SA |
| **V20.10** Value on a package: not covered | PKG-06 | SA |
| **V20.11** Project type "ProgressStatus": not migrated as a value type (it is the status) | PV-05 | project |
| **V20.12** Description and progress status (the six ProgressStatus values, on SA, LA and PA functions and components); description and status of a package | ELEM-03, ELEM-07, PKG-06 | SA, LA, PA |
| **V20.13** Rich-text description (bold, italic, bullet list, link): written in Markdown | ELEM-03 | LA |
| **V20.14** Named constraint in text on a function, with two constrained elements: `comment … about` | ELEM-12, MIG-81 | SA |
| **V20.15** Constraint without name on a component, text with a link (`hlink`), no constrained element | ELEM-12, MIG-81 | SA |
| **V20.16** Named constraint without text: empty comment, reported | ELEM-12, MIG-81 | SA |
| **V20.17** String value on a function port, a functional exchange, a functional chain and a scenario of a capability, an exchange item and an interface: written as an attribute in the parameter, the flow, the action or the definition | PV-01 | SA |
| **V20.18** Value and group on a class; value on a numeric type; value on an enumeration: not written, loss reported | PV-01, PV-03, MIG-95 | SA |
| **V20.19** Properties of a component: typed by a numeric type with a default value, by a string with multiplicity 0..1, by a primitive class with a complex value, by a primitive class one property of which has several complex values (one partial), by a non-primitive class (reference); property homonym of a property value (the value is renamed `'Mass (2)'`); read-only property of an LA component typed by an SA type | DATA-32, DATA-02, DATA-03, DATA-05, DATA-09, DATA-11, MIG-9, MIG-25 | SA, LA |
| **V20.20** Two project-specific progress statuses: `TODO` (default table: `tbd`) and `WAITING FOR SUPPLIER` (not in the table: not written, reported) | ELEM-07, MIG-70 | SA, LA |
| **V20.21** Generic trace (`GenericTrace`) created with the Trace Manager from an SA function to an OA activity | ELEM-17, MIG-98 | SA, OA |

## Not applicable

| Variant | Reason |
| --- | --- |
| Unit (PV-02) | No equivalent in Capella: nothing to migrate |
| PVMT values (PV-07) | Add-on, not translated |
| Identifier (ELEM-10, `aliasIds`) | No form in the SysML v2 text: set by the migration in the model; to be tested in a model-based check, not in this textual corpus |
| Inherited attributes | Translated by a mapping row or not translated by decision; a residual value is reported (MIG-80) |

## Missing variants

None.

## Findings

- Capella applies to an element the values it owns (`appliedPropertyValues` lists the owned values): only applied values owned elsewhere are PV-06.
- A numeric or Boolean value at its default is not stored in the file: MIG-48.
- `JustificationLink` is not offered by the Trace Manager; only "Generic trace" is.
- The rich-text description was set through the API (hand-written HTML: `<p>`, `<strong>`, `<em>`, `<ul><li>`, `<a href>`), not typed in the Capella rich-text editor: the exact HTML that the editor produces is not checked. Tables and images are not covered.

## Validity in Capella (Validate Model)

No error; 20 warnings, including DWF_D_06 (property `reference` typed by the non-primitive class `Measurement`, intended, V20.19) and "The constraint … is not used in the model" for the two constraints without constrained element. Canonical case. See `capella-validation.json`.
