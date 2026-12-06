# Advanced showcase : invoice, product catalog and staff directory
# Run from this folder :
#	ring showcase.ring [invoice | catalog | directory | dashboard | salesmatrix | gradebook | stock | certificate] [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

cWhich = "invoice"
lPDF = false
for i = 3 to len(sysargv) {
	if sysargv[i] = "--pdf" { lPDF = true else cWhich = sysargv[i] }
}

if not find([ "invoice", "catalog", "directory", "dashboard", "salesmatrix", "gradebook", "stock", "certificate" ], cWhich) {
	see "Unknown report : " + cWhich + nl + "Use : ring showcase.ring [invoice | catalog | directory | dashboard | salesmatrix | gradebook | stock | certificate] [--pdf]" + nl
	bye
}

new qApp {
	oReport = new Report(cWhich + ".rrpt")
	switch cWhich {
		case "invoice"
			oReport.setData("items", sampleInvoiceItems(), [])
		case "catalog"
			oReport.setData("products", sampleProducts(), [])
		case "directory"
			oReport.setData("staff", sampleStaff(), [])
		case "dashboard"
			oReport.setData("sales", sampleSales(), [])
		case "salesmatrix"
			oReport.setData("sales", sampleSales(), [])
		case "gradebook"
			oReport.setData("grades", sampleGrades(), [])
		case "stock"
			oReport.setData("stock", sampleStock(), [])
		case "certificate"
			oReport.setData("awards", sampleAwards(), [])
		else
			see "Unknown report : " + cWhich + nl
			return
	}
	if lPDF {
		oReport.exportPDF(cWhich + ".pdf")
		see cWhich + ".pdf created" + nl
	else
		oReport.preview()
		exec()
	}
}
