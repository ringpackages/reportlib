# A report from a 2D Ring list: the pages, the CSV and the PDF are made without a window
load "guilib.ring"
load "../../reportlib/reportlib.ring"

aCities = [ "Cairo", "Alexandria", "Giza", "Luxor" ]
aDepts  = [ "Sales", "Support", "Development", "Finance" ]
aRows = []
for i = 1 to 45 {
	aRows + [ "Employee " + i, aDepts[i % 4 + 1], 22 + (i * 7) % 30, 3000 + (i * 137) % 4000 + 0.5, aCities[i % 4 + 1] ]
}

new qApp {
	oReport = new Report("../../samples/employees.rrpt")
	oReport.setData("employees", aRows, [ "name", "department", "age", "salary", "city" ])
	? "pages : " + oReport.generate()
	oReport.exportCSV("list_report.csv")
	? "csv   : " + len(read("list_report.csv")) + " bytes"
	oReport.exportPDF("list_report.pdf")
	? "pdf   : " + fexists("list_report.pdf")
	remove("list_report.csv")
	remove("list_report.pdf")
}
