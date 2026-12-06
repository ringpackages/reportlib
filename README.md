# ReportLib

ReportLib is a report engine and a visual report designer for the [Ring](https://ring-lang.github.io) language, built with RingQt.

* **Designer** - band based visual editor (`tools/reportdesigner/reportdesigner.ring`), optional: it draws the report and saves it as a `.rrpt` file
* **Engine** - `libraries/reportlib/`, a library any Ring app can use to preview, print or export reports
* **Data** - plain Ring lists: 2D lists, lists of hash tables (lists of `[key,value]` pairs), nested lists for master/detail
* **Report** - a Ring list (page, data sets, groups, bands, elements). It can be written inline in your code and given to `Report.setTemplate()`, or kept in a `.rrpt` file (the same list as text), so the visual designer and the report files are optional (`samples/UsingReportLib/inline_report.ring`)

## Screenshots

The designer, with an invoice report open (bands, canvas, data tree, property grid and report structure) :

<p align="center"><img src="docs/html/img/shots/designer-invoice.png" alt="The report designer with the invoice sample" width="900"></p>

Reports made with ReportLib (the samples in `samples/UsingReportLib/`, printed to PDF, PNG or HTML) :

<table>
<tr>
<td align="center"><img src="docs/html/img/shots/sample-dashboard_report.png" alt="Sales dashboard with charts" width="440"><br>Dashboard : charts and KPI tiles</td>
<td align="center"><img src="docs/html/img/shots/sample-invoice_report.png" alt="Invoice with QR code and barcode" width="440"><br>Invoice : QR code, barcode, stamp</td>
</tr>
<tr>
<td align="center"><img src="docs/html/img/shots/sample-gradebook_report.png" alt="Gradebook with groups, conditional colors and progress bars" width="440"><br>Gradebook : groups, conditional colors, progress bars</td>
<td align="center"><img src="docs/html/img/shots/sample-salesmatrix_report.png" alt="Cross-tab sales matrix" width="440"><br>Cross-tabs with a heat map, and a chart</td>
</tr>
</table>

Arabic and right-to-left reports (see *Arabic and right-to-left reports* below) :

<table>
<tr>
<td align="center"><img src="docs/html/img/shots/arabic-ar_invoice_report.png" alt="Arabic invoice" width="440"><br>Arabic invoice</td>
<td align="center"><img src="docs/html/img/shots/arabic-ar_certificate_report.png" alt="Arabic certificate" width="440"><br>Arabic certificate</td>
</tr>
</table>

## Install with RingPM

ReportLib is published in ringpackages, the package registry of RingPM, the Ring package manager. Install it from there with one command :

```
ringpm install reportlib from ringpackages
```

RingPM finds `reportlib` in ringpackages, downloads the package, and runs its `setup.ring`. Then :

```
ringpm run reportlib            # starts the designer
```

The package is one zip file (`package/reportlib.zip`) that `setup.ring` extracts into the Ring folder, like the other packages:

| Folder | What is in it |
|---|---|
| `libraries/reportlib/` | the report engine |
| `bin/load/reportlib.ring` | the loader: any program uses the engine with `load "reportlib.ring"` |
| `samples/UsingReportLib/` | the samples (run them from that folder) |
| `tools/reportdesigner/` | the designer, its tests and the documentation (`tools/reportdesigner/docs/html/index.html` after the install, `docs/html/index.html` in the project) |

```ring
load "reportlib.ring"
```

The project folder has the same layout, so a copy of its folders into the Ring folder is an installation too. After a change in the project, rebuild the zip with `ring tools/makepackage.ring`.


## Use a report from a Ring app

```ring
load "guilib.ring"
load "reportlib.ring"

aRows = [ ["Ali", "Cairo", 1500], ["Mona", "Giza", 2100] ]        # 2D list
# or list of hash tables : [ [ :name = "Ali", :city = "Cairo", :salary = 1500 ], ... ]

new qApp {
    oReport = new Report("employees.rrpt")
    oReport.setData("employees", aRows, ["name","city","salary"])   # columns only needed for 2D lists
    oReport.setParam("company", "Ring Systems")
    oReport.preview()          # preview window: print, PDF, images
    # oReport.printReport()    # print dialog
    # oReport.printDirect()    # default printer
    # oReport.exportPDF("out.pdf")
    # oReport.exportImages("page", 100)
}
```

Other methods: `setRecord(name, hash)`, `loadFromString(text)`, `setTemplate(list)` (a report written as a Ring list in the program, no .rrpt file : `samples/UsingReportLib/inline_report.ring`), `setBaseDir(dir)`, `generate()` (returns page count), `pageCount()`, `drawPage(painter, n)`.

Nested lists work as child data sets: a detail band with `source` set to the field holding the list (see `samples/UsingReportLib/orders.rrpt`).

## License

MIT License.
