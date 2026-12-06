---
title: Cross-tabs and sub-reports
lead: Pivot tables from a list, and a report inside a band.
---

## Cross-tab tables

The **Cross-tab** element builds a pivot table: one row per distinct *row expression*, one column per distinct *column expression*, and the *value expression* aggregated in each cell.

![Two heat-map cross-tabs of the sales matrix](img/shots/sample-salesmatrix_report.png "samples/UsingReportLib/salesmatrix_report.ring")

| Property | Meaning |
|---|---|
| `source` | a data set or a list expression (empty = the main data set, with the report filter) |
| `rows`, `cols`, `value` | expressions evaluated for every record: `region`, `quarter`, `amount` |
| `aggregate` | `sum` (default), `count`, `avg`, `min`, `max`. The totals are computed from the records, not from the cells |
| `rowsort`, `colsort` | `asc`, `desc`, `totaldesc`, `totalasc`, `none` (first seen) |
| `toprows` | keep only the first N rows after sorting (the top customers by total) |
| `rowtotals`, `coltotals`, `totallabel`, `cornertext` | the total column and row, and the texts |
| `format`, `empty` | the number format, and the text of cells without records |
| `heat`, `heatcolor` | color the cells from light to strong by value |
| `rowh`, `labelw`, `grow` | the row height, the label column width; `grow` makes the band as tall as the table |
| colors | `headfill`, `headcolor`, `labelfill`, `labelcolor`, `textcolor`, `totalfill`, `zebra`, `zebrafill`, `gridcolor`, `bordercolor` |

The table is one element and it is **not split across pages**: place it in a report header or footer, or in a band of its own with `grow`. The columns share the element width equally. The designer canvas shows sample data in it.

## Sub-reports

The **Sub-report** element prints another `.rrpt` file inside a band, fed by its own list. Use it for an order with its items, a customer with its invoices, a department with its staff.

| Property | Meaning |
|---|---|
| `file` | the report file, relative to the folder of the parent report |
| `source` | a list expression of the current row (such as `items`, a nested list of hash tables) or the name of a data set of the parent. Empty = the sub-report receives all the data sets of the parent |
| `params` | `name=expression; name=expression`: parameters of the sub-report (the parameters of the parent are passed too) |
| `grow` | the band grows with the content |

The sub-report is an ordinary report: groups, aggregates, charts, cross-tabs, conditional formatting and even other sub-reports work. It prints as one block as wide as the element, without its page header and footer. It is **not split across pages** (it moves to the next page if it does not fit), so use it for blocks shorter than a page. The designer shows a placeholder with the file name.

The sample program `samples/UsingReportLib/subreport_report.ring` prints orders, each with its items from `samples/UsingReportLib/order_items.rrpt`; `make_subreport.ring` builds the two templates.

{{file:samples/UsingReportLib/subreport_report.ring}}
