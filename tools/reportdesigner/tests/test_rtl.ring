# Right to left : mirrorLayout, the direction of the elements, HTML export
# Run from this folder :  ring test_rtl.ring
load "guilib.ring"
load "reportlib.ring"

nFail = 0

new qApp {
	oTpl = new ReportTemplate()
	oTpl.newReport()
	oTpl.setValue(:dataset, "d")
	oTpl.setDataSetSchema("d", [ "a" ])
	oTpl.setPage("ml", 10)
	oTpl.setPage("mr", 20)
	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 8)
	oTpl.addElementTo(nDet, C_EL_TEXT, [ :x = 10,:y = 0,:w = 40,:h = 6,:text = "{a}",:align = "left",:border = "LT" ])
	oTpl.addElementTo(nDet, C_EL_TEXT, [ :x = 60,:y = 0,:w = 30,:h = 6,:text = "english",:rtl = "ltr",:align = "right" ])
	aIDs = oTpl.elementIDs(nDet)
	nID = aIDs[1]
	nID2 = aIDs[2]
	nW = oTpl.contentWidth()
	oTpl.mirrorLayout()
	check("x mirrored", oTpl.elementProp(nID, "x"), nW - 10 - 40)
	check("align left -> right", oTpl.elementProp(nID, "align"), "right")
	check("align right -> left", oTpl.elementProp(nID2, "align"), "left")
	check("border", oTpl.elementProp(nID, "border"), "RT")
	check("margins", oTpl.page("ml"), 20)
	check("page rtl", oTpl.page("rtl"), 1)
	oTpl.mirrorLayout()
	check("mirror twice : x", oTpl.elementProp(nID, "x"), 10)
	check("mirror twice : align", oTpl.elementProp(nID, "align"), "left")
	check("mirror twice : rtl", oTpl.page("rtl"), 0)
	# generation with a right to left report : the HTML has the direction
	oTpl.mirrorLayout()
	oRep = new Report
	oRep.setTemplate(oTpl.aData)
	oRep.setData("d", [ [ :a = "مرحبا" ] ], [])
	cFile = "rtl_test.html"
	oRep.exportHTML(cFile)
	cHtml = read(cFile)
	remove(cFile)
	check("html direction", substr(cHtml, "direction:rtl") > 0, true)
	check("html text", substr(cHtml, "مرحبا") > 0, true)
	# the element can follow its own direction
	oRep2 = new Report
	oRep2.setTemplate(oTpl.aData)
	oRep2.setData("d", [ [ :a = "x" ] ], [])
	check("pages", oRep2.pageCount(), 1)
	# the directional runs (a preview window draws the pieces of a text and must not move the neutral characters)
	aRuns = rptBidiRuns("رقم الفاتورة : INV-2026-0142")
	check("runs : 3", len(aRuns), 3)
	check("runs : arabic", aRuns[1][1], "رقم الفاتورة")
	check("runs : colon is its own run", aRuns[2][1], " : ")
	check("runs : latin + digits", aRuns[3][1], "INV-2026-0142")
	aRuns = rptBidiRuns("6 جهات")
	check("runs : digit first", aRuns[1][1], "6")
	check("runs : digit kind", aRuns[1][2], 2)
	aRuns = rptBidiRuns("ضريبة (14%)")
	check("runs : brackets are mirrored", aRuns[2][1], ") ")
	check("runs : the number", aRuns[3][1], "14")
	check("runs : the sign and the bracket after an Arabic digit group, mirrored", aRuns[4][1], "(%")
	check("runs : one run", len(rptBidiRuns("مرحبا بالعالم")), 1)
	check("runs : same text twice", rptBidiRuns("INV-1")[1][1], "INV-1")
	check("runs : the case of the text is kept", rptBidiRuns("inv-1")[1][1], "inv-1")
}

if nFail = 0 { ? "Failures: 0" else ? "Failures: " + nFail }

func check cName, got, expected
	if got != expected {
		nFail++
		? "FAIL " + cName + " : got [" + got + "] expected [" + expected + "]"
	}
