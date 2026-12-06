---
title: Designer tutorial
lead: Build a product list step by step with the mouse: a title, column captions and one line of fields for each product.
---

In this tutorial you build a small report without writing code. When it is finished it looks like this in the preview window:

![The finished report in the preview window](img/shots/dtut-11-preview.png "the report of this tutorial: docs/examples/product_list.rrpt")

The report has a **title**, a row of **column captions**, and a **detail line** that is printed once for each product, with the fields `name`, `category`, `price` and `qty`. The finished report and its sample data are in `docs/examples/product_list.rrpt` and `docs/examples/products_data.ring`; open the report in the designer (**File > Open**) if you want to look at the result first.

> [!TIP] The bands of a report are the key idea: a band is a horizontal strip, and everything inside a band is printed with it. The **Report Header** is printed once at the start, the **Column Header** at the top of each page, the **Detail** band once for each row of data, and the **Page Footer** at the bottom of each page.

## Step 1: start with a new report

Start the designer with RingPM (see [Getting started](getting-started.html) to install the package):

```
ringpm run reportlib
```

The designer opens with an empty report. (From the Ring folder, `cd tools/reportdesigner` and `ring reportdesigner.ring` does the same.)

A new report already has five bands: Report Header (with a title text), Page Header, Column Header, Detail and Page Footer (with the date and `Page {#page} of {#pages}`). The coloured labels on the left of the canvas name the bands. The Properties panel shows the properties of the report, because nothing is selected.

![A new report](img/shots/dtut-1-new.png)

## Step 2: tell the designer about your data

The designer needs to know the names of the fields, so that it can show them in the **Data** panel and check your expressions. Choose **Report > Data Sets and Parameters...**, press **Add data set** and fill in one row:

* **Data set name**: `products`
* **Fields**: `name, category, price, qty`

![The Data Sets and Parameters dialog](img/shots/dtut-2-dataset-dialog.png)

Press **OK**. The Data panel on the left now lists the fields of the data set. Your program passes the real rows later, with `Report.setData()`; the field names here must match the names of the columns.

![The Data panel shows the fields](img/shots/dtut-3-dataset-added.png)

## Step 3: choose the main data set

Click an empty place outside the bands (or choose **Report > Report Properties**) so that the Properties panel shows the report. Set **Title** to `Product List` and **Main data set** to `products`. The Detail band is repeated once for each row of the main data set. The Data panel marks it with `(main data set)`.

![The main data set](img/shots/dtut-4-main-dataset.png)

## Step 4: change the title

Click the text `Report Title` in the Report Header band. Handles appear around it, and the Properties panel shows the properties of this element. Change **Text** to `Product List` and **Color** to a dark blue (double click the color value to pick one). You can also double click the element on the canvas to edit its text.

![The title](img/shots/dtut-5-title.png)

## Step 5: add the column captions

Click the **Column Header** label so that this band becomes the active band. Then add a text element for each column: select the **Text** tool and drag a rectangle inside the band, or use **Data panel > double click a field** and then change its text. For each caption set:

| Text | Left | Width | Align |
|---|---|---|---|
| `Product` | 0 | 75 | left |
| `Category` | 77 | 45 | left |
| `Price` | 124 | 28 | right |
| `Qty` | 154 | the rest | right |

Make the captions **bold**, give them a light **Fill** color such as `#e3eaf2`, and set **Borders** to `B` (a line under each caption).

![The column captions](img/shots/dtut-6-captions.png)

> [!TIP] Select several elements with Shift+click and use the **Arrange** menu to align them, give them the same size or distribute them evenly. The arrow keys move the selection by one grid step; Shift + arrows by five.

## Step 6: add the fields to the Detail band

Click the **Detail** label to make it the active band. An orange label shows the active band.

![The Detail band is active](img/shots/dtut-7-detail-band.png)

In the **Data** panel, **double click** `name`, then `category`, `price` and `qty`. Each double click adds a text element with the expression of the field (`{name}`, `{category}`...) to the active band. Set the same **Left** and **Width** as the captions, so that each column lines up under its caption.

![The fields in the Detail band](img/shots/dtut-8-fields.png)

An expression between braces is replaced by the value of the field for each row. Besides fields you can use parameters (`{@title}`), system variables (`{#page}`) and functions (`{sum(price)}`): see [Expressions](expressions.html).

## Step 7: align and format the numbers

Select the `{price}` element and set **Align** to `right` and **Format** to `#,##0.00`, so that every price shows two decimals with a thousands separator. Select `{qty}` and set **Align** to `right`.

![Align and format the price](img/shots/dtut-9-format.png)

## Step 8: see the real result

Press **F5** (or the **Preview** button). The designer needs rows to show: **File > Load Sample Data** loads a file with the rows. The file is a Ring list: the name of each data set and its rows, with the values in the order of the fields:

```ring
aSampleData = [
	:products = [
		[ "Espresso Machine", "Kitchen", 249.00, 12 ],
		[ "Coffee Grinder", "Kitchen", 59.90, 40 ]
	]
]
```

The designer reads the file as data: it is checked like a report file, so it can hold only values (no calls, no `load`). A row can also be a list of `:field = value` pairs, and a file that is JSON works too. Because it is a normal Ring file, your program can `load` it and pass the same rows to `setData`.

Without a file the designer generates rows from the field names. The report remembers the sample data file, so the next time you open it the preview has data. Save the report with **File > Save** (`Ctrl+S`).

![The report is saved and the sample data is loaded](img/shots/dtut-10-saved.png)

The preview window shows the finished report:

![The preview](img/shots/dtut-11-preview.png)

From the preview you can print, export a PDF, HTML, CSV or page images.

> [!TIP] **View > Sample Data** shows the rows that the preview uses, as a table with the field names as headers, and as a Ring list that you can copy into your code. It says whether the rows were loaded from your file or generated from the field names. Use it when the preview shows the wrong columns: a row is matched to the fields by position.

![The Sample Data window](img/shots/dtut-12-sampledata.png)

## Use the report in a program

The `.rrpt` file that you saved is what your program loads. Pass the real rows with `setData`, then preview or export:

```ring
load "guilib.ring"
load "reportlib.ring"

new qApp {
	oReport = new Report("product_list.rrpt")
	oReport.setData("products", [
		[ "Espresso Machine", "Kitchen", 249.00, 12 ],
		[ "Desk Lamp", "Office", 27.00, 58 ]
	], [ "name", "category", "price", "qty" ])
	oReport.exportPDF("product_list.pdf")
	oReport.preview()
	exec()
}
```

## Where to go next

| To add | Read |
|---|---|
| a group per category with a subtotal | [Bands, groups and pages](layout.html) and [Your first report](tutorial.html) |
| a chart, a QR code or an image | [Elements](elements.html) |
| red text for low stock | [Conditional formatting](formatting.html) |
| Arabic or right-to-left layout | [Arabic and right-to-left reports](arabic.html) |

> [!NOTE] The pictures of this chapter are made by `docs/tools/makedesignertut.ring`, which does the steps in the real designer and saves the window after each step.
