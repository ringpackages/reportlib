---
title: Arabic and right-to-left reports
lead: Reports in Arabic (or Hebrew, Persian, Urdu): the text direction, the mirrored layout, Arabic digits and month names.
---

The designer and the library print Arabic as it must be: the letters are joined (shaped) and the words follow the right-to-left order, because the text is drawn by Qt, which knows the Unicode rules. A report only needs three things:

* a font that has the Arabic letters (`Tahoma`, `Arial`, `Segoe UI`, `Times New Roman`...);
* the **right-to-left** setting, so that the text keeps its order when Arabic words, numbers and Latin words are mixed;
* a **mirrored layout**: in an Arabic table the first column is on the right.

The samples of this page are complete reports. Run them from the `samples/UsingReportLib` folder, for example `ring ar_invoice_report.ring`.

{{gallery:arabic}}

## Fonts and files

The text is UTF-8: save your `.ring` programs and `.rrpt` files as UTF-8 (the designer and the library do), then write the Arabic text in strings, in element texts and in data like any other text.

```ring
aReport = [
	:title = "قائمة الموظفين",
	...
```

Choose the font of each text element (`fontname`). The default font is `Arial`, which has the Arabic letters on Windows and macOS. If the font has no Arabic letters, Qt takes them from another font of the system, so the letters still appear, but a font made for Arabic looks better. The samples use `Tahoma`.

## Text direction

There are two settings:

| Setting | Where | Meaning |
|---|---|---|
| **Right to left report** (`page.rtl`) | **Report Properties** in the designer, or `:rtl = 1` in `:page` | every text element, every cross-tab and every rich text is right to left |
| **Text direction** (`rtl`) | the **Layout** group of a text element | `"rtl"` or `"ltr"` for this element; empty follows the report |

The direction decides how a line that mixes Arabic, numbers and Latin words is arranged, and where a final dot or a colon goes. For `المجموع : 1,500 ريال` it gives the same order as in a word processor. It does not change the alignment: `align` is still `left`, `center` or `right` as written.

The line is drawn in pieces (runs): the Arabic words, the numbers and Latin words, and the spaces and punctuation between them (`:` `-` `(` `)`). Each piece is drawn on its own, in the order of the Unicode bidirectional algorithm. This keeps the space after a colon, the dash of `قائمة - List` and the brackets around a number in the right place in the preview window, in the printer and in the PDF, where the text engine alone can move them to the wrong end of the line.

Use `"ltr"` for the elements that hold only Latin text, such as an e-mail address, a phone number with a `+`, a code or an English name; with the direction of the report they would be arranged in the wrong order.

```
rtl = "ltr"      {email}   ahmad@example.com
rtl = "ltr"      {phone}   +20 100 123 4567
```

## The mirrored layout

In a right-to-left report the first column is on the right, the title is at the right, and text starts at the right edge. The easiest way is to design the report as usual, left to right, and then use **Report > Mirror Layout (right to left)**:

* every element moves to the opposite side of the page (`x` becomes the page width minus `x` minus `w`);
* `left` alignment becomes `right` and the reverse, and `L` and `R` in the borders are exchanged;
* the left and right margins are exchanged;
* the report is marked right to left (`page.rtl`).

It is one action for undo, and a second **Mirror Layout** restores the design. The same thing in code is `oTpl.mirrorLayout()` on a `ReportTemplate`, which is how the samples are made (`samples/UsingReportLib/make_arabic.ring`): every template is written in the natural way, the first column at the left and `align = "left"` for "start of the text", and ends with:

```ring
oTpl.mirrorLayout()
oTpl.saveFile("ar_employees.rrpt")
```

> [!TIP] After the mirror, you can still change a single element: drag it, or set its `align`. A numeric column written with `align = "right"` becomes left aligned in the mirrored report; change it back if you prefer the numbers at the right of their column.

**Cross-tabs** are mirrored by the report setting: the label column is at the right and the columns follow from right to left. **Charts** keep their own layout; their texts are drawn with the Arabic shaping.

## An Arabic report in the code

A report written as a Ring list needs no file and no designer ([The Report class](api.html)). For a right-to-left report the list has `:rtl = 1` in the page and the coordinates are already mirrored: the first column has the largest `x`.

{{file:samples/UsingReportLib/ar_inline_report.ring}}

![An Arabic report written in the program](img/shots/arabic-ar_inline_report.png "samples/UsingReportLib/ar_inline_report.ring")

## Arabic digits, month and day names

The numbers are printed with the digits `0-9` by default, which is what most Arabic countries use in business reports. For the Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) use `arabicdigits`:

| Expression | Result |
|---|---|
| `{arabicdigits(qty)}` | `٣` |
| `{arabicdigits(format(total, '#,##0.00'))}` | `٧٬٤٧٨٫٠٠` (the thousands and the decimal separators are changed too) |
| `{arabicdigits(#page)}` | the page number |

`monthname` and `dayname` take the language as an optional second argument:

| Expression | Result |
|---|---|
| `{monthname(month(d), "ar")}` | `مارس` |
| `{dayname(d, "ar")}` | `الخميس` |

The date and number patterns of `format` (`dd/MM/yyyy`, `#,##0.00`) keep their letters and give Western digits; combine them with `arabicdigits` when you want the other digits.

## Mixed text, wrapping and rich text

* A text wraps at the spaces and its lines follow the direction of the element. The width of a line is measured with the shaped text, so Arabic words are never cut in the middle of a letter.
* The rich text (`<b>`, `<i>`, `<font color=...>`) of a right-to-left element is placed from the right: the pieces follow each other from right to left.
* Numbers inside Arabic text stay left to right, as in any Arabic text (`الدفع خلال 30 يوماً`).
* Hidden duplicates, conditional formatting, groups, page numbering, sub-reports, images, QR codes and barcodes work as in any report.
* The PDF has the same text as the preview. **HTML** export writes `direction:rtl` for the right-to-left elements and the cross-tabs. **CSV** keeps the texts of a row from left to right as they are printed; for a mirrored report the first CSV column is therefore the last printed column.

## String functions

Ring strings are bytes, and an Arabic letter takes two bytes in UTF-8. The functions that count characters (`len`, `left`, `right`, `substr` with a position, `padleft`) count bytes, so do not use them to cut Arabic text; use `upper`, `lower`, `trim`, `substr(s, old, new)` (replace), `&` and `+`, which work on whole text. If a column needs a limit, give the element a width and let it wrap or clip.

## The samples

| Sample | Shows |
|---|---|
| `ar_employees_report.ring` | groups, zebra rows, group totals, conditional colors |
| `ar_invoice_report.ring` | cards, items table, Arabic digits in the amounts, a QR code, rich text |
| `ar_students_report.ring` | groups with their own page numbers, color rules, progress bars |
| `ar_inventory_report.ring` | landscape, summary tiles, low stock rules, a status text from `iif` |
| `ar_sales_report.ring` | mirrored heat-map cross-tabs and a donut chart |
| `ar_certificate_report.ring` | a landscape page for each record, rich text, a rotated seal |
| `ar_pricelist_report.ring` | Arabic and English names in one table, images |
| `ar_contacts_report.ring` | cards with avatars, Latin phones and e-mails inside an Arabic report |
| `ar_inline_report.ring` | an Arabic report written as a Ring list in the program |

`make_arabic.ring` builds the eight templates, `sampledata_ar.ring` has their data.
