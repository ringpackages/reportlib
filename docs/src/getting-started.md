---
title: Getting started
lead: Run the designer, run a sample, and use a report from your own program.
---

## Run the designer

Run the scripts from their own folder: the designer finds its files relative to it.

```
ringpm run reportdesigner
```

or, from the Ring folder:

```
cd tools/reportdesigner
ring reportdesigner.ring
ring reportdesigner.ring ../../samples/UsingReportLib/invoice.rrpt      # open a report at startup
```

A new report has a report header, a page header, a column header, a detail band and a page footer. Use **Report > Data Sets and Parameters** to declare the fields (they appear in the Data panel), then place text elements with `{field}` expressions in the detail band and press **F5** to preview.

> [!TIP] **File > Load Sample Data** fills the designer with JSON data so that the preview shows real rows while you design.

> [!TIP] New to the designer? [Your first report](tutorial.html) builds a grouped report step by step, in the designer and in code.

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
