# Capella to SysML v2 migration test corpus

This corpus checks a migration from Capella to SysML v2 against the mapping of the Arcadia SysML v2 library (`doc/ArcadiaLibraryMapping.md` and `doc/mapping/` in [eclipse-capella/arcadia-sysmlv2-lib](https://github.com/eclipse-capella/arcadia-sysmlv2-lib)) and against the migration rules of this repository (`doc/migration-rules.md`).

`CorpusIT` runs the bridge on every case. The generated model is compared with the expected one concept by concept, starting with components: see `doc/migration-tests.adoc`.

## One case per mapping section

Each case targets one section of the mapping (its number is the number of the section) and covers **every variant** of the concept: each value of each dimension (Capella metamodel and mapping rows) at least once, and each pair of dimensions that interact. A variant that cannot be built in Capella is listed in the `CASE.md` of the case, with its reason.

| Case | Mapping sections |
| --- | --- |
| `05-component`, `05-component-canonical` | COMP, NODE, PKG-05 |
| `08-function`, `08-function-canonical` | FUNC, FPORT, PKG-01, EI-01 |
| `10-functional-chain` | FC |
| `11-functional-exchange` | FE |
| `12-component-exchange`, `12-component-exchange-canonical` | CP, CE, EA |
| `18-capability-mission` | CAP, MIS |
| `20-property-values` | PV, ELEM |
| `21-views` | VIEW |
| `22-data-model`, `22-data-model-canonical` | DATA, EI |
| `22-interface`, `22-interface-canonical` | IF, CP-06 |
| `22-modes-states`, `22-modes-states-canonical` | MS, FC-10 |
| `23-physical` | PHYS, DEPL |
| `26-scenario` | SC |
| `27-rec-rpl` | REC |
| `28-epbs` | CI |

## Canonical and degraded cases

Every input model was built with Capella 7.1 tools and checked with **Validate Model**.

- A **canonical** case (`-canonical`, or a case without such a twin) has no Validate Model error.
- A **degraded** case holds Capella errors on purpose: Capella saves such models, and the migration must neither stop nor skip them; it writes what the mapping allows and reports each deviation (migration rule MIG-52). Each intended error is listed in the `CASE.md` of the case.

## Layout of a case

```
<case>/
  input/<case>.zip              Capella project: <project>/.project, <project>.capella, and the .aird / .afm when the case needs them
  expected/<case>.sysml         expected SysML v2 model, in textual notation
  CASE.md                       variants covered (Vnn.mm identifiers), missing and not feasible variants, findings, Capella validity
  capella-validation.json       last Validate Model result: date, Capella version, SHA-1 of the .capella, errors, intended errors, number of warnings
  capella-validation-report.html  Validate Model report exported by Capella (for the cases changed last)
```

The input archive has the form expected by the bridge command line (`capella2sysmlv2 INPUT_ZIP OUTPUT_DIRECTORY`). The `.aird` is included when the case tests views (VIEW) or when it was saved with the model; the `.capella` alone is what the transformation reads.

## Expected files

- Each expected file is **written by hand from the mapping**, never from the output of a tool. Each line is commented with the mapping row or the migration rule that justifies it, and with the variant identifier (`[V05.02] COMP-01 …`).
- The expected files are SysML v2 text. The bridge produces a model through services; the comparison is meant to use the textual export of that model.
- Every expected file is valid for the SysML v2 pilot implementation (0.64.0) with the library as it will be once its open pull requests are merged.
- Element names follow the migration rules in their default *rename* mode (MIG-53).
- Some textual details are only due to the textual notation (qualified names, quoting, names given to designate an element): they are listed in Annex A of `doc/migration-rules.md`. A comparison through the textual export should not depend on them.

## Migration report

Some rules (marked R in `doc/migration-rules.md`) require an entry in the migration report. The corpus does not hold expected reports: the bridge report is free in its form, and the `CASE.md` files name the variants that must produce an entry.

## Reference models

Real Capella models, such as the In-Flight Entertainment System, complete the corpus. They have no expected file.

## License

The files of this corpus are made available under the Eclipse Public License 2.0.
