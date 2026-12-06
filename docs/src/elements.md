---
title: Elements
lead: The eight element types of a band and their properties.
---

Every element sits in a band and has a position `x`, `y` and size `w`, `h` in millimeters (relative to the band and the left margin). These properties exist on every element:

| Property | Meaning |
|---|---|
| `visible` | an expression; the element is printed when it is true (`#page > 1`, `status = 'PAID'`) |
| `rotate` | the angle in degrees, clockwise |
| `rules` | conditional formatting rules ([Formatting](formatting.html)) |
| `opacity`, `shadow` | 0-100 percent; shadow offset in mm |

## Text

The text may contain `{expressions}`. Properties: `text`, `fontname`, `fontsize`, `bold`, `italic`, `underline`, `color`, `align` (left, center, right), `valign` (top, middle, bottom), `rtl` (`rtl` or `ltr`, empty follows the report; see [Arabic and right-to-left reports](arabic.html)), `fill`, `fill2` + `gradient`, `bordercolor`, `borderwidth`, `padding`, `wrap`, `hidedup` (print a value only when it differs from the row above), `grow` (the element and the band grow with the text), `format` (a number or date pattern) and `rich` (the text is a small HTML subset).

## Line and shape

A line has `linecolor`, `linewidth` and a `style` (solid, dash, dot, dashdot); it can be diagonal. A shape has a `shape` kind: `rect`, `rounded`, `pill`, `ellipse`, `triangle`, `diamond` or `arrow`, a fill (solid or gradient), a border, a corner `radius` and a `shadow`.

A shape with `percent` set to an expression from 0 to 100 draws a **data bar**: the shape over a `trackcolor` background (see the gradebook sample).

## Image

`source` is a path or an expression (`{photo}`). `fit` is `keep`, `stretch`, `center` or `cover`; `clip` is `rounded`, `ellipse`, `pill` or `diamond` (round avatars, thumbnails). Images have a border and opacity too. Relative paths are resolved from the folder of the template (or `setBaseDir`).

## Barcode and QR code

| Property | Meaning |
|---|---|
| `kind` | `code39`, `code128` (the set A, B or C is chosen automatically; `code128a`, `code128b`, `code128c` force one), `ean13` (12 or 13 digits, the check digit is added) or `qr` |
| `data` | the content, may contain expressions: `https://pay.example.com/invoice/{@invoiceno}` |
| `showtext` | print the readable text under the bars |
| `qrlevel` | QR error correction: L, M, Q or H |
| `quiet` | the quiet zone in modules; `fill` is the background |

QR versions 1-40 are chosen automatically. Content longer than the capacity of the code (about 1273-2953 bytes) is rejected: the element then shows a red placeholder and `rptLastError()` tells why.

## Chart

A **Chart** draws `bar`, `hbar`, `line`, `area`, `pie` or `donut` charts from any data set or nested list.

| Property | Meaning |
|---|---|
| `source` | data set name, or an expression returning a list (for example the `items` of an order). Empty = the main data set (filtered and sorted) |
| `label` | the expression for the category of each row, such as `month` |
| `values` | one expression per series, comma separated: `sales, cost` or `iif(region = 'East', sales, 0)` |
| `seriesnames` | the legend names, comma separated |
| `aggregate` | rows with the same label are combined: `sum` (default), `avg`, `count`, `min`, `max`, `none` |
| `sort`, `top` | sort by the first series (`asc` or `desc`) and keep the first N rows |
| `stacked`, `showvalues`, `grid`, `legend`, `colors`, `format`, `title` | appearance |

The values are evaluated for each row: do not use `sum()` inside them.

## Cross-tab and sub-report

These two are described in [Cross-tabs and sub-reports](crosstabs-subreports.html).

## The elements in the samples

![Dashboard sample: KPI tiles and charts](img/shots/sample-dashboard_report.png "samples/UsingReportLib/dashboard_report.ring")
