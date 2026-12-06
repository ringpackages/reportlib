# Sample app (Arabic, right to left) : cross-tabs and a chart, mirrored
# Run from this folder :  ring ar_sales_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_sales.rrpt")
	oReport.setData("sales", arSales(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_sales.pdf")
		see "ar_sales.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
