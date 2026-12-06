---
title: Overview
lead: A report engine for Ring, with an optional visual designer. A report is a Ring list: write it in your code or draw it, then preview, print or export it.
---

## Introduction

Welcome to the **Report Designer and Report Library for the Ring programming language**.

If your Ring program has data (a list of customers, orders, products, scores) and you need to show it as a good-looking document, this is what you use. You describe the report once: a title banner, column captions, one line for each record, totals, page numbers. Then the library fills it with your data and gives you a preview window, a printout, a PDF, PNG pages, an HTML page or a CSV file. Reports can group the records, count and sum them, color a value by a rule, and carry charts, pivot tables, barcodes, QR codes and images. Everything is plain Ring: the data is Ring lists and the report itself is a Ring list too.


A report is a Ring list: its page, data sets, groups, bands and the elements in the bands. The list can be written **inside your Ring code**, or kept in a report file (`.rrpt`, the same list in a text file), or drawn in the visual designer, which saves that file. The three are the same thing, so **the visual designer and the report files are optional**: a program can define its reports in code and use only the engine.

| Part | What it is |
|---|---|
| **The engine** | `reportlib/`, a library: your app gives it a report (a list in the code, or a file) and Ring lists as data, and it previews, prints or exports the result. This is all that a program needs |
| **The designer** | `reportdesigner.ring`, a RingQt window with bands, a canvas, a property grid, a data tree and undo/redo. Use it when you prefer to draw the report; it writes the `.rrpt` file |

![The same report in the designer](img/shots/designer-code.png "reportdesigner.ring docs/examples/code_report.rrpt")

### A report file, used from Ring code

The designer saves the report in a file (`.rrpt`). Your program loads it with `new Report("file.rrpt")`, gives it the data, and opens the preview. The data is a plain Ring list, one inner list for each record; the field names are given with it:

{{file:docs/examples/file_report.ring}}

The program opens the preview window, with the report filled with the data:

![The preview window of the report file](img/shots/file-preview.png "docs/examples/file_report.ring")

The window has buttons to print the report, to save it as a PDF, as images, as an HTML page or as a CSV file, and to move between the pages and zoom.

## What a report can do

* **Data from plain Ring lists**: 2D lists, lists of hash tables, nested lists for master/detail ([Data](data.html)).
* **Eight element types**: text, line, shape, image, barcode and QR code, chart, cross-tab, sub-report ([Elements](elements.html)).
* **Expressions** in `{braces}` with fields, parameters, system variables, aggregates and functions ([Expressions](expressions.html)).
* **Bands and groups** with page numbering, page-break controls, repeated headers and keep-together ([Bands, groups and pages](layout.html)).
* **Conditional formatting**, rich text and rotation of every element ([Formatting](formatting.html)).
* **Pivot tables and sub-reports** ([Cross-tabs and sub-reports](crosstabs-subreports.html)).
* **Output**: preview window, printer, PDF, PNG pages, HTML and CSV ([Export](export.html)).

## A report from a Ring app

{{file:docs/examples/list_report.ring}}

Its output:

{{output:docs/examples/list_report.ring}}

## A report in the code, without the designer

{{file:docs/examples/code_report.ring}}

It opens the same preview window as the report file in [A report file, used from Ring code](#a-report-file-used-from-ring-code) (see the picture there), because the list in the code is the same one that the file holds.

What the list contains:

* a **report header** with a rounded gradient shape (`:fill`, `:fill2`, `:gradient`), the title in Georgia, and the total of the report in `{sum(qty * price)}`
* a **column header** with captions on a dark fill
* a **detail band** that prints once for each of the 10 records. Its `:rules` give the zebra rows (`#row % 2 = 0`) and mark a quantity under 20 in red
* a **report footer** with a line and the totals, and a **page footer** with `Page {#page} of {#pages}`

The complete example, with groups, totals and page numbers, is `samples/inline_report.ring` ([A template without a file](api.html#a-template-without-a-file)).

The list is the same one that the designer saves, so the two ways mix. To keep a report that you wrote in code as a file that the designer can open:

```ring
oTpl = new ReportTemplate()
oTpl.aData = aReport
oTpl.normalize()                 # fills in what the list leaves out
oTpl.saveFile("pricelist.rrpt")
```

And a report that you drew in the designer can be loaded with `new Report("pricelist.rrpt")`, or the text of the file can be pasted into your program: it is already `aReport = [ ... ]`.


## Requirements

Ring 1.29 or later with RingQt (`load "guilib.ring"`). Windows is the platform that the project is tested on. The QR code and Code 128 encoders are pure Ring libraries ([ringqr](https://github.com/gaiamap/ringqr) and [ringbc](https://github.com/gaiamap/ringbc), MIT) that are copied into `reportlib/thirdparty`.

## Where to go next

| If you want to | Read |
|---|---|
| run the designer or a sample | [Getting started](getting-started.html) |
| build a first report step by step | [Your first report](tutorial.html) |
| learn the window | [The designer](designer.html) |
| feed a report from your program | [Data](data.html) and [The Report class](api.html) |
| see finished reports | [Samples](samples.html) |
| make a report in Arabic or another right-to-left language | [Arabic and right-to-left reports](arabic.html) |
| fix a problem | [Troubleshooting](troubleshooting.html) |
