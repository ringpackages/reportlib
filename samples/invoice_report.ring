# Sample app : branded invoice (banner, logo, cards, barcode, PAID stamp)
# Run from this folder :  ring invoice_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("invoice.rrpt")
	oReport.setData("items", sampleInvoiceItems(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("invoice.pdf")
		see "invoice.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
