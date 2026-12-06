---
title: Getting started
lead: Run the designer, run a sample, and use a report from your own program.
---

## Install

ReportLib is published in ringpackages, the package registry of RingPM, the Ring package manager. Install it from there with one command:

```
ringpm install reportlib from ringpackages
```

RingPM finds `reportlib` in ringpackages, downloads the package and runs its `setup.ring`. To start the designer:

```
ringpm run reportlib
```

The package is one zip file that `setup.ring` extracts into the Ring folder:

| Folder | What is in it |
|---|---|
| `libraries/reportlib/` | the report engine |
| `bin/load/reportlib.ring` | the loader: a program uses the engine with `load "reportlib.ring"` |
| `samples/UsingReportLib/` | the samples (run them from that folder) |
| `tools/reportdesigner/` | the designer, its tests and this documentation (`docs/html/index.html`) |

The project folder has the same layout, so copying its folders into the Ring folder is an installation too. After a change in the project, rebuild the zip with `ring tools/makepackage.ring`.

## Run the designer

Run the scripts from their own folder: the designer finds its files relative to it.

```
ringpm run reportlib
```

or, from the Ring folder (to open a report at startup too):

```
cd tools/reportdesigner
ring reportdesigner.ring
ring reportdesigner.ring ../../samples/UsingReportLib/invoice.rrpt      # open a report at startup
```

A new report has a report header, a page header, a column header, a detail band and a page footer. Use **Report > Data Sets and Parameters** to declare the fields (they appear in the Data panel), then place text elements with `{field}` expressions in the detail band and press **F5** to preview.

> [!TIP] **File > Load Sample Data** fills the designer with the rows of a Ring list file (or JSON) so that the preview shows real rows while you design.

> [!TIP] New to the designer? The [Designer tutorial](designer-tutorial.html) draws a product list step by step with pictures; [Your first report](tutorial.html) then builds a grouped report, in the designer and in code.

## Run a sample

Each sample is a small program with its own file in `samples/UsingReportLib/`:

```
cd samples/UsingReportLib
ring invoice_report.ring            # the preview window
ring invoice_report.ring --pdf      # write invoice.pdf instead
```

The [Samples](samples.html) page lists all of them with a picture and the source.

## Use a report in your program

Load the library, create a `Report` from a template, give it data and call one of the output methods:

{{file:docs/examples/list_report.ring}}

{{output:docs/examples/list_report.ring}}

The data can also be a list of hash tables (a list of `[key,value]` pairs per row). The columns are only needed for a 2D list:

{{file:docs/examples/hash_report.ring}}

{{output:docs/examples/hash_report.ring}}

> [!NOTE] `new qApp {}` is needed because the pages are drawn with Qt. A program that only prints or exports does not need `exec()`; call `exec()` after `preview()` to keep the preview window open.

## The folders

| Folder | What is in it |
|---|---|
| `libraries/reportlib/` | the engine: template, expression, generator, renderer, preview window, `Report` class. `load "reportlib.ring"` loads it |
| `tools/reportdesigner/` | the designer (`reportdesigner.ring`, with its layers in `designer/`) and the tests (`tests/`, see [Tests and architecture](testing.html)) |
| `samples/UsingReportLib/` | templates (`.rrpt`), sample programs, sample data (`sampledata.ring`) and images |
| `bin/load/reportlib.ring` | the loader that makes `load "reportlib.ring"` work in every program |
| `docs/` | this documentation |
