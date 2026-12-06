# Sample app (Arabic, right to left) : grades, groups, color rules and progress bars
# Run from this folder :  ring ar_students_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata_ar.ring"

new qApp {
	oReport = new Report("ar_students.rrpt")
	oReport.setData("grades", arGrades(), [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_students.pdf")
		see "ar_students.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
