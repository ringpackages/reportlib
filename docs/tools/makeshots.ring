# Makes the pictures of the documentation (docs/html/img/shots):
#  - the first page of every sample report, for the samples gallery
#  - some screenshots of the designer window (ring tools/reportdesigner/reportdesigner.ring file.rrpt --shot out.png)
# Run from the docs folder :  ring tools/makeshots.ring
load "guilib.ring"
load "reportlib.ring"
load "../samples/UsingReportLib/sampledata.ring"
load "../samples/UsingReportLib/sampledata_ar.ring"

cOut = currentdir() + "/html/img/shots/"
if not direxists("html") { system("mkdir html") }
if not direxists("html/img") { system("mkdir html\img") }
if not direxists("html/img/shots") { system("mkdir html\img\shots") }

# the files are named after the runner program : sample-<name>_report.png
# [ sample name, template, data set, data function ]
aSamples = [
	[ "invoice", "invoice", "items", "sampleInvoiceItems" ],
	[ "catalog", "catalog", "products", "sampleProducts" ],
	[ "directory", "directory", "staff", "sampleStaff" ],
	[ "dashboard", "dashboard", "sales", "sampleSales" ],
	[ "salesmatrix", "salesmatrix", "sales", "sampleSales" ],
	[ "gradebook", "gradebook", "grades", "sampleGrades" ],
	[ "stock", "stock", "stock", "sampleStock" ],
	[ "certificate", "certificate", "awards", "sampleAwards" ],
	[ "orders", "orders", "orders", "sampleOrders" ],
	[ "subreport", "orders_sub", "orders", "sampleOrders" ]
]

new qApp {
	for aSample in aSamples {
		oReport = new Report("../samples/UsingReportLib/" + aSample[2] + ".rrpt")
		oReport.setParam("currency", "EUR")
		cCode = "aRowsNow = " + aSample[4] + "()"
		eval(cCode)
		oReport.setData(aSample[3], aRowsNow, [])
		cBase = "../docs/html/img/shots/tmp_" + aSample[1]
		nFiles = oReport.exportImages(cBase, 90)
		cFinal = "html/img/shots/sample-" + aSample[1] + "_report.png"
		if fexists(cFinal) { remove(cFinal) }
		rename("html/img/shots/tmp_" + aSample[1] + "1.png", cFinal)
		for p = 2 to nFiles { remove("html/img/shots/tmp_" + aSample[1] + p + ".png") }
		see aSample[1] + " : " + nFiles + " pages" + nl
	}
}

# The employees sample builds its list in the program
aCities = [ "Cairo", "Alexandria", "Giza", "Luxor" ]
aDepts  = [ "Sales", "Support", "Development", "Finance" ]
aEmp = []
for i = 1 to 45 {
	aEmp + [ "Employee " + i, aDepts[i % 4 + 1], 22 + (i * 7) % 30, 3000 + (i * 137) % 4000 + 0.5, aCities[i % 4 + 1] ]
}
new qApp {
	oReport = new Report("../samples/UsingReportLib/employees.rrpt")
	oReport.setData("employees", aEmp, [ "name", "department", "age", "salary", "city" ])
	oReport.exportImages("html/img/shots/tmp_employees", 90)
	cFinal = "html/img/shots/sample-employees_report.png"
	if fexists(cFinal) { remove(cFinal) }
	rename("html/img/shots/tmp_employees1.png", cFinal)
	for p = 2 to oReport.pageCount() { remove("html/img/shots/tmp_employees" + p + ".png") }
}

# The picture of the build_template example
system('cd examples  &&  "' + exefilename() + '" build_template.ring --shot ../html/img/shots/tmp_build')
if fexists("html/img/shots/tmp_build1.png") {
	if fexists("html/img/shots/tutorial-build.png") { remove("html/img/shots/tutorial-build.png") }
	rename("html/img/shots/tmp_build1.png", "html/img/shots/tutorial-build.png")
}

# The inline sample : a copy of the program that saves the page as a picture
write("../samples/UsingReportLib/inline_shot_tmp.ring", substr(read("../samples/UsingReportLib/inline_report.ring"), 'oReport.exportPDF("inline.pdf")', 'oReport.exportImages("../../docs/html/img/shots/tmp_inline", 90)'))
system('cd ../samples/UsingReportLib  &&  "' + exefilename() + '" inline_shot_tmp.ring --pdf')
remove("../samples/UsingReportLib/inline_shot_tmp.ring")
if fexists("html/img/shots/tmp_inline1.png") {
	if fexists("html/img/shots/sample-inline_report.png") { remove("html/img/shots/sample-inline_report.png") }
	rename("html/img/shots/tmp_inline1.png", "html/img/shots/sample-inline_report.png")
}


