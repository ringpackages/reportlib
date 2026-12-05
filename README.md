# Ring Report Designer

A visual report designer and report engine for the [Ring](https://ring-lang.github.io) language, built with RingQt.

* **Designer** - band based visual editor (`reportdesigner.ring`)
* **Engine** - `reportlib/`, a library any Ring app can use to preview, print or export reports
* **Data** - plain Ring lists: 2D lists, lists of hash tables (lists of `[key,value]` pairs), nested lists for master/detail

## Run the designer

```
cd reportdesigner
ring reportdesigner.ring [report.rrpt]
```

Design reports with bands (report header, page header, column header, group header/footer, detail, child detail, report footer, page footer), text/line/rectangle/ellipse/image/barcode elements, undo/redo, grid snapping, alignment tools, a property grid, a fields tree and a structure tree. Use *Report > Data Sets and Parameters* to declare the data sets (fields appear in the Data panel), *File > Load Sample Data* to preview with JSON data, and **F5** to preview.

## Use a report from a Ring app

```ring
load "guilib.ring"
load "reportdesigner/reportlib/reportlib.ring"

aRows = [ ["Ali", "Cairo", 1500], ["Mona", "Giza", 2100] ]        # 2D list
# or list of hash tables : [ [ [:name,"Ali"], [:city,"Cairo"], [:salary,1500] ], ... ]

new qApp {
    oReport = new Report("employees.rrpt")
    oReport.setData("employees", aRows, ["name","city","salary"])   # columns only needed for 2D lists
    oReport.setParam("company", "Ring Systems")
    oReport.preview()          # preview window: print, PDF, images
    # oReport.printReport()    # print dialog
    # oReport.printDirect()    # default printer
    # oReport.exportPDF("out.pdf")
    # oReport.exportImages("page", 100)
}
```

Other methods: `setRecord(name, hash)`, `loadFromString(json)`, `setTemplate(list)`, `setBaseDir(dir)`, `generate()` (returns page count), `pageCount()`, `drawPage(painter, n)`.

Nested lists work as child data sets: a detail band with `source` set to the field holding the list (see `samples/orders.rrpt`).

## Expression language

Text elements contain `{expressions}` (`{{` / `}}` give literal braces). No `eval` is used; expressions are parsed by the library.

| Item | Examples |
|---|---|
| Fields | `{name}`, `{[Unit Price]}`, `{master.id}`, `{orders.number}` |
| Parameters | `{@company}` |
| System | `{#page}` `{#pages}` `{#row}` `{#grouprow}` `{#recordcount}` `{#date}` `{#time}` `{#now}` `{#title}` |
| Operators | `+ - * / % ^ & = <> < > <= >= and or not` |
| Aggregates | `sum(x) count() avg(x) min(x) max(x) first(x) last(x)`, optional scope: `sum(x,"report")`, `"page"`, `"group"`, `"group2"` |
| Functions | `iif(c,a,b) format(v,pattern) upper lower left right mid round` and date functions |

Formats: numbers `#,##0.00`, `0%`; dates `dd/MM/yyyy`, `dd MMM yyyy`. `{#pages}` triggers a two pass generation.

## File format

`.rrpt` is JSON (sizes in mm): `title`, `dataset`, `filter`, `sort`, `page`, `datasets`, `params`, `groups`, `bands[]` (each with `elements[]`). See `samples/*.rrpt`.

## Layout

```
reportlib/   engine (template, expression, generator, renderer, preview, Report API)
designer/    designer UI layers
samples/     templates + sample apps (employees: 2D list + groups, orders: hash lists + master/detail)
tests/       test_engine.ring, test_designer.ring, test_preview.ring (run from tests/)
```

Run scripts from their own folder. Regenerate the sample templates with `ring make_templates.ring` in `samples/`.
