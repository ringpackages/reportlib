---
title: Conditional formatting, rich text, rotation
lead: Change how an element looks from its data, mix fonts inside one text, and turn any element.
---

## Conditional formatting

Each element can have `rules`. The first rule whose condition is true formats the element. In the designer select an element and use **Report > Conditional Formatting...** or right click > **Conditional formatting...**.

* **condition**: any expression, for example `salary >= 5000`, `status = 'Late'`, `#row % 2 = 0` (zebra rows)
* **style**: `property=value` pairs separated by `;`. Any element property works: `color=#c62828; bold=1; fill=#ffebee; text=LATE {name}`

In the file:

```ring
:rules = [ [ :when = "salary < 3000", :set = "color=#b71c1c; fill=#ffebee" ] ]
```

In code (see `samples/UsingReportLib/make_more.ring`), a rule is a pair `when`, `set`:

{{file:samples/UsingReportLib/make_more.ring}}

The gradebook colors scores under 50 red and 90 or more green, and the inventory report puts out-of-stock rows on red:

![The inventory sample: rules on low stock](img/shots/sample-stock_report.png "samples/UsingReportLib/stock_report.ring")

## Rich text

Turn on **Rich text** on a text element to mix fonts inside one element. The text is a small HTML subset:

| Markup | Effect |
|---|---|
| `<b>..</b>`, `<i>..</i>`, `<u>..</u>` | bold, italic, underline |
| `<font color="#c62828" size="14" face="Georgia">..</font>` | color, size (points), font name |
| `<big>..</big>`, `<small>..</small>` | 2 points bigger or smaller |
| `<br>` | a new line |
| `&lt;` `&gt;` `&amp;` | a literal `<`, `>` or `&` |

Fields and expressions work as usual: `Name: <b>{name}</b> - <font color="#c62828">{qty}</font>`. Their values are escaped, so a name like `Ann <Admin>` prints as it is. Word wrap, alignment, padding, borders, fill, rotation and `grow` apply to the whole element; the line height follows the biggest font of each line.

In the designer, the content editor of a rich text element has buttons that wrap the selected text in tags. HTML export keeps the formatting as spans; CSV export gives the plain text.

![The certificate sample uses rich text, a rotated seal and a QR code](img/shots/sample-certificate_report.png "samples/UsingReportLib/certificate_report.ring")

## Rotation

`rotate` (degrees, clockwise) works on every element: text, line, shape, image, barcode, QR code and chart.

* 90 and 270 degrees give vertical labels: the text wraps along the element height.
* Other angles turn the whole element around its center; the fill, border and clipping rotate with it (stamps, watermarks, corner ribbons, tilted photos).
* In the designer drag the round handle above the selected element ([The designer](designer.html#the-rotate-handle)), or type the angle in the `rotate` property.

## Fills, shapes and images

| Feature | Properties |
|---|---|
| gradients | `fill` + `fill2` + `gradient` (`vertical` or `horizontal`) on text, shapes and images |
| shapes | `shape`: rect, rounded, pill, ellipse, triangle, diamond, arrow; `opacity`; `shadow`; dashed borders |
| data bars | a shape with `percent` = an expression from 0 to 100, over `trackcolor` |
| image fit and clip | `fit`: keep, stretch, center, cover; `clip`: rounded, ellipse, pill, diamond |
| conditional elements | `visible` on an element or a band (zebra rows, badges, stamps) |
