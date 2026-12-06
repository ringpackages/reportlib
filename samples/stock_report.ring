# Sample app : inventory report (cover page, low-stock rules, showdetail parameter, cross-tab)
# Run from this folder :  ring stock_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("stock.rrpt")
	oReport.setData("stock", sampleStock(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("stock.pdf")
		see "stock.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
