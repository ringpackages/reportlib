---
title: Overview
lead: A report engine for Ring, with an optional visual designer. A report is a Ring list: write it in your code or draw it, then preview, print or export it.
---

## Introduction

A report is a Ring list: its page, data sets, groups, bands and the elements in the bands. The list can be written **inside your Ring code**, or kept in a report file (`.rrpt`, the same list in a text file), or drawn in the visual designer, which saves that file. The three are the same thing, so **the visual designer and the report files are optional**: a program can define its reports in code and use only the engine.

| Part | What it is |
|---|---|
| **The engine** | `reportlib/`, a library: your app gives it a report (a list in the code, or a file) and Ring lists as data, and it previews, prints or exports the result. This is all that a program needs |
| **The designer** | `reportdesigner.ring`, a RingQt window with bands, a canvas, a property grid, a data tree and undo/redo. Use it when you prefer to draw the report; it writes the `.rrpt` file |

![The designer with the gradebook sample](img/shots/designer-gradebook.png "reportdesigner.ring samples/gradebook.rrpt")

### A report in the code, without the designer

```ring
aReport = [
	:title = "Price list",
	:dataset = "products",
	:datasets = [ [ :name = "products", :fields = [ "name", "price" ] ] ],
	:bands = [
		[ :type = "detail", :level = 0, :height = 6, :elements = [
			[ :type = "text", :x = 0, :y = 0, :w = 120, :h = 6, :text = "{name}" ],
			[ :type = "text", :x = 120, :y = 0, :w = 60, :h = 6, :text = "{price}", :align = "right" ]
		] ]
	]
]

oReport = new Report("")
oReport.setTemplate(aReport)                       # no .rrpt file, no designer
oReport.setData("products", [ [ "Mouse", 14 ], [ "Keyboard", 25 ] ], [ "name", "price" ])
oReport.preview()
```

The complete example, with groups, totals and page numbers, is `samples/inline_report.ring` ([A template without a file](api.html#a-template-without-a-file)).

The list is the same one that the designer saves, so the two ways mix. To keep a report that you wrote in code as a file that the designer can open:

```ring
oTpl = new ReportTemplate()
oTpl.aData = aReport
oTpl.normalize()                 # fills in what the list leaves out
oTpl.saveFile("pricelist.rrpt")
```

And a report that you drew in the designer can be loaded with `new Report("pricelist.rrpt")`, or the text of the file can be pasted into your program: it is already `aReport = [ ... ]`.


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
| fix a problem | [Troubleshooting](troubleshooting.html) |
