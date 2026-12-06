# Sample app (Arabic, right to left) : certificate, a page for each record
# Run from this folder :  ring ar_certificate_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_certificate.rrpt")
	oReport.setData("awards", arAwards(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_certificate.pdf")
		see "ar_certificate.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
