---
title: Expressions
lead: What goes between braces in a text element, in a filter, in a rule or in a property.
---

Text elements contain `{expressions}`; `{{` and `}}` print literal braces. The expressions are parsed by the library (no `eval` is used), so a template from an untrusted file cannot run Ring code.

| Item | Examples |
|---|---|
| Fields | `{name}`, `{[Unit Price]}`, `{master.id}`, `{orders.number}` |
| Parameters | `{@company}` |
| System variables | `{#page}` `{#pages}` `{#sheet}` `{#sheets}` `{#row}` `{#grouprow}` `{#recordcount}` `{#date}` `{#time}` `{#now}` `{#title}` |
| Operators | `+ - * / % ^ & = != < > <= >= and or not` |
| Aggregates | `sum(x)` `count()` `avg(x)` `min(x)` `max(x)` `first(x)` `last(x)` |
| Functions | `iif(c,a,b)` `format(v,pattern)` `upper` `lower` `left` `right` `mid` `round`, date functions, `roman` `romanlower` `alpha` |

`&` joins text, `iif` is the conditional: `{iif(qty < minqty, 'LOW', 'ok')}`.

## Aggregates and their scope

An aggregate in a group band is computed for that group, in a report footer for all the rows, and in a page band for the page. The scope can be given: `sum(x,"report")`, `"page"`, `"group"`, `"group2"` (the second group level).

```
{sum(qty * price)}              the total of the band's scope
{sum(sales,"report")}           the total of the whole report, in any band
{round(avg(math + science), 1)} an average
{count()}                       the number of records
```

## Functions

Names are not case sensitive. A call with an unknown name prints `#Error: unknown function name` in place of the value.

| Group | Functions |
|---|---|
| Text | `upper(s)` `lower(s)` `trim(s)` `len(s)` `str(v)` `left(s,n)` `right(s,n)` `mid(s,start[,count])` `replace(s,old,new)` `contains(s,part)` `repeat(s,n)` `space(n)` `chr(code)` `padleft(s,n[,pad])` `padright(s,n[,pad])` `concat(a,b,...)` |
| Numbers | `val(s)` `round(x[,decimals])` `int(x)` `floor(x)` `ceil(x)` `abs(x)` `sqrt(x)` `pow(x,y)` `min(a,b,...)` `max(a,b,...)` |
| Tests | `iif(cond,a,b)` `isnull(v)` `isempty(v)` `coalesce(a,b,...)` (the first value that is not empty) `nz(v[,default])` (0 or the default for an empty value) |
| Formats | `format(v,pattern)` |
| Dates | `date()` `time()` `now()` `year(d)` `month(d)` `day(d)` `adddays(d,n)` `dayname(d)` `monthname(n)` |
| Page numbers | `roman(n)` `romanlower(n)` `alpha(n)` |
| Aggregates | `sum(x)` `count()` `avg(x)` `min(x)` `max(x)` `first(x)` `last(x)`, with an optional scope as the last argument |

`min` and `max` with one argument are aggregates over the rows of the scope; with two or more arguments they compare values of the current row.

```
{iif(qty < minqty, 'LOW', 'ok')}            a conditional text
{upper(left(name, 1)) & mid(name, 2)}       the first letter in capitals
{format(sum(sales), '$ #,##0')}             a formatted total
{coalesce(nickname, name)}                  the nickname or else the name
{monthname(month(d))} {year(d)}               December 2026 (d is a date field)
```

## Formats

The `format` property of a text element (or `format(v,pattern)`) formats numbers and dates:

| Pattern | Result |
|---|---|
| `#,##0.00` | `3,137.50` |
| `$ #,##0` | `$ 345,490` |
| `0%` | `45%` |
| `dd/MM/yyyy`, `dd MMM yyyy` | `06/12/2026`, `06 Dec 2026` |

## System variables

| Variable | Value |
|---|---|
| `#page`, `#pages` | the displayed page number and the total ([Page numbering](#page-numbering)) |
| `#sheet`, `#sheets` | the physical page and the number of sheets; never restarted |
| `#row` | the number of the current record in the report |
| `#grouprow` | the number of the record inside its group (zebra rows: `#grouprow % 2 = 0`) |
| `#recordcount` | the number of records |
| `#date`, `#time`, `#now` | the current date, time, or both |
| `#title` | the title of the report |

`{#pages}` and `{#sheets}` need the total, so the generator runs two passes when a template uses them.

## Page numbering

* `{#page}` and `{#pages}`: the displayed number and the total. **Report Properties > First page number** sets where numbering starts (default 1); the total follows it (a start of 5 with 3 pages shows 5..7).
* **Restart page numbers** (the group dialog): every group starts on a new page and numbers from the start again, so `Page {#page} of {#pages}` counts inside the group.
* `{#sheet}` and `{#sheets}` count the physical pages and never restart.
* Number styles: `{roman(#page)}` (IV), `{romanlower(#page)}` (iv), `{alpha(#page)}` (D). Example: `Page {#page} of {#pages}  -  {roman(#sheet)}`.
* To hide a page header on the first page, give the band or the element the `visible` expression `#page > 1`.

> [!TIP] A cover page that should not be counted: put it in a report header with **Page break after**, and set **First page number** to 0.
