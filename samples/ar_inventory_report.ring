# Sample app (Arabic, right to left) : landscape inventory with low stock rules
# Run from this folder :  ring ar_inventory_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_inventory.rrpt")
	oReport.setData("stock", arStock(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_inventory.pdf")
		see "ar_inventory.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
