# Right to left : mirrorLayout, the direction of the elements, HTML export
# Run from this folder :  ring test_rtl.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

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
}

if nFail = 0 { ? "Failures: 0" else ? "Failures: " + nFail }

func check cName, got, expected
	if got != expected {
		nFail++
		? "FAIL " + cName + " : got [" + got + "] expected [" + expected + "]"
	}
