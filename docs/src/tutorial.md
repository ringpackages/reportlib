---
title: Your first report
lead: Build a salary report with groups, a subtotal and page numbers, in the designer and then in code.
---

The report lists people grouped by city. It has a title, column captions, a group header and a subtotal for each city, a grand total and page numbers.

![The report that you build](img/shots/tutorial-build.png "the result of docs/examples/build_template.ring")

## In the designer

1. Start the designer: `ring reportdesigner.ring`. The new report has a report header, page header, column header, detail and page footer.
2. **Report > Data Sets and Parameters...**: add a data set `staff` with the fields `name`, `city` and `salary`. In **Report > Report Properties** (or the Properties panel with nothing selected) set *Main data set* to `staff`.
3. **Report > Groups...**: add a group with the expression `city`. The designer adds a Group Header 1 and a Group Footer 1 band.
4. In the **Data** panel double click `name`, then `salary`: each adds a text element to the active band. Click the Detail band label first so that they go there. Move them side by side, align `salary` to the right and give it the format `#,##0.00`.
5. Put `{city}` in the group header. In the group footer put `{count()} people` and `{sum(salary)}`.
6. In the report footer put `{sum(salary)}` for the grand total. The page footer already has `Page {#page} of {#pages}`.
7. **Conditional formatting**: select the salary element, **Report > Conditional Formatting...**, and add the rule `salary >= 5000` with the style `color=#1b5e20; bold=1`.
8. Press **F5**. The preview window shows the pages; **File > Load Sample Data** gives the designer rows to show (a Ring list file, see [Data](data.html)).

> [!TIP] **Report > Quick Report...** does steps 4 and the column header for you: it lays out a table from the fields of a data set. Then add the group.

## In code

The same report as a program. The designer and the engine share the template structure, so a template that you build with `ReportTemplate` is the same thing as one that you saved from the designer:

{{file:docs/examples/build_template.ring}}

{{output:docs/examples/build_template.ring}}

Points to notice:

* All the bands are added first, then looked up with `findBand`: bands are kept in order, so an index that you kept before adding another band can point to a different band.
* `addGroup` adds the group and its two bands.
* A conditional rule is a list of `when` and `set` pairs.
* `new Report` is created empty and gets the template with `setTemplate(oTpl.aData)`. You can save the template instead with `oTpl.saveFile("salaries.rrpt")` and load it with `new Report("salaries.rrpt")`.

## Next

| To add | Read |
|---|---|
| a chart, a QR code, an image | [Elements](elements.html) |
| a different number or date format | [Expressions](expressions.html) |
| one group per page, a cover page | [Bands, groups and pages](layout.html) |
| a PDF or an HTML file | [Preview, print and export](export.html) |
