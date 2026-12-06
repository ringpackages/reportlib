---
title: Data
lead: A report reads plain Ring lists: 2D lists, lists of hash tables, and nested lists.
---

## Giving data to a report

```ring
oReport.setData(cDataSetName, aRows, aColumns)
```

The name is the data set that the template declares (the *Main data set* of the report, or any other data set used by a chart, a cross-tab or a detail band). `aColumns` is a list of field names and is only needed for 2D lists.

### A 2D list

Each row is a list of values; the columns name them:

```ring
aRows = [ [ "Ali", "Cairo", 1500 ], [ "Mona", "Giza", 2100 ] ]
oReport.setData("employees", aRows, [ "name", "city", "salary" ])
```

### A list of hash tables

Each row is a list of `[key,value]` pairs, as Ring builds with `[ :name = "Ali" ]` or `[ :name = "Ali", :city = "Cairo" ]`. The columns are read from the keys:

{{file:docs/examples/hash_report.ring}}

### Nested lists (master/detail)

A value of a row can itself be a list of hash tables. A detail band whose `source` is the name of that field prints the inner rows for every outer row (see `samples/UsingReportLib/orders.rrpt` and `sampleOrders()` in `samples/UsingReportLib/sampledata.ring`):

```ring
aOrders = [
	[ :number = "A-100", :customer = "Delta Trading",
	  :items = [ [ :product = "Keyboard", :qty = 2, :price = 25 ],
	             [ :product = "Monitor",  :qty = 1, :price = 190 ] ] ]
]
oReport.setData("orders", aOrders, [])
```

Inside the detail band the inner fields are used directly (`{product}`); the outer ones are reached with the data set name: `{orders.number}`. The child band can have its own aggregates, for example `{sum(qty * price)}`.

## Other ways to give data

| Method | Use |
|---|---|
| `setRecord(name, hash)` | one record, for example the header of an invoice |
| `setParam(name, value)` | a parameter, read in the report as `{@name}` |
| `loadFromString(text)` | the template from the text of a report file instead of a file |
| `setTemplate(list)` | the template from a Ring list, no file needed ([A template without a file](api.html#a-template-without-a-file)) |
| `setBaseDir(dir)` | the folder that relative image and sub-report paths are resolved from |

## Data sets and parameters in the designer

**Report > Data Sets and Parameters** declares the schema that the designer shows in the Data panel: a name and the field names for each data set, and the name, default value and description for each parameter. A template stores only the schema; the rows always come from your program. For the preview in the designer, **File > Load Sample Data** takes a file with the rows: a Ring list that names each data set and gives its rows (`docs/examples/products_data.ring`), or JSON. The list is read as data and passes the same security check as a report file, so it cannot run code:

```ring
aSampleData = [
	:products = [ [ "Espresso Machine", "Kitchen", 249.00, 12 ] ],
	:staff    = [ [ :name = "Ali", :city = "Cairo" ] ]
]
```

## Filter and sort

The report properties **Filter** and **Sort by** take expressions that are evaluated for every row of the main data set. A filter such as `salary > 3000 and city = 'Cairo'` keeps the rows where it is true; the sort orders the records inside the groups (groups sort by their own expressions first).
