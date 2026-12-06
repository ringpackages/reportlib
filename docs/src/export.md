---
title: Preview, print and export
lead: The preview window, the printer, PDF, PNG pages, HTML and CSV.
---

## Preview and print

```ring
oReport.preview()          # the preview window: pages, zoom, print, PDF, images, HTML, CSV
oReport.printReport()      # the print dialog
oReport.printDirect()      # the default printer, without a dialog
```

`preview()` opens a window; call `exec()` after it so that the program waits. The designer's **F5** opens the same window.

## Files

```ring
oReport.exportPDF("report.pdf")
oReport.exportImages("page_", 150)      # page_1.png, page_2.png ...; the number of files is returned
oReport.exportHTML("report.html")       # one self contained web page
oReport.exportCSV("report.csv")         # the table of the report
```

The preview window and the designer (File menu) have buttons for the same exports.

### HTML

Every page is a `<div>`. Texts are real, selectable text (fonts, colors, alignment, gradients, borders, rotation and opacity become CSS). Lines and the common shapes are CSS. Images are embedded, reduced to their display size. Cross-tabs are `<table>`s and sub-reports are nested blocks. Barcodes, QR codes, charts and the special shapes (triangle, arrow ...) are embedded pictures. The page prints with the right paper size from a browser.

### CSV

The column header texts, then one line per detail record. The cells are the texts of the detail band from left to right **as printed** (formatted numbers, so `3,137.50` is quoted).

{{file:docs/examples/hash_report.ring}}

{{output:docs/examples/hash_report.ring}}

## Options

Set them with `oReport.setOption(name, value)`:

| Option | Default | Meaning |
|---|---|---|
| `csvseparator` | `,` | use `;` for spreadsheets with a comma decimal separator |
| `csvmode` | `detail` | `all`: every printed band (report and group headers and footers, totals) with the band name in the first cell |
| `csvbom` | `0` | `1` writes a UTF-8 byte order mark, so that Excel opens non-English text correctly |
| `htmlembed` | `1` | `0` links the original image files instead of embedding them |
| `htmldpi` | `150` | the resolution of the embedded pictures |

## Pages as drawn

`generate()` returns the number of pages, `pageCount()` the same without generating again, and `drawPage(painter, n, scale)` draws page *n* on your own `QPainter` (`scale` is device pixels per layout unit, 1/10 mm). This is how you put a report page in your own window or widget.
