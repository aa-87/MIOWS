# MIOTPL: Mustache compatibility

**Target: 100% of the bundled Mustache specification fixtures.**

| Fixture group | Cases |
| --- | ---: |
| Comments | 12 |
| Delimiters | 14 |
| Interpolation | 42 |
| Inverted sections | 22 |
| Partials | 12 |
| Sections | 34 |
| Inheritance (extension) | 27 |
| Dynamic names (extension) | 21 |
| **Total** | **184** |

MIOTPLT executes these groups via JSONTESTRUNNER and RUNTEST1, exercising scalar and reference modes. Native cases and additional regression labels also exist. This is not a count of independent assertions or code coverage. The source fixtures have not been independently diffed against a pinned official specification release.

```bash
bash scripts/ci/run-tests.sh template
```

A successful run with all eight counts confirmed supports the statement **100% of the 184 bundled Mustache specification fixtures pass**. Until recorded, this is a target. For a broader claim about mustache.js, pin the JavaScript implementation and official specification version, compare exact output and document extension differences. No claim is made about the complete JS API, arbitrary JS lambdas or full Handlebars language.

References: [Mustache specification](https://github.com/mustache/spec), [mustache.js](https://github.com/janl/mustache.js). Keep template source and callable lambda values trusted; raw interpolation does not escape HTML. See [MIOTPL API reference](MIOTPL.md).

Native MIOTPL tests are silent on success. The dedicated template CI wrapper enables per-group fixture counts without changing ordinary test output. File-backed partial fixtures are isolated from each other on disk and in the compiled cache.

## Recorded verification

[GitHub Actions run 46202992588](https://github.com/aa-87/MIOWS/actions/runs/46202992588) at commit `522c890ca6819d096961a9d8704259237e99b454` completed successfully in YottaDB r2.02 UTF-8 mode, including all six gates and all 184 bundled fixtures in the template gate. This is evidence for that revision, not a claim of complete mustache.js API equivalence or future compatibility.
