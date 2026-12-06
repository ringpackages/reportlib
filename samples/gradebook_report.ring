# Sample app : gradebook (groups with own page numbers, conditional colors, progress bars)
# Run from this folder :  ring gradebook_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("gradebook.rrpt")
	oReport.setData("grades", sampleGrades(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("gradebook.pdf")
		see "gradebook.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
