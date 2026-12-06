# Sample app (Arabic, right to left) : employees by department, zebra rows, totals
# Run from this folder :  ring ar_employees_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_employees.rrpt")
	oReport.setData("employees", arEmployees(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_employees.pdf")
		see "ar_employees.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
