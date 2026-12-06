---
title: Samples
lead: A card for each sample program: the first page, the comment, the command and the source.
---

Each program is in `samples/UsingReportLib/`. Run it from that folder: `ring invoice_report.ring` opens the preview, `ring invoice_report.ring --pdf` writes a PDF. The pictures are the first page of each report. The templates (`.rrpt`) were made with the helper programs `make_templates.ring`, `make_advanced.ring`, `make_more.ring` and `make_subreport.ring`, or with the designer.

{{gallery:samples}}

## What each one shows

| Sample | Shows |
|---|---|
| `employees_report.ring` | a 2D list, groups, aggregates, conditional formatting |
| `orders_report.ring` | hash tables and master/detail |
| `invoice_report.ring` | banner, logo, cards, barcode and QR code, a PAID stamp, rich text notes |
| `catalog_report.ring` | landscape, KPI tiles, product images, data bars, groups |
| `directory_report.ring` | staff cards with circular avatars, badges, salary bars |
| `dashboard_report.ring` | KPI tiles and bar, stacked bar, area, donut, pie and hbar charts |
| `salesmatrix_report.ring` | two heat-map cross-tabs and a donut chart |
| `gradebook_report.ring` | groups with their own page numbers, conditional colors, progress bars |
| `stock_report.ring` | a cover page, low-stock rules, the `showdetail` parameter, a closing cross-tab |
| `certificate_report.ring` | one landscape page for each record, rich text, a rotated seal, a QR code |
| `subreport_report.ring` | a sub-report for the items of each order |
| `inline_report.ring` | a report written as a Ring list inside the program: no `.rrpt` file, `setTemplate` |

The Arabic (right-to-left) samples are on their own page: [Arabic and right-to-left reports](arabic.html).
