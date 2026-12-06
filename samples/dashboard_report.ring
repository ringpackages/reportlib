# Sample app : dashboard (KPI tiles and six chart types)
# Run from this folder :  ring dashboard_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("dashboard.rrpt")
	oReport.setData("sales", sampleSales(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("dashboard.pdf")
		see "dashboard.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
