# Sample app : sales matrix (two heat-map cross-tabs and a donut chart)
# Run from this folder :  ring salesmatrix_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("salesmatrix.rrpt")
	oReport.setData("sales", sampleSales(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("salesmatrix.pdf")
		see "salesmatrix.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
