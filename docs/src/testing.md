---
title: Tests and architecture
lead: The tests of the project and how the pieces fit.
---

## How a report is made

| Step | Done by |
|---|---|
| 1. the template (`.rrpt`, mm) is read | `ReportTemplate` |
| 2. the expressions are compiled; the records are filtered, sorted and grouped | `ReportGenerator` |
| 3. the bands are evaluated into pages of display items `[type, x, y, w, h, element, data]` in 1/10 mm | `ReportGenerator` (two passes when `{#pages}` is used) |
| 4. the items are drawn with `QPainter` | `ReportRenderer` (canvas, preview, PDF, PNG) |
| 5. or written as HTML or CSV | `ReportHtmlExporter`, `Report.exportCSV` |

The item types are text, line, shape, image, barcode, chart, cross-tab and sub-report.

The designer is a chain of classes, each adding a layer: `DesignerState` > `DesignerCanvas` > `DesignerProperties` > `DesignerActions` > `DesignerDialogs` > `ReportDesignerController`. The canvas mouse and keys come through an event filter that calls `canvasPress`, `canvasMove`, `canvasRelease` and `canvasKey`.

## The tests

Run a test from the `tests` folder; each one prints `PASS` or `FAIL` for every check and `Failures: 0` at the end.

```
cd tests
ring test_engine.ring
```

| Test | Covers |
|---|---|
| `test_engine.ring` | the generator, expressions, aggregates, PDF and PNG output |
| `test_designer.ring` | the designer window and its actions |
| `test_dialogs.ring` | the dialogs of the designer, including the Sample Data window (generated and loaded rows) |
| `test_preview.ring` | the preview window |
| `test_previewzoom.ring` | the zoom percentage and the page number of the preview window follow the zoom and page buttons and the scrolling, and the zoom stays between 10% and 500% |
| `test_mouse.ring` | the canvas mouse and keyboard handlers, rotate handle included |
| `test_pagenum.ring` | page numbering, restart, number styles |
| `test_pagebreak.ring` | the page break controls |
| `test_grouping.ring` | group options and nesting |
| `test_rules.ring` | conditional formatting |
| `test_crosstab.ring` | cross-tab tables |
| `test_subreport.ring` | sub-reports |
| `test_richtext.ring` | rich text |
| `test_ringlist.ring` | the report file as a Ring list: round trips of every kind of text, the security check, old JSON files, undo snapshots, and the sample data files (a Ring list or JSON, with the same security check) |
| `test_rtl.ring` | right-to-left reports: mirroring, the direction of each element, and the bidi runs of mixed Arabic and Latin text |
| `test_functions.ring` | the expression functions |
| `test_export.ring` | HTML and CSV export, including reports with {#pages} (two passes) |

`try_rotate.ring` simulates a drag of the rotate handle and saves a screenshot.

> [!NOTE] The mouse tests call the handlers of the canvas with the same arguments as the event filter. Real operating system input (the right-click menu, modal dialogs, double-click) is not part of the automated tests.

> [!NOTE] `test_ringlist.ring` tries nine files that attempt to run code (a call, `load`, `new`, `see`, a loop ...); none may load or run.

## Rules for the Ring code

* Each file has its statements first, then its functions, then its classes. A global that is set after a function starts is ignored.
* Ring names are case insensitive: `oR` and `or` are the same name. A global with the name of an attribute of a class is looked up in the object scope.
* `new Report` without parentheses makes an empty report, but `new Report()` is an error (the parameter of `init` is missing); objects are copied on assignment, so pass `ref(obj)` to share one.

## The documentation

The pages of this site are the Markdown files in `docs/src`, built with [ringdoc](https://ring-lang.github.io): `ring ringdoc.ring build` in the `docs` folder. The programs whose output is shown are in `docs/examples` and are run when the site is built. `ring tools/makeshots.ring` makes the pictures, and `ring tools/makedesignertut.ring` makes the pictures of the [Designer tutorial](designer-tutorial.html) (it does the steps in the real designer window and saves it after each step).
