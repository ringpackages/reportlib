# Makes the pictures of the documentation (docs/html/img/shots):
#  - the first page of every sample report, for the samples gallery
#  - some screenshots of the designer window (ring reportdesigner.ring file.rrpt --shot out.png)
# Run from the docs folder :  ring tools/makeshots.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "../samples/sampledata.ring"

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
		oReport = new Report("../samples/" + aSample[2] + ".rrpt")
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
	oReport = new Report("../samples/employees.rrpt")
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
write("../samples/inline_shot_tmp.ring", substr(read("../samples/inline_report.ring"), 'oReport.exportPDF("inline.pdf")', 'oReport.exportImages("../docs/html/img/shots/tmp_inline", 90)'))
system('cd ../samples  &&  "' + exefilename() + '" inline_shot_tmp.ring --pdf')
remove("../samples/inline_shot_tmp.ring")
if fexists("html/img/shots/tmp_inline1.png") {
	if fexists("html/img/shots/sample-inline_report.png") { remove("html/img/shots/sample-inline_report.png") }
	rename("html/img/shots/tmp_inline1.png", "html/img/shots/sample-inline_report.png")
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
cDesigner = currentdir() + "/../reportdesigner.ring"
aWindows = [
	[ "designer-invoice", "samples/invoice.rrpt" ],
	[ "designer-gradebook", "samples/gradebook.rrpt" ],
	[ "designer-dashboard", "samples/dashboard.rrpt" ],
	[ "designer-code", "docs/examples/code_report.rrpt" ]
]
for aWin in aWindows {
	cShot = currentdir() + "/html/img/shots/" + aWin[1] + ".png"
	system('cd ..  &&  "' + exefilename() + '" reportdesigner.ring ' + aWin[2] + ' --shot "' + cShot + '"')
	see aWin[1] + " : " + fexists(cShot) + nl
}


# The preview windows of examples/code_report.ring and examples/file_report.ring : a copy of each program that grabs the window and closes it
for aPair in [ [ "code_report", "code-preview" ], [ "file_report", "file-preview" ] ] {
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
			oPix.save(cPath, "PNG", 0)
		}
	}
}
