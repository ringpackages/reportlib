---
title: The designer
lead: The window, the tools, the mouse and the keyboard.
---

## The window

![The invoice sample in the designer](img/shots/designer-invoice.png "reportdesigner.ring samples/UsingReportLib/invoice.rrpt")

The designer and its preview window use the application icon `reportdesigner.png` (a report page with a selected element), which is in `tools/reportdesigner/`. `makeicon.ring` in the same folder draws it again.

| Area | What it does |
|---|---|
| **Canvas** (center) | the page with its bands, in millimeters with rulers. Each band has a coloured label on the left |
| **Toolbar** | New, Open, Save, Undo, Redo, Cut/Copy/Paste, Delete, Zoom, Preview, PDF, and the element tools: Select, Text, Line, Rectangle, Ellipse, Image, Barcode, QR Code, Chart, Cross-tab, Sub-report (the last ones are behind the » arrow when the window is narrow) |
| **Data** (left) | the data sets with their fields, the parameters, the system variables and the aggregates. Double click a field to add a text element with its expression to the active band |
| **Properties** (right, top) | the properties of the selected element, band or the report |
| **Report Structure** (right, bottom) | the tree of bands and elements: click to select |

## Drawing and editing

1. Pick a tool and drag a rectangle inside a band. The element belongs to the band where you start.
2. Drag an element to move it, drag a corner or an edge handle to resize it. Elements snap to the grid (**View > Snap to Grid**, **Grid Size**). **View > Show Grid** (or the grid button of the toolbar, which stays pressed while the grid is shown) draws the grid as dots; when the grid is finer than the screen can show, only every 2nd, 3rd... point is drawn, and snapping still uses the real grid size.
3. Double click a text element to edit its content. The editor has buttons for fields and, when **Rich text** is on, for bold, italic, color and size.
4. Drag the bottom edge of a band to change its height. Right click a band label for Band properties and Delete band.
5. The **Name** property of an element is only a label for the Report Structure: it does not have to be filled or unique, but the designer shows a message when you give an element a name that another element already has.
6. Select several elements with Shift+click or by dragging a rubber band on an empty area; the **Arrange** menu aligns, centers, makes the same size and distributes them.

### The rotate handle

Select one element: a round **rotate handle** with a stem appears above it. Drag it around the center of the element.

* angle 0 is up, positive is clockwise, in whole degrees
* it snaps to 0, 90, 180 and 270 within 3 degrees; hold **Shift** to snap to 15 degree steps
* a red outline and the live angle show while you drag; releasing stores `rotate` as one undo step
* you can also type the angle in the `rotate` property

### The context menu

Right click an element for Edit content, Conditional formatting, Cut, Copy, Paste, Duplicate, Delete, Bring to front and Send to back. Right click an empty place of a band for the Insert entries (Text, Line, Rectangle, Ellipse, Image, Barcode, QR Code, Chart, Cross-tab, Sub-report) and Paste.

## Keyboard

| Keys | Action |
|---|---|
| `Ctrl+N`, `Ctrl+O`, `Ctrl+S`, `Ctrl+Shift+S` | new, open, save, save as |
| `F5` | preview |
| `Ctrl+Z`, `Ctrl+Y` | undo, redo |
| `Ctrl+X`, `Ctrl+C`, `Ctrl+V`, `Ctrl+D` | cut, copy, paste, duplicate |
| `Ctrl+A` | select all |
| arrows, `Shift` + arrows | move the selection by a grid step, by five grid steps |
| `Esc` | back to the Select tool and clear the selection |
| `Delete` | delete the selection |
| `Ctrl++`, `Ctrl+-`, `Ctrl+0` | zoom in, out, 100% |

## Menus

| Menu | Entries |
|---|---|
| **File** | New, Open, Save, Save As, Preview, PDF, HTML and CSV export, Load Sample Data, Exit |
| **Edit** | Undo, Redo, Cut, Copy, Paste, Duplicate, Select All |
| **Arrange** | Bring to Front, Send to Back, the Align entries, Same Width/Height, Distribute |
| **Report** | Report Properties, Data Sets and Parameters, Groups, Conditional Formatting, Quick Report, Mirror Layout, Add Band, Delete Selected Band |
| **View** | zoom, Fit Width, Sample Data, Show Grid, Snap to Grid, Grid Size |

**Sample Data** (View menu) shows the rows that the preview uses, one data set at a time: a table with the field names as headers, and the same rows as a Ring list (**Copy as Ring list**). A line above says if the rows were loaded from the sample data file or generated from the field names (40 rows). The window is read only and shows the first 1000 rows.

**Quick Report** asks for a data set and builds a tabular layout from its fields: a column header and a detail row.

**Mirror Layout (right to left)** moves every element to the opposite side of the page, exchanges the left and right alignments, borders and margins, and marks the report as right to left; a second use restores the layout. It is for Arabic and Hebrew reports: see [Arabic and right-to-left reports](arabic.html).

## Screenshot of a report

For automated checks the designer can grab itself and close:

```
ring reportdesigner.ring ../../samples/UsingReportLib/dashboard.rrpt --shot out.png
```

The pictures of this documentation were made with it (`docs/tools/makeshots.ring`). To learn the designer with pictures of every step, follow the [Designer tutorial](designer-tutorial.html).
