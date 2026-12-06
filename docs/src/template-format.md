---
title: The .rrpt file
lead: A report template is a Ring list in a text file, like the forms of the Ring Form Designer; sizes are in millimeters.
---

The designer saves it and `Report` reads it. You can also write it by hand or build it in code (see `samples/UsingReportLib/make_more.ring`).

## The format

The file is Ring code that sets one list, `aReport`. Pairs are written as `:key = value`, lists as `[ ... ]`:

```ring
# Ring Report Designer File
aReport = [
	:version = 1,
	:title = "Employees by City",
	:page = [
		:size = "A4",
		:orientation = "portrait",
		:ml = 15
	],
	:datasets = [
		[
			:name = "employees",
			:fields = [ "name", "department", "city" ]
		]
	]
]
# End of Ring Report Designer File
```

* A string has no escape characters in Ring. The writer picks the quote that is not in the text (`"`, `'` or a backtick) and joins pieces with `+` when a text has all three. New lines and tabs are written as they are.
* A key that is a Ring keyword (`:if`, `:for`, `:load` ...) is written as a string pair, `[ "if", 1 ]`: the same list, and the security check accepts it.
* Files that are JSON (`{ ... }`) of the older versions are still read. Saving writes the Ring list.

### Reading is checked

A report file is code, so it is checked before it is run, the way the Ring Form Designer checks its form files: `checkRingCode` of the `tokenslib` library reads the tokens of the text and refuses it when it has a keyword (`load`, `new`, `see`, `for` ...) or one of the operators `? ( ) { } .`. What is left is literals, names, lists, `=`, `+` and `,`: a file cannot call a function, load a library or open a window. A file that does not pass is not loaded and `rptLastError()` says so.

```ring
oReport = new Report
if not oReport.loadFromString(cText) { ? oReport.lastError() }
```

Convert old JSON files with `samples/UsingReportLib/convert_rrpt.ring`:

```
cd samples
ring convert_rrpt.ring old1.rrpt old2.rrpt
```

## The top level

| Key | Meaning |
|---|---|
| `version` | the format version, `1` |
| `title` | the title of the report (`{#title}`) |
| `dataset` | the name of the main data set |
| `filter`, `sort` | expressions for the main data set |
| `sampledata` | a Ring list file (or JSON) with rows, used only by the designer preview |
| `page` | `size`, `orientation`, `width`, `height`, margins `ml mt mr mb`, `startpage`, `rtl` (1 for a right-to-left report) |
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

{{source:samples/UsingReportLib/employees.rrpt}}

## Building a template in code

`ReportTemplate` is the class that the designer edits. A template that needs a lot of similar elements is easier to write as a program: the sample generators use `addBand`, `addElementTo`, `addGroup` and `saveFile`. Bands are kept sorted, so a band index can change when another band is added: look the band up again with `findBand(type, level)` after the bands are added.
