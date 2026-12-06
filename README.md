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

## Documentation

The full documentation is in `docs/` (made with ringdoc). Open `docs/html/index.html`. To rebuild it :

```
cd docs
ring tools/makeshots.ring                       # the pictures
ring ../../ring/tools/ringdoc/ringdoc.ring build --refresh     # the pages (use the path of your Ring folder)
ring ../../ring/tools/ringdoc/ringdoc.ring check
```

## Run the designer

```
cd tools/reportdesigner
ring reportdesigner.ring [report.rrpt]
```

Design reports with bands (report header, page header, column header, group header/footer, detail, child detail, report footer, page footer), text/line/rectangle/ellipse/image/barcode elements, undo/redo, grid snapping, alignment tools, a property grid, a fields tree and a structure tree. Use *Report > Data Sets and Parameters* to declare the data sets (fields appear in the Data panel), *File > Load Sample Data* to preview with JSON data, and **F5** to preview.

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

## Samples

Run them from the `samples/UsingReportLib` folder:

```
cd samples/UsingReportLib
ring employees_report.ring          # 2D list + groups + aggregates
ring orders_report.ring             # hash tables + master/detail
ring invoice_report.ring          # branded invoice: banner, logo, cards, barcode, PAID stamp
ring catalog_report.ring          # landscape catalog: KPI tiles, product images, data bars, groups
ring directory_report.ring        # staff cards: circular avatars, department badges, salary bars
ring dashboard_report.ring        # KPI tiles + bar, stacked bar, area, donut, pie and hbar charts
ring salesmatrix_report.ring      # two heat-map cross-tabs + donut chart
ring gradebook_report.ring        # groups with own page numbers, conditional colors, progress bars
ring stock_report.ring            # cover page, low-stock rules, showdetail parameter, closing cross-tab
ring certificate_report.ring      # one landscape page per record, rich text, rotated seal, QR code
ring inline_report.ring           # a report defined as a Ring list in the program (no .rrpt file)
ring invoice_report.ring --pdf    # any of them: export to PDF instead of opening the preview

# Arabic (right to left) reports : ar_employees, ar_invoice, ar_students, ar_inventory, ar_sales,
# ar_certificate, ar_pricelist, ar_contacts, ar_inline
ring ar_employees_report.ring     # groups, zebra rows, totals, conditional colors
ring ar_invoice_report.ring       # Arabic-Indic digits, QR code, rich text
ring ar_sales_report.ring         # mirrored heat-map cross-tabs and a chart
ring ar_inline_report.ring        # an Arabic report written as a Ring list in the program
```

`make_assets.ring` draws the sample images (`images/`); `make_templates.ring` and `make_advanced.ring` rebuild the `.rrpt` files, and `make_arabic.ring` the Arabic ones.

## Arabic and right-to-left reports

The text is shaped and ordered by Qt, so Arabic, Hebrew or Persian reports need only a font with the letters, the page setting **Right to left report** (`page.rtl`) and a mirrored layout: **Report > Mirror Layout** in the designer (or `oTpl.mirrorLayout()`) moves the first column to the right. A text element can set its own direction (`rtl` = `"rtl"` or `"ltr"`, for e-mails and phone numbers), `arabicdigits(v)` writes Arabic-Indic digits and `monthname(n,"ar")` / `dayname(d,"ar")` give the Arabic names. See the *Arabic and right-to-left reports* page of the documentation.

## Visual features

* **Gradients** : `fill` + `fill2` (+ `gradient` = vertical / horizontal) on text, shapes and images
* **Shapes** : rect, rounded, pill, ellipse, triangle, diamond, arrow; `opacity`, `shadow` (offset in mm), dashed borders
* **Data bars** : a shape with `percent` = expression 0-100 draws a progress bar over `trackcolor`
* **Images** : fixed path or `{field}` expression; `fit` = keep / stretch / center / cover; `clip` = rounded / ellipse / pill / diamond (avatars, thumbnails); border, opacity
* **Conditional elements** : `visible` expression on any element or band (zebra rows, badges, stamps)
* **Rotation** : `rotate` in degrees (clockwise) on every element (text, line, shape, image, barcode, QR, chart). 90 and 270 give vertical labels (text wraps along the element height), other angles turn the whole element around its center; fills, borders and clipping rotate with it (stamps, watermarks, corner ribbons, tilted photos). In the designer, select an element and drag the round handle above it to rotate (Shift snaps to 15 degrees, 0/90/180/270 snap automatically). Text also has `opacity`
* **Fonts**, colors, borders, barcodes (Code39, EAN-13), page / group / report aggregates

