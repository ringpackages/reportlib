# Sample app : certificates (one landscape page per record, rich text, rotated seal, QR code)
# Run from this folder :  ring certificate_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("certificate.rrpt")
	oReport.setData("awards", sampleAwards(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("certificate.pdf")
		see "certificate.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