# The Arabic samples : arabic-<runner>.png
aArabic = [
	[ "ar_employees_report", "ar_employees", "employees", "arEmployees" ],
	[ "ar_invoice_report", "ar_invoice", "items", "arInvoiceItems" ],
	[ "ar_students_report", "ar_students", "grades", "arGrades" ],
	[ "ar_inventory_report", "ar_inventory", "stock", "arStock" ],
	[ "ar_sales_report", "ar_sales", "sales", "arSales" ],
	[ "ar_certificate_report", "ar_certificate", "awards", "arAwards" ],
	[ "ar_pricelist_report", "ar_pricelist", "products", "arProducts" ],
	[ "ar_contacts_report", "ar_contacts", "contacts", "arContacts" ]
]
new qApp {
	for aArItem in aArabic {
		oArRep = new Report("../samples/UsingReportLib/" + aArItem[2] + ".rrpt")
		eval("aArRows = " + aArItem[4] + "()")
		oArRep.setData(aArItem[3], aArRows, [])
		nArFiles = oArRep.exportImages("html/img/shots/tmp_" + aArItem[1], 90)
		cArFinal = "html/img/shots/arabic-" + aArItem[1] + ".png"
		if fexists(cArFinal) { remove(cArFinal) }
		rename("html/img/shots/tmp_" + aArItem[1] + "1.png", cArFinal)
		for nArPage = 2 to nArFiles { remove("html/img/shots/tmp_" + aArItem[1] + nArPage + ".png") }
		see aArItem[1] + " : " + nArFiles + " pages" + nl
	}
}
# the inline Arabic sample : a copy of the program that saves the page as a picture
write("../samples/UsingReportLib/ar_inline_shot_tmp.ring", substr(read("../samples/UsingReportLib/ar_inline_report.ring"), 'oReport.exportPDF("ar_inline.pdf")', 'oReport.exportImages("../../docs/html/img/shots/tmp_arinline", 90)'))
system('cd ../samples/UsingReportLib  &&  "' + exefilename() + '" ar_inline_shot_tmp.ring --pdf')
remove("../samples/UsingReportLib/ar_inline_shot_tmp.ring")
if fexists("html/img/shots/tmp_arinline1.png") {
	if fexists("html/img/shots/arabic-ar_inline_report.png") { remove("html/img/shots/arabic-ar_inline_report.png") }
	rename("html/img/shots/tmp_arinline1.png", "html/img/shots/arabic-ar_inline_report.png")
}

# The report of examples/code_report.ring saved as a file, so that the designer can open it:
# a copy of the program up to the data, followed by the lines that save the list
cCode = read("examples/code_report.ring")
cCode = left(cCode, substr(cCode, "aProducts = [") - 1) + nl + "oCodeTpl = new ReportTemplate()" + nl + "oCodeTpl.aData = aReport" + nl + "oCodeTpl.normalize()" + nl + "oCodeTpl.saveFile('code_report.rrpt')" + nl
write("examples/code_report_save_tmp.ring", cCode)
system('cd examples  &&  "' + exefilename() + '" code_report_save_tmp.ring')
remove("examples/code_report_save_tmp.ring")
see "code_report.rrpt : " + fexists("examples/code_report.rrpt") + nl

# The designer window : each run opens the window, grabs it and closes it
cDesigner = currentdir() + "/../tools/reportdesigner/reportdesigner.ring"
aWindows = [
	[ "designer-invoice", "../../samples/UsingReportLib/invoice.rrpt" ],
	[ "designer-gradebook", "../../samples/UsingReportLib/gradebook.rrpt" ],
	[ "designer-dashboard", "../../samples/UsingReportLib/dashboard.rrpt" ],
	[ "designer-code", "../../docs/examples/code_report.rrpt" ],
	[ "designer-arabic", "../../samples/UsingReportLib/ar_invoice.rrpt" ]
]
for aWin in aWindows {
	cShot = currentdir() + "/html/img/shots/" + aWin[1] + ".png"
	system('cd ../tools/reportdesigner  &&  "' + exefilename() + '" reportdesigner.ring ' + aWin[2] + ' --shot "' + cShot + '"')
	see aWin[1] + " : " + fexists(cShot) + nl
}


# The preview window of examples/file_report.ring : a copy of the program that grabs the window and closes it
for aPair in [ [ "file_report", "file-preview" ] ] {
	cCode = read("examples/" + aPair[1] + ".ring")
	cCode = substr(cCode, "	exec()" + nl + "}", '	oTimer = new qTimer(NULL) { setInterval(2000) setTimeoutEvent("shot()") start() }' + nl + "	exec()" + nl + "}" + nl + nl +
		"func shot" + nl + "	oW = $oRptPreviewWin.oWin" + nl + "	oRect = new qRect() { setRect(0, 0, oW.width(), oW.height()) }" + nl +
		'	oW.grab(oRect).save("../html/img/shots/' + aPair[2] + '.png", "PNG", 100)' + nl + "	oW.close()" + nl)
	write("examples/" + aPair[1] + "_shot_tmp.ring", cCode)
	system('cd examples  &&  "' + exefilename() + '" ' + aPair[1] + '_shot_tmp.ring')
	remove("examples/" + aPair[1] + "_shot_tmp.ring")
	see aPair[2] + " : " + fexists("html/img/shots/" + aPair[2] + ".png") + nl
}

# The pictures are saved without compression by the library: save them again with the strongest PNG compression
new qApp {
	for cFile in dir("html/img/shots") {
		if cFile[2] = 0 and right(cFile[1], 4) = ".png" {
			cPath = "html/img/shots/" + cFile[1]
			oPix = new qPixmap(cPath)
			if not oPix.isNull() {
				# save to a temporary file first : an empty result must never replace the picture
				oPix.save(cPath + ".tmp", "PNG", 0)
				if fexists(cPath + ".tmp") {
					if len(read(cPath + ".tmp")) > 0 {
						remove(cPath)
						rename(cPath + ".tmp", cPath)
					else
						remove(cPath + ".tmp")
					}
				}
			}
		}
	}
}