### Rotating in the designer

Select one element: a round **rotate handle** with a stem appears above it (it follows the element's angle). Drag it around the element center.

* angle 0 is up, positive is clockwise, whole degrees
* snaps to 0 / 90 / 180 / 270 within 3 degrees; hold **Shift** to snap to 15 degree steps
* a red outline and the live angle show while dragging; releasing stores `rotate` (one Undo step)
* a rotated element shows a grey outline of its turned box next to the normal selection box
* you can also type the angle in the `rotate` property

### Grouping

Report > Groups adds a group (group expression + Group Header and Group Footer bands). Groups nest in the order of the list, and the records are sorted by the group expressions. Group aggregates (`{sum(price)}` in a group band) and `{#grouprow}` work per group. In Edit :

* **Sort descending** : the groups come out Z..A / newest first
* **Repeat the group header** on every page the group continues on
* **Summary only** : hide the detail rows, keep the group header, footer and totals (a drill-up summary of the same report)
* the page options (new page, keep together, restart page numbers, widow rows)
* **Move up / Move down** change the nesting order, the group bands follow

Tests : `tools/reportdesigner/tests/test_grouping.ring`.

### Page break controls

Band properties (Properties panel) :

* **Page break before** : the band starts a new page (detail bands : every row)
* **Page break before when** : an expression, the band starts a new page when it is true, for example `#row > 1 and (#row - 1) % 25 = 0` for 25 rows per page
* **Page break after** : the next band starts a new page. On a **Report Header** this makes a cover page (set *First page number* to 0 if the cover should not be counted). On a group footer it gives one group per page without leaving an empty last page.

Group options (Report > Groups > Edit) :

* **Start every group on a new page**
* **Keep the group on one page** : when the group does not fit in the rest of the page but would fit on a page of its own, it moves to the next page. The height is an estimate (header + footer + detail rows, growing texts are not measured)
* **Minimum detail rows kept with the group header** (widow control, default 1)
* **Restart page numbers** (see Page numbering)

Tests : `tools/reportdesigner/tests/test_pagebreak.ring`.

### Conditional formatting

Each element can have `rules`: the first rule whose condition is true formats the element. In the designer select an element and use **Report > Conditional Formatting...** (or right click > Conditional formatting...).

* condition : any expression, for example `salary >= 5000`, `status = 'Late'`, `#row % 2 = 0` (zebra rows)
* style : `property=value` pairs separated by `;`, any element property works, for example `color=#c62828; bold=1; fill=#ffebee; text=LATE {name}`
* file format : `"rules": [ { "when": "salary < 3000", "set": "color=#b71c1c; fill=#ffebee" } ]`
* the employees sample highlights high and low salaries; tests : `tools/reportdesigner/tests/test_rules.ring`

## Rich text

Turn on **Rich text** on a text element to mix fonts inside one element. The text is a small HTML subset :

| Markup | Effect |
|---|---|
| `<b>..</b>`, `<i>..</i>`, `<u>..</u>` | bold, italic, underline |
| `<font color="#c62828" size="14" face="Georgia">..</font>` | color, size (points), font name |
| `<big>..</big>`, `<small>..</small>` | 2 points bigger / smaller |
| `<br>` | new line |
| `&lt;` `&gt;` `&amp;` | a literal `<` `>` `&` |

Fields and expressions work as usual (`Name: <b>{name}</b> - <font color="#c62828">{qty}</font>`) and their values are escaped, so a name like `Ann <Admin>` prints as is. Word wrap, alignment, vertical alignment, padding, borders, fill, rotation and `grow` apply to the whole element, and the line height follows the biggest font of each line. In the designer, **Edit content** (double click) shows buttons that wrap the selected text in tags. HTML export keeps the formatting as spans, CSV export gives the plain text. The invoice sample uses it in the notes. Tests : `tools/reportdesigner/tests/test_richtext.ring`.

## Charts

A **Chart** element draws `bar`, `hbar`, `line`, `area`, `pie` or `donut` charts from any data set (or a nested list):

| Property | Meaning |
|---|---|
| `source` | data set name, or an expression returning a list (e.g. the `items` of an order). Empty = main data set (filtered and sorted) |
| `label` | expression for the category of each row, e.g. `month` |
| `values` | one expression per series, comma separated: `sales, cost` or `iif(region = 'East', sales, 0)` |
| `seriesnames` | legend names, comma separated |
| `aggregate` | rows with the same label are combined: `sum` (default), `avg`, `count`, `min`, `max`, `none` |
| `sort`, `top` | sort by the first series (`asc`/`desc`) and keep the first N (top-N charts) |
| `stacked`, `showvalues`, `grid`, `legend`, `colors`, `format`, `title` | appearance |

Values are evaluated per row; do not use `sum()` inside them. See `samples/UsingReportLib/dashboard.rrpt`.

## Cross-tab tables

The **Cross-tab** tool (or element type `crosstab`) builds a pivot table from Ring lists : one row per distinct *row expression*, one column per distinct *column expression*, and the *value expression* aggregated in every cell.

| Property | Meaning |
|---|---|
| `source` | data set or list expression (empty = the main data set, with the report filter) |
| `rows`, `cols`, `value` | expressions evaluated for every record, for example `region`, `quarter`, `amount` |
| `aggregate` | `sum` (default), `count`, `avg`, `min`, `max` (totals are computed from the records, not from the cells) |
| `rowsort`, `colsort` | `asc`, `desc`, `totaldesc`, `totalasc`, `none` (first seen) |
| `toprows` | keep only the first N rows after sorting (top customers by total) |
| `rowtotals`, `coltotals`, `totallabel`, `cornertext` | the total column / row and the texts |
| `format`, `empty` | number format, text for cells without records |
| `heat`, `heatcolor` | colour the cells from light to strong by value |
| `rowh`, `labelw`, `grow` | row height, label column width; `grow` makes the band as tall as the table |
| colors | `headfill`, `headcolor`, `labelfill`, `labelcolor`, `textcolor`, `totalfill`, `zebra`, `zebrafill`, `gridcolor`, `bordercolor` |

The table is one element : it is not split across pages, so place it in the report header/footer or in a band of its own (the band grows with `grow`), and the columns are shared equally inside the element width. The designer canvas shows sample data. Tests : `tools/reportdesigner/tests/test_crosstab.ring`.

## Sub-reports

The **Sub-report** element prints another report file (`.rrpt`) inside a band, fed by its own list : the usual way to print an order with its items, a customer with its invoices, or a department with its staff.

| Property | Meaning |
|---|---|
| `file` | the report file, relative to the parent report's folder |
| `source` | a list expression of the current row (for example `items`, a nested list of hash tables) or the name of a parent data set. Empty = the sub-report gets all the data sets of the parent |
| `params` | `name=expression; name=expression` : parameters of the sub-report (the parent's own parameters are passed too) |
| `grow` | the band grows with the printed content |

The sub-report is an ordinary report : groups, aggregates, charts, cross-tabs, conditional formatting and even other sub-reports work. It is printed as one block as wide as the element, without its page header and page footer. A sub-report is not split across pages (it moves to the next page when it does not fit), so use it for blocks shorter than a page. The designer canvas shows a placeholder with the file name. Sample : `samples/UsingReportLib/subreport_report.ring` (`make_subreport.ring` builds `order_items.rrpt` and `orders_sub.rrpt`). Tests : `tools/reportdesigner/tests/test_subreport.ring`.

## Barcodes

Barcode `kind`: `code39`, `code128` (character set A, B or C chosen automatically; `code128a`, `code128b`, `code128c` force one), `ean13` (12 or 13 digits, check digit added) and `qr`. `data` can contain expressions. Code 128 uses the pure-Ring [ringbc](https://github.com/gaiamap/ringbc) library (MIT, unmodified, in `libraries/reportlib/thirdparty/ringbc`).

## QR codes

A barcode element with `kind` = `qr` draws a QR code (versions 1-40, chosen automatically). `data` can contain expressions (`https://pay.example.com/invoice/{@invoiceno}`), `qrlevel` is the error correction (L, M, Q, H), `quiet` the quiet zone in modules, `fill` the background. The designer has a **QR Code** tool. The sample `invoice` has one. Text longer than the QR capacity (about 1273-2953 bytes) is rejected; the element then shows a red placeholder and `rptLastError()` tells why.

QR encoding uses the pure-Ring [ringqr](https://github.com/gaiamap/ringqr) library (MIT, copied unmodified into `libraries/reportlib/thirdparty/ringqr`).

## Export : PDF, images, HTML, CSV

```ring
oReport.exportPDF("report.pdf")
oReport.exportImages("page_", 150)      # page_1.png, page_2.png ...
oReport.exportHTML("report.html")       # one self contained web page
oReport.exportCSV("report.csv")         # the table of the report
```

The preview window and the designer (File menu) have buttons for the same exports.

**HTML** : every page is a `<div>`; texts are real, selectable text (fonts, colors, alignment, gradients, borders, rotation and opacity become CSS), lines and the common shapes are CSS, images are embedded (reduced to their display size), cross-tabs are `<table>`s and sub-reports are nested blocks. Barcodes, QR codes, charts and the special shapes (triangle, arrow ...) are embedded pictures. The page prints with the right paper size from a browser.

**CSV** : the column header texts followed by one line per detail record, the cells being the texts of the band from left to right *as printed* (formatted numbers, `"3,137.50"`). Options with `oReport.setOption(name, value)` :

| Option | Default | |
|---|---|---|
| `csvseparator` | `,` | use `;` for spreadsheets with a comma decimal separator |
| `csvmode` | `detail` | `all` : every printed band (report/group headers and footers, totals) with the band name in the first cell |
| `csvbom` | 0 | 1 writes a UTF-8 byte order mark so Excel opens non-English text correctly |
| `htmlembed` | 1 | 0 links the original image files instead of embedding them |
| `htmldpi` | 150 | resolution of the embedded pictures |

Tests : `tools/reportdesigner/tests/test_export.ring`.

## Expression language

Text elements contain `{expressions}` (`{{` / `}}` give literal braces). No `eval` is used; expressions are parsed by the library.

| Item | Examples |
|---|---|
| Fields | `{name}`, `{[Unit Price]}`, `{master.id}`, `{orders.number}` |
| Parameters | `{@company}` |
| System | `{#page}` `{#pages}` `{#sheet}` `{#sheets}` `{#row}` `{#grouprow}` `{#recordcount}` `{#date}` `{#time}` `{#now}` `{#title}` |
| Operators | `+ - * / % ^ & = != < > <= >= and or not` |
| Aggregates | `sum(x) count() avg(x) min(x) max(x) first(x) last(x)`, optional scope: `sum(x,"report")`, `"page"`, `"group"`, `"group2"` |
| Functions | the Ring functions (`upper lower left right substr char number fabs copy sqrt` ...) plus `iif format round coalesce` and date functions |

Formats: numbers `#,##0.00`, `0%`; dates `dd/MM/yyyy`, `dd MMM yyyy`. `{#pages}` and `{#sheets}` trigger a two pass generation.

### Page numbering

* `{#page}` / `{#pages}` : displayed page number and total. **Page > First page number** sets where numbering starts (default 1); the total follows it (start 5 with 3 pages gives 5..7).
* **Restart page numbers** (Report > Groups > edit group): every group starts on a new page and numbers from the start again, so `{#page}` / `{#pages}` count inside the group (Page 2 of 4 for that customer).
* `{#sheet}` / `{#sheets}` : the physical page and the total sheets, never restarted.
* Number styles : `{roman(#page)}` (IV), `{romanlower(#page)}` (iv), `{alpha(#page)}` (D). Example : `Page {#page} of {#pages}  -  {roman(#sheet)}`
* Hide a page header on the first page with the band or element `visible` expression `#page > 1`.
* Tests : `tools/reportdesigner/tests/test_pagenum.ring`.

## File format

`.rrpt` is a Ring list in a text file (like the forms of the Ring Form Designer, sizes in mm) : `:title`, `:dataset`, `:filter`, `:sort`, `:page`, `:datasets`, `:params`, `:groups`, `:bands` (each with `:elements`). The file is Ring code that sets `aReport = [ ... ]`; it is checked with `checkRingCode` (tokenslib) before it is evaluated, so a file cannot call functions, load libraries or open windows. JSON files of the older versions are still read; `samples/UsingReportLib/convert_rrpt.ring` converts them. See `samples/UsingReportLib/*.rrpt`. Tests : `tools/reportdesigner/tests/test_ringlist.ring`.

## Layout

```
libraries/reportlib/            engine (template, expression, generator, renderer, preview, Report API)
bin/load/reportlib.ring         the loader: load "reportlib.ring"
tools/reportdesigner/           reportdesigner.ring + designer/ (UI layers) + tests/
samples/UsingReportLib/         templates + sample apps (employees: 2D list + groups, orders: hash lists + master/detail)
docs/                           the documentation (ringdoc)
tools/makepackage.ring          builds package/reportlib.zip

tests (in tools/reportdesigner/tests/, run from that folder): test_engine.ring, test_designer.ring, test_preview.ring,
try_rotate.ring (simulated rotate-handle drag + screenshot), test_mouse.ring (canvas mouse + keyboard interaction through the real handlers)
```

Run scripts from their own folder. Regenerate the sample templates with `ring make_templates.ring` in `samples/UsingReportLib/`.
