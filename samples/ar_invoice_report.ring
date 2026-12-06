# Sample app (Arabic, right to left) : invoice with Arabic-Indic digits and a QR code
# Run from this folder :  ring ar_invoice_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_invoice.rrpt")
	oReport.setData("items", arInvoiceItems(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_invoice.pdf")
		see "ar_invoice.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
