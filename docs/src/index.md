---
title: Overview
lead: A band based report designer and a report engine for Ring. Design visually, then preview, print or export from any Ring app.
---

## Introduction

Ring Report Designer has two parts that share one file format (`.rrpt`, a Ring list):

| Part | What it is |
|---|---|
| **The designer** | `reportdesigner.ring`, a RingQt window with bands, a canvas, a property grid, a data tree and undo/redo |
| **The engine** | `reportlib/`, a library: your app loads a template, gives it Ring lists, and previews, prints or exports the result |

![The designer with the gradebook sample](img/shots/designer-gradebook.png "reportdesigner.ring samples/gradebook.rrpt")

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
