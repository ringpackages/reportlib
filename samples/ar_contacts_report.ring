# Sample app (Arabic, right to left) : contact cards with Latin phone and e-mail
# Run from this folder :  ring ar_contacts_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_contacts.rrpt")
	oReport.setData("contacts", arContacts(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_contacts.pdf")
		see "ar_contacts.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
