---
title: The Report class
lead: The class that a Ring app uses; everything else in libraries/reportlib/ is behind it.
---

```ring
load "guilib.ring"
load "reportlib.ring"

new qApp {
	oReport = new Report("employees.rrpt")      # the template file; use "new Report" for an empty one
	oReport.setData("employees", aRows, [ "name", "city", "salary" ])
	oReport.setParam("company", "Ring Systems")
	oReport.preview()
	exec()
}
```

`new Report` (no parentheses) makes an empty report, and `new Report("file.rrpt")` loads a file. Do not write `new Report()` with empty parentheses: Ring then calls `init` without its parameter, which is an error.

## Template

| Method | Does |
|---|---|
| `loadFile(cFile)` | loads a `.rrpt` file; relative image and sub-report paths use its folder |
| `loadFromString(cText)` | loads the template from the text of a report file (a Ring list, or JSON of older versions) |
| `setTemplate(aList)` | loads the template from a Ring list (the structure of the [.rrpt file](template-format.html)) |
| `setBaseDir(cDir)` | the folder for relative paths |
| `title()` | the title of the template |
| `lastError()` | the text of the last error (a template that did not load) |

## A report in the code, without the designer

{{file:docs/examples/code_report.ring}}

It opens the same preview window as the report file in [A report file, used from Ring code](index.html#a-report-file-used-from-ring-code) (see the picture there), because the list in the code is the same one that the file holds.

What the list contains:

* a **report header** with a rounded gradient shape (`:fill`, `:fill2`, `:gradient`), the title in Georgia, and the total of the report in `{sum(qty * price)}`
* a **column header** with captions on a dark fill
* a **detail band** that prints once for each of the 10 records. Its `:rules` give the zebra rows (`#row % 2 = 0`) and mark a quantity under 20 in red
* a **report footer** with a line and the totals, and a **page footer** with `Page {#page} of {#pages}`

The complete example, with groups, totals and page numbers, is `samples/UsingReportLib/inline_report.ring` ([A template without a file](#a-template-without-a-file) below).

The list is the same one that the designer saves, so the two ways mix. To keep a report that you wrote in code as a file that the designer can open:

```ring
oTpl = new ReportTemplate()
oTpl.aData = aReport
oTpl.normalize()                 # fills in what the list leaves out
oTpl.saveFile("pricelist.rrpt")
```

And a report that you drew in the designer can be loaded with `new Report("pricelist.rrpt")`, or the text of the file can be pasted into your program: it is already `aReport = [ ... ]`.

## A template without a file

A template is a Ring list, so a program can define the report itself and give it to `setTemplate`: no `.rrpt` file is read or written. The list has the structure of the [.rrpt file](template-format.html) (`:page`, `:datasets`, `:groups`, `:bands` with their `:elements`), and what you leave out takes its default: element ids, the page margins you do not set and so on.

{{file:samples/UsingReportLib/inline_report.ring}}

![The report of inline_report.ring](img/shots/sample-inline_report.png "samples/UsingReportLib/inline_report.ring")

Three ways to get a template without a file:

| Way | Use it when |
|---|---|
| a list literal, as above | the report is small and belongs to the program |
| `ReportTemplate` calls (`addBand`, `addElementTo`), then `setTemplate(oTpl.aData)` | the report is built by a loop or from data ([Your first report](tutorial.html#in-code)) |
| `loadFromString(cText)` | the text of a report file comes from somewhere else (a database, a web request). It is checked like a file ([The .rrpt file](template-format.html#reading-is-checked)) |

> [!NOTE] `setTemplate` takes the list as it is and does not run the security check, because a list in your program is not a file. Text that comes from outside goes through `loadFromString`.

## Data

| Method | Does |
|---|---|
| `setData(cName, aRows, aColumns)` | a data set from a 2D list or a list of hash tables ([Data](data.html)) |
| `setRecord(cName, aHash)` | a data set of one record |
| `setParam(cName, value)` | a parameter, `{@name}` in the report |
| `clearData()` | removes all the data sets |
| `findDataSet(cName)` | the position of a data set, or 0 |

## Pages

| Method | Does |
|---|---|
| `generate()` | builds the pages; returns the number of pages |
| `pageCount()` | the number of pages (generates when needed) |
| `paperWidth()`, `paperHeight()` | the paper size in mm |
| `drawPage(oPainter, nPage, nScale)` | draws a page on a `QPainter`; `nScale` is device pixels per layout unit (1/10 mm) |
| `drawAllPages(oPainter, oDevicePrinter)` | draws every page on a printer, with page breaks |

## Output

| Method | Does |
|---|---|
| `preview()` | the preview window |
| `printReport()` | the print dialog |
| `printDirect()` | prints on the default printer |
| `exportPDF(cFile)` | a PDF file |
| `exportImages(cPrefix, nDPI)` | `cPrefix1.png`, `cPrefix2.png` ...; returns the number of files |
| `exportHTML(cFile)` | one HTML file |
| `exportCSV(cFile)` | the table of the report |
| `setOption(cName, value)`, `option(cName)` | the export options ([Export](export.html#options)) |

A data change (`setData`, `setParam`) makes the next call of an output method generate again.

## The library behind it

| File | Role |
|---|---|
| `template.ring` | `ReportTemplate`: the structure of a report, used by the designer and the engine |
| `expression.ring`, `formatter.ring` | the expression parser and the number and date formats |
| `dataset.ring` | the data sets and the system variables |
| `generator.ring` | `ReportGenerator`: bands, groups, aggregates, page breaks, pages of display items |
| `renderer.ring` | `ReportRenderer`: draws the items on a `QPainter`, for the canvas, the preview, the PDF and PNG |
| `chart.ring`, `chartpainter.ring`, `crosstab.ring`, `crosstabpainter.ring`, `barcode.ring`, `richtext.ring` | the special elements |
| `htmlexport.ring` | `ReportHtmlExporter` |
| `previewwindow.ring` | the preview window |
