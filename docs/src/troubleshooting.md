---
title: Troubleshooting
lead: The problems that come up most, and what to check.
---

## The program

| Symptom | Cause and fix |
|---|---|
| `Error ... Wrong number of parameters` when creating a report | `new Report()` with empty parentheses calls `init` without its parameter. Write `new Report` for an empty report, or `new Report("file.rrpt")` |
| the library cannot find a file or an image | run the script from its own folder (`cd samples`), or give `setBaseDir()` the folder of the templates and images |
| a global variable is empty inside a function | Ring names are not case sensitive: `oR` and `or`, `cAll` and the keyword `call` are the same. Also, a global that you set after a function started in the file is not set: statements go first, then functions, then classes |
| a global named like an attribute of a class is not found | inside `new qApp { ... }` the name is looked up in the object first. Rename the variable |
| nothing appears after `preview()` | call `exec()` after it. A program that only exports does not need `exec()` |
| `qApp` errors, or a blank page when exporting | a `qApp` must exist before a report is drawn: `new qApp { ... }` |

## The report

| Symptom | Cause and fix |
|---|---|
| `The report file did not pass the security check` | the file has code that a report may not have (a keyword, a call, `?`, a block). Open it in a text editor and look for what is not a list, a string or a number |
| a text shows `#Error: unknown function name` | the function is not in the list of [Expressions](expressions.html#functions). The error text is printed in place of the value so the page still prints |
| a field prints as empty | the field name is not in the data. Names are not case sensitive; a name with spaces needs brackets: `{[Unit Price]}` |
| a large report is slow | a report that uses `{#pages}` or `{#sheets}` is generated in two passes. Use them only where you need the total |
| a number prints as `3137.5` | give the element a `format` such as `#,##0.00` |
| a cross-tab or sub-report is cut or moved to the next page | they are never split across pages. Make the element shorter than a page, or put it in a band of its own (`grow` makes the band as tall as the content) |
| a QR code shows a red placeholder | the data is longer than a QR code can hold. `rptLastError()` gives the reason |
| a barcode shows nothing | `ean13` needs 12 or 13 digits; check the value of `data` after its expressions are evaluated |
| an image is missing | a relative path is read from the folder of the template (or `setBaseDir`). `{field}` paths are read the same way |
| a field of a 2D list is empty | the columns were not given: `setData(name, aRows, [ "name", "city" ])`. A list of hash tables does not need them |
| the group does not start on a new page | set *Start every group on a new page* in the group dialog, or *Page break before* on the group header band |
| a cover page is counted in the page numbers | set *First page number* to 0 in the report properties ([Page numbering](expressions.html#page-numbering)) |

## The designer

| Symptom | Cause and fix |
|---|---|
| double click on a field adds the element to the wrong band | the element goes to the active band. Click the label of the band first |
| the preview is empty | the designer has no rows. Use **File > Load Sample Data** with a Ring list file of rows (`aSampleData = [ :dataset = [ rows ] ]`, or JSON), or run the report from your program. **View > Sample Data** shows the rows that the designer has |
| a text is cut | set `grow` on it, or make the element taller, and check `wrap` |
| an element cannot be selected | it may be behind another one: use **Arrange > Bring to Front**, or select it in the **Report Structure** tree |

## CSV and HTML

| Symptom | Cause and fix |
|---|---|
| Excel shows `Ã©` instead of accents | set the option `csvbom` to 1 |
| Excel puts everything in one column | set `csvseparator` to `;` (the list separator of your language) |
| the HTML file is large | the images are embedded. Lower `htmldpi` or set `htmlembed` to 0 |
