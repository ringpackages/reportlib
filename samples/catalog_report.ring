# Sample app : landscape product catalog (KPI tiles, images, data bars, groups)
# Run from this folder :  ring catalog_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("catalog.rrpt")
	oReport.setData("products", sampleProducts(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("catalog.pdf")
		see "catalog.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
