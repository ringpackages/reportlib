---
title: Bands, groups and pages
lead: How the bands print, how groups work, and how to control page breaks.
---

## The bands

| Band | Prints |
|---|---|
| Report Header | once, at the start of the report |
| Page Header | at the top of every page |
| Column Header | at the top of every page, under the page header (the captions of the columns) |
| Group Header *n* | when the value of group *n* changes |
| Detail | once for each record |
| Child Detail | for the inner list of a record (master/detail), see [Data](data.html) |
| Group Footer *n* | when group *n* ends (subtotals) |
| Report Footer | once, at the end (grand totals) |
| Page Footer | at the bottom of every page |

A detail band can have its own `source` (a nested list), a **Print when** expression (`visible`), and can **grow** with its content.

## Groups

**Report > Groups** adds a group: a name, a group expression, and a pair of Group Header and Group Footer bands. The records are sorted by the group expressions, and groups nest in the order of the list. Aggregates in a group band (`{sum(price)}`) and `{#grouprow}` work per group.

In the group dialog:

| Option | Effect |
|---|---|
| **Sort descending** | the groups come out Z..A or newest first |
| **Repeat the group header** | the header prints again on every page that the group continues on |
| **Summary only** | the detail rows are hidden: you get headers, footers and totals, a drill-up version of the same report |
| **Start every group on a new page** | one group per page, without an empty last page |
| **Keep the group on one page** | if it does not fit in the rest of the page but would fit on a page of its own, it moves to the next page. The height is an estimate (header, footer, detail rows; growing texts are not measured) |
| **Minimum detail rows kept with the group header** | widow control, default 1 |
| **Restart page numbers** | see [Page numbering](expressions.html#page-numbering) |
| **Move up**, **Move down** | change the nesting order; the group bands follow |

![The gradebook: groups with their own page numbers](img/shots/sample-gradebook_report.png "samples/UsingReportLib/gradebook_report.ring")

## Page break controls

These are properties of a band:

| Property | Meaning |
|---|---|
| **Page break before** (`newpage`) | the band starts a new page. For a detail band, every row |
| **Page break before when** (`breakwhen`) | an expression: the band starts a new page when it is true. `#row > 1 and (#row - 1) % 25 = 0` gives 25 rows per page |
| **Page break after** (`breakafter`) | the next band starts a new page. On a **Report Header** it makes a cover page. On a group footer it gives one group per page |

The inventory sample has a cover page: its report header is 255 mm tall with *Page break after* on.

![The inventory report: a cover page and low-stock rows](img/shots/sample-stock_report.png "samples/UsingReportLib/stock_report.ring")

## Parameters that change the layout

A band's `visible` expression can use a parameter: the inventory report prints its detail band only when `@showdetail = 1`, so `oReport.setParam("showdetail", 0)` gives the warehouse totals only.
