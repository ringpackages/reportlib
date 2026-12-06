# Drives the designer logic programmatically (no mouse) and reports PASS/FAIL.
# Run from this folder :  ring test_designer.ring
load "guilib.ring"
load "reportlib.ring"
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
	d.openReportFile("../../../samples/UsingReportLib/employees.rrpt")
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
	nQR = d.oTpl.addElementTo(nDet2, C_EL_BARCODE, [ :x = 0,:y = 0,:w = 30,:h = 30,:kind = "qr",:showtext = 0,:data = "https://ring-lang.github.io" ])
	d.redraw()
	check("qr element created", d.oTpl.elementProp(nQR, "kind") = "qr")
	aQR = rptQRMatrix("https://ring-lang.github.io", "M")
	check("qr matrix 29x29", aQR[1] = 29 and len(aQR[2]) = 29 and len(aQR[2][1]) = 29)
	check("qr finder pattern", left(aQR[2][1], 7) = "1111111" and left(aQR[2][7], 7) = "1111111")
	check("qr too long rejected", rptQRMatrix(copy("x", 5000), "L")[1] = 0)

	# Code 128 : start B pattern, stop pattern, width = (chars + start + check) * 11 + 13
	aC128 = rptBarcode("code128", "INV-2026-0142")
	check("code128 width", aC128[2] = (13 + 2) * 11 + 13)
	check("code128 first bar starts at 0", len(aC128[1]) > 0 and aC128[1][1][1] = 0)
	aDigits = rptBarcode("code128", "1234567890")
	check("code128 set C is shorter", aDigits[2] = (5 + 2) * 11 + 13)
	check("code128 empty data", rptBarcode("code128", "")[2] = 0)

	# Rotated text : 90 degrees wraps against the element height
	nDet3 = d.oTpl.findBand(C_BAND_DETAIL, 0)
	nRotID = d.oTpl.addElementTo(nDet3, C_EL_TEXT, [ :x = 0,:y = 0,:w = 10,:h = 60,:text = "A vertical text label",:rotate = 90,:opacity = 40 ])
	d.redraw()
	check("rotate property stored", d.oTpl.elementProp(nRotID, "rotate") = 90)
	nRotShape = d.oTpl.addElementTo(nDet3, C_EL_SHAPE, [ :x = 20,:y = 0,:w = 40,:h = 6,:fill = "#ff0000",:rotate = 45 ])
	nRotImg = d.oTpl.addElementTo(nDet3, C_EL_IMAGE, [ :x = 70,:y = 0,:w = 20,:h = 20,:source = "../../../samples/UsingReportLib/images/logo.png",:rotate = -10 ])
	nRotChart = d.oTpl.addElementTo(nDet3, C_EL_CHART, [ :x = 100,:y = 0,:w = 60,:h = 40,:rotate = 90 ])
	d.redraw()
	check("rotate on shape, image, chart", d.oTpl.elementProp(nRotShape, "rotate") = 45 and d.oTpl.elementProp(nRotChart, "rotate") = 90)

	# Rotation handle : geometry, angle from the mouse, commit
	d.selectOnly(nRotShape)
	d.redraw()
	aRH = d.rotateHandlePos(nRotShape, 0)
	check("rotate handle above element", aRH[2] < d.elementRect(nRotShape)[2] and aRH[1] = aRH[3])
	aRH90 = d.rotateHandlePos(nRotShape, 90)
	check("rotate handle follows angle", aRH90[1] > aRH90[3] and fabs(aRH90[2] - aRH90[4]) <= 1)
	aRect = d.elementRect(nRotShape)
	d.nCurX = aRect[1] + aRect[3] / 2 + 100
	d.nCurY = aRect[2] + aRect[4] / 2
	check("angle from mouse (right = 90)", d.angleFromMouse(nRotShape) = 90)
	d.nCurX = aRect[1] + aRect[3] / 2
	d.nCurY = aRect[2] + aRect[4] / 2 + 100
	check("angle from mouse (down = 180)", d.angleFromMouse(nRotShape) = 180)
	d.nCurX = aRect[1] + aRect[3] / 2 - 100
	d.nCurY = aRect[2] + aRect[4] / 2
	check("angle from mouse (left = 270)", d.angleFromMouse(nRotShape) = 270)
	d.aSel = [ nRotShape ]
	check("hit test finds rotate handle", d.hitTest(d.rotateHandlePos(nRotShape, 45)[1], d.rotateHandlePos(nRotShape, 45)[2])[2] = C_H_ROTATE)
	d.nCurX = aRect[1] + aRect[3] / 2 + 100
	d.nCurY = aRect[2] + aRect[4] / 2
	d.commitRotate()
	check("commit rotate", d.oTpl.elementProp(nRotShape, "rotate") = 90)
	d.refreshOverlay()

	nXT = d.oTpl.addElementTo(nDet3, C_EL_CROSSTAB, [ :x = 0,:y = 30,:w = 120,:h = 30,:rows = "city",:cols = "department",:value = "salary" ])
	d.redraw()
	check("crosstab element in designer", d.oTpl.elementProp(nXT, "aggregate") = "sum" and d.elementTypeForTool("crosstab") = C_EL_CROSSTAB)
	check("crosstab property rows", len(rptPropSchema(C_EL_CROSSTAB)) > 20)

	oRep = d.buildReport()
	check("build report", oRep.generate() >= 1)
	oRep.exportPDF("tmp_designer.pdf")
	check("designer pdf", fexists("tmp_designer.pdf"))
	remove("tmp_designer.pdf")

	see nl + "Failures: " + nFail + nl
	d.oTpl.lModified = false
	d.oWin.close()
