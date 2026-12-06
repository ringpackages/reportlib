# Sample app : staff cards (circular avatars, badges, salary bars)
# Run from this folder :  ring directory_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("directory.rrpt")
	oReport.setData("staff", sampleStaff(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("directory.pdf")
		see "directory.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
