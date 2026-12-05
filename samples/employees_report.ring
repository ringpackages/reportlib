# Sample app : a report fed by a 2D Ring list
# Run from this folder :  ring employees_report.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

aCities = [ "Cairo", "Alexandria", "Giza", "Luxor" ]
aDepts  = [ "Sales", "Support", "Development", "Finance" ]
aRows = []
for i = 1 to 45 {
	aRows + [ "Employee " + i, aDepts[i % 4 + 1], 22 + (i * 7) % 30, 3000 + (i * 137) % 4000 + 0.5, aCities[i % 4 + 1] ]
}

new qApp {
	oReport = new Report("employees.rrpt")
	oReport.setData("employees", aRows, [ "name", "department", "age", "salary", "city" ])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("employees.pdf")
		see "employees.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
