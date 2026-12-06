---
title: The .rrpt file
lead: A report template is a JSON file; sizes are in millimeters.
---

The designer saves it and `Report` reads it. You can also write it by hand or build it in code (see `samples/make_more.ring`).

## The top level

| Key | Meaning |
|---|---|
| `version` | the format version, `1` |
| `title` | the title of the report (`{#title}`) |
| `dataset` | the name of the main data set |
| `filter`, `sort` | expressions for the main data set |
| `sampledata` | a JSON file with rows, used only by the designer preview |
| `page` | `size`, `orientation`, `width`, `height`, margins `ml mt mr mb`, `startpage` |
| `datasets` | `[ { "name": "...", "fields": [ "a", "b" ] } ]`: the schema |
| `params` | `[ { "name": "...", "default": "...", "description": "..." } ]` |
| `groups` | `[ { "name", "expr", "newpage", "restart", "keep", "minrows", "desc", "repeat", "summary" } ]` |
| `bands` | the bands, each with its `elements` |

## A band

| Key | Meaning |
|---|---|
| `type` | `reportheader`, `pageheader`, `columnheader`, `groupheader`, `detail`, `groupfooter`, `reportfooter`, `pagefooter` |
| `level` | the group number for group bands (1, 2 ...); 0 for the others |
| `height` | in mm |
| `visible` | an expression (print when) |
| `source`, `filter` | for a detail band of a nested list: the field and a filter |
| `newpage`, `breakwhen`, `breakafter` | [page breaks](layout.html#page-break-controls) |
| `elements` | the list of elements |

## An element

Every element has `id`, `type` (`text`, `line`, `shape`, `image`, `barcode`, `chart`, `crosstab`, `subreport`), `x`, `y`, `w`, `h`, and the properties of its type ([Elements](elements.html)). Unknown or missing properties take their defaults.

## An example

The employees sample, folded:

{{source:samples/employees.rrpt}}

## Building a template in code

`ReportTemplate` is the class that the designer edits. A template that needs a lot of similar elements is easier to write as a program: the sample generators use `addBand`, `addElementTo`, `addGroup` and `saveFile`. Bands are kept sorted, so a band index can change when another band is added: look the band up again with `findBand(type, level)` after the bands are added.
