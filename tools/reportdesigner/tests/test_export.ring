# HTML and CSV export
# Run from this folder :  ring test_export.ring
load "guilib.ring"
load "reportlib.ring"
load "../../../samples/UsingReportLib/sampledata.ring"

nFail = 0
aCities = [ "Cairo", "Alexandria", "Giza", "Luxor" ]
aDepts  = [ "Sales", "Support", "Development", "Finance" ]
aRows = []
for i = 1 to 12 {
	aRows + [ "Employee " + i, aDepts[i % 4 + 1], 22 + (i * 7) % 30, 3000 + (i * 137) % 4000 + 0.5, aCities[i % 4 + 1] ]
}
aCols = [ "name", "department", "age", "salary", "city" ]

new qApp {
	# CSV of the employees report
	oRep = new Report("../../../samples/UsingReportLib/employees.rrpt")
	oRep.setData("employees", aRows, aCols)
	check("csv written", oRep.exportCSV("tmp_export.csv"))
	aLines = str2list(read("tmp_export.csv"))
	see "csv lines : " + len(aLines) + " first : " + aLines[1] + nl + "second : " + aLines[2] + nl
	check("csv header row", substr(aLines[1], "Name") > 0 and substr(aLines[1], "Salary") > 0)
	check("csv has a row per employee", len(aLines) >= 13)
	check("csv detail row", substr(aLines[2], "Employee") > 0)
	oRep.setOption("csvmode", "all")
	oRep.setOption("csvseparator", ";")
	oRep.setOption("csvbom", 1)
	oRep.exportCSV("tmp_export_all.csv")
	cCsvAll = read("tmp_export_all.csv")
	check("csv bom", ascii(cCsvAll[1]) = 239)
	check("csv all mode has group rows", substr(cCsvAll, "group header 1") > 0 and substr(cCsvAll, "group footer 1") > 0)
	check("csv separator", substr(cCsvAll, ";") > 0)
	check("csv quoting", rptCsvCell('a;b"c', ";") = '"a;b""c"' and rptCsvCell("plain", ";") = "plain")
	remove("tmp_export.csv")
	remove("tmp_export_all.csv")
	# HTML of the invoice (images, shapes, rotation, QR, barcode)
	oInv = new Report("../../../samples/UsingReportLib/invoice.rrpt")
	oInv.setData("items", sampleInvoiceItems(), [])
	oInv.setParam("customer", "Test Co")
	check("html written", oInv.exportHTML("tmp_invoice.html"))
	cHtml = read("tmp_invoice.html")
	see "invoice html size : " + len(cHtml) + nl
	check("html doctype and page", left(cHtml, 15) = "<!DOCTYPE html>" and substr(cHtml, 'class="page"') > 0)
	check("html texts", substr(cHtml, "INVOICE") > 0)
	check("html embedded images", substr(cHtml, "data:image/png;base64,") > 0)
	check("html rotation", substr(cHtml, "rotate(") > 0)
	check("html gradient", substr(cHtml, "linear-gradient") > 0)
	oInv.setOption("htmlembed", 0)
	oInv.exportHTML("tmp_invoice2.html")
	check("html without embedding is smaller", len(read("tmp_invoice2.html")) < len(cHtml))
	remove("tmp_invoice.html")
	remove("tmp_invoice2.html")
	# HTML of the dashboard (charts) and of a cross-tab / sub-report
	oDash = new Report("../../../samples/UsingReportLib/dashboard.rrpt")
	oDash.setData("sales", sampleSales(), [])
	check("dashboard html", oDash.exportHTML("tmp_dash.html") and substr(read("tmp_dash.html"), "<img") > 0)
	remove("tmp_dash.html")
	oSub = new Report("../../../samples/UsingReportLib/orders_sub.rrpt")
	oSub.setData("orders", sampleOrders(), [])
	check("sub-report html", oSub.exportHTML("tmp_sub.html") and substr(read("tmp_sub.html"), "Delta Trading") > 0 and substr(read("tmp_sub.html"), "Keyboard") > 0)
	remove("tmp_sub.html")
	# a report with {#pages} runs two passes : the CSV rows must not be doubled
	oTwo = new Report("../../../samples/UsingReportLib/employees.rrpt")
	oTwo.setData("employees", [ [ "A", "Sales", 30, 100, "Cairo" ], [ "B", "Sales", 31, 200, "Cairo" ] ], [ "name", "department", "age", "salary", "city" ])
	oTwo.exportCSV("tmp_two.csv")
	cTwo = read("tmp_two.csv")
	nPos = substr(cTwo, "A,Sales")
	check("csv rows once with two passes", nPos > 0 and substr(right(cTwo, len(cTwo) - nPos), "A,Sales") = 0)
	remove("tmp_two.csv")
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }
