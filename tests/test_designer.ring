# Drives the designer logic programmatically (no mouse) and reports PASS/FAIL.
# Run from this folder :  ring test_designer.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "../designer/dutils.ring"
load "../designer/dschema.ring"
load "../designer/dstate.ring"
load "../designer/dcanvas.ring"
load "../designer/dprops.ring"
load "../designer/dactions.ring"
load "../designer/ddialogs.ring"
load "../designer/dwindow.ring"

nFail = 0

new qApp {
	openWindow(:ReportDesignerController)
	oTimer = new qTimer(NULL) {
		setInterval(800)
		setTimeoutEvent("runTests()")
		start()
	}
	exec()
}

func check cName, lOK
	if lOK { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func runTests
	oTimer.stop()
	d = $oRptDesigner
	d.openReportFile("../samples/employees.rrpt")
	check("open file", d.oTpl.bandCount() >= 6)
	nDetail = d.oTpl.findBand(C_BAND_DETAIL, 0)
	aIDs = d.oTpl.elementIDs(nDetail)
	nCount0 = len(aIDs)
	check("detail has 4 elements", nCount0 = 4)

	d.selectOnly(aIDs[1])
	d.applyProperty("bold", true, "bool")
	check("apply bold", d.oTpl.elementProp(aIDs[1], "bold") = 1)
	d.undoAction()
	check("undo bold", d.oTpl.elementProp(aIDs[1], "bold") = 0)
	d.redoAction()
	check("redo bold", d.oTpl.elementProp(aIDs[1], "bold") = 1)

	d.copyAction()
	d.pasteAction()
	check("paste adds element", len(d.oTpl.elementIDs(nDetail)) = nCount0 + 1)
	d.duplicateAction()
	check("duplicate adds element", len(d.oTpl.elementIDs(nDetail)) = nCount0 + 2)
	d.deleteAction()
	check("delete removes element", len(d.oTpl.elementIDs(nDetail)) = nCount0 + 1)
	d.undoAction()
	check("undo delete", len(d.oTpl.elementIDs(nDetail)) = nCount0 + 2)

	d.selectAll()
	d.arrange("top")
	d.distribute("h")
	d.bringFront()
	d.sendBack()
	check("arrange ops run", true)

	nBands = d.oTpl.bandCount()
	d.addBandOfType(C_BAND_DETAIL)
	check("add band", d.oTpl.bandCount() = nBands + 1)

	d.zoomIn()
	d.zoomOut()
	d.zoomFitWidth()
	d.zoomReset()
	check("zoom ops run", d.nZoom > 0)

	d.saveToFile("tmp_test.rrpt")
	check("save file", fexists("tmp_test.rrpt"))
	d.newReport()
	d.oTpl.lModified = false
	d.openReportFile("tmp_test.rrpt")
	check("reopen file", d.oTpl.bandCount() >= 6)
	remove("tmp_test.rrpt")

	d.selectOnly(d.oTpl.elementIDs(d.oTpl.findBand(C_BAND_DETAIL, 0))[2])
	d.redraw()
	d.refreshProperties()
	d.oWin.resize(1400, 860)
	oRect = new qRect() { setRect(0, 0, 1400, 860) }
	d.oWin.grab(oRect).save("shot_designer.png", "PNG", 100)

	# QR element as created by the QR tool
	nDet2 = d.oTpl.findBand(C_BAND_DETAIL, 0)
	nQR = d.oTpl.addElementTo(nDet2, C_EL_BARCODE, [ [:x,0],[:y,0],[:w,30],[:h,30],[:kind,"qr"],[:showtext,0],[:data,"https://ring-lang.github.io"] ])
	d.redraw()
	check("qr element created", d.oTpl.elementProp(nQR, "kind") = "qr")
	aQR = rptQRMatrix("https://ring-lang.github.io", "M")
	check("qr matrix 29x29", aQR[1] = 29 and len(aQR[2]) = 29 and len(aQR[2][1]) = 29)
	check("qr finder pattern", left(aQR[2][1], 7) = "1111111" and left(aQR[2][7], 7) = "1111111")
	check("qr too long rejected", rptQRMatrix(copy("x", 5000), "L")[1] = 0)

	oRep = d.buildReport()
	check("build report", oRep.generate() >= 1)
	oRep.exportPDF("tmp_designer.pdf")
	check("designer pdf", fexists("tmp_designer.pdf"))
	remove("tmp_designer.pdf")

	see nl + "Failures: " + nFail + nl
	d.oTpl.lModified = false
	d.oWin.close()
