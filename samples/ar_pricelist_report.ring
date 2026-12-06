# Sample app (Arabic, right to left) : bilingual price list with images
# Run from this folder :  ring ar_pricelist_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_pricelist.rrpt")
	oReport.setData("products", arProducts(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_pricelist.pdf")
		see "ar_pricelist.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
