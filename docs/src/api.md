---
title: The Report class
lead: The class that a Ring app uses; everything else in reportlib/ is behind it.
---

```ring
load "guilib.ring"
load "reportdesigner/reportlib/reportlib.ring"

new qApp {
	oReport = new Report("employees.rrpt")      # the template file; "" for an empty report
	oReport.setData("employees", aRows, [ "name", "city", "salary" ])
	oReport.setParam("company", "Ring Systems")
	oReport.preview()
	exec()
}
```

`new Report("")` needs its parameter even when you load the template later.

## Template

| Method | Does |
|---|---|
| `loadFile(cFile)` | loads a `.rrpt` file; relative image and sub-report paths use its folder |
| `loadFromString(cText)` | loads the template from the text of a report file (a Ring list, or JSON of older versions) |
| `setTemplate(aList)` | loads the template from a Ring list (the structure of the [.rrpt file](template-format.html)) |
| `setBaseDir(cDir)` | the folder for relative paths |
| `title()` | the title of the template |
| `lastError()` | the text of the last error (a template that did not load) |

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
