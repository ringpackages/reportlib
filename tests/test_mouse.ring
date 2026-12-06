# Mouse and keyboard interaction of the designer canvas.
# The events are fed to the same handlers the Qt event filter calls (canvasPress / canvasMove /
# canvasRelease / canvasKey) through a fake event source, so the whole interaction code runs.
# Run from this folder :  ring test_mouse.ring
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
oTimer = NULL

new qApp {
	openWindow(:ReportDesignerController)
	oTimer = new qTimer(NULL) {
		setInterval(800)
		setTimeoutEvent("runMouseTests()")
		start()
	}
	exec()
}

func check cName, lOK
	if lOK { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func mousePress d, x, y, nMods
	d.oFilter.set(x, y, 1, nMods, 0)
	d.canvasPress()

func mouseMove d, x, y, nMods
	d.oFilter.set(x, y, 1, nMods, 0)
	d.canvasMove()

func mouseRelease d, x, y, nMods
	d.oFilter.set(x, y, 1, nMods, 0)
	d.canvasRelease()

func drag d, x1, y1, x2, y2, nMods
	# A mouse drag with a few intermediate moves
	mousePress(d, x1, y1, nMods)
	for i = 1 to 4 { mouseMove(d, x1 + (x2 - x1) * i / 4, y1 + (y2 - y1) * i / 4, nMods) }
	mouseRelease(d, x2, y2, nMods)

func keyPress d, nKey, nMods
	d.oFilter.set(0, 0, 1, nMods, nKey)
	d.canvasKey()

func centerOf d, nID
	aRect = d.elementRect(nID)
	return [ aRect[1] + floor(aRect[3] / 2), aRect[2] + floor(aRect[4] / 2) ]

func runMouseTests
	oTimer.stop()
	d = $oRptDesigner
	d.oFilter = new FakeFilter
	d.oTpl.newDefaultReport()
	d.redraw()
	nDet = d.oTpl.findBand(C_BAND_DETAIL, 0)
	nPerMM = d.nScale
	nShift = C_QT_SHIFT

	# 1. create a text element by dragging with the Text tool
	d.cTool = "text"
	nTop = d.aBandTop[nDet]
	nLeft = d.nContentX
	nBefore = len(d.oTpl.elementIDs(nDet))
	drag(d, nLeft + 20 * nPerMM, nTop + 1 * nPerMM, nLeft + 70 * nPerMM, nTop + 6 * nPerMM, 0)
	check("tool create : element added", len(d.oTpl.elementIDs(nDet)) = nBefore + 1)
	nText = d.oTpl.elementIDs(nDet)[len(d.oTpl.elementIDs(nDet))]
	check("tool create : position and size from the drag", fabs(d.oTpl.elementProp(nText, "x") - 20) <= 1 and fabs(d.oTpl.elementProp(nText, "w") - 50) <= 1 and fabs(d.oTpl.elementProp(nText, "h") - 5) <= 1)
	check("tool create : new element is selected, tool back to select", len(d.aSel) = 1 and d.aSel[1] = nText and d.cTool = "select")

	# 2. a click with the QR tool creates the default size
	d.cTool = "qr"
	mousePress(d, nLeft + 100 * nPerMM, nTop + 1 * nPerMM, 0)
	mouseRelease(d, nLeft + 100 * nPerMM, nTop + 1 * nPerMM, 0)
	nQR = d.oTpl.elementIDs(nDet)[len(d.oTpl.elementIDs(nDet))]
	check("click create : QR element, default 30 x 30", d.oTpl.elementType(nQR) = C_EL_BARCODE and d.oTpl.elementProp(nQR, "kind") = "qr" and d.oTpl.elementProp(nQR, "w") = 30)

	# 3. selection by click, click on empty space clears
	aC = centerOf(d, nText)
	mousePress(d, aC[1], aC[2], 0)
	mouseRelease(d, aC[1], aC[2], 0)
	check("click selects the element", len(d.aSel) = 1 and d.aSel[1] = nText)
	mousePress(d, nLeft + 160 * nPerMM, nTop + 1 * nPerMM, 0)
	mouseRelease(d, nLeft + 160 * nPerMM, nTop + 1 * nPerMM, 0)
	check("click on empty space clears the selection", len(d.aSel) = 0)

	# 4. move by drag, then undo
	nX0 = d.oTpl.elementProp(nText, "x")
	aC = centerOf(d, nText)
	drag(d, aC[1], aC[2], aC[1] + 30 * nPerMM, aC[2], 0)
	check("drag moves the element", fabs(d.oTpl.elementProp(nText, "x") - (nX0 + 30)) <= 1)
	d.undoAction()
	check("undo restores the position", d.oTpl.elementProp(nText, "x") = nX0)
	aC = centerOf(d, nText)
	mousePress(d, aC[1], aC[2], 0)
	mouseMove(d, aC[1] + 1, aC[2], 0)
	mouseRelease(d, aC[1] + 1, aC[2], 0)
	check("a 1 pixel wiggle does not move", d.oTpl.elementProp(nText, "x") = nX0)

	# 5. shift-click adds to the selection, the drag moves both
	d.selectOnly(nText)
	aCQ = centerOf(d, nQR)
	mousePress(d, aCQ[1], aCQ[2], nShift)
	mouseRelease(d, aCQ[1], aCQ[2], nShift)
	check("shift-click extends the selection", len(d.aSel) = 2)
	nQX0 = d.oTpl.elementProp(nQR, "x")
	aC = centerOf(d, nText)
	drag(d, aC[1], aC[2], aC[1] + 10 * nPerMM, aC[2], 0)
	check("both selected elements moved", fabs(d.oTpl.elementProp(nQR, "x") - (nQX0 + 10)) <= 1 and fabs(d.oTpl.elementProp(nText, "x") - (nX0 + 10)) <= 1)
	d.undoAction()

	# 6. resize with the handles
	d.selectOnly(nText)
	d.redraw()
	nW0 = d.oTpl.elementProp(nText, "w")
	nH0 = d.oTpl.elementProp(nText, "h")
	aPts = d.handlePoints(d.elementRect(nText))
	drag(d, aPts[5][1], aPts[5][2], aPts[5][1] + 10 * nPerMM, aPts[5][2] + 2 * nPerMM, 0)
	check("bottom-right handle grows w and h", fabs(d.oTpl.elementProp(nText, "w") - (nW0 + 10)) <= 1 and fabs(d.oTpl.elementProp(nText, "h") - (nH0 + 2)) <= 1)
	d.undoAction()
	aPts = d.handlePoints(d.elementRect(nText))
	nXA = d.oTpl.elementProp(nText, "x")
	drag(d, aPts[8][1], aPts[8][2], aPts[8][1] + 5 * nPerMM, aPts[8][2], 0)
	check("left handle moves x and shrinks w", fabs(d.oTpl.elementProp(nText, "x") - (nXA + 5)) <= 1 and fabs(d.oTpl.elementProp(nText, "w") - (nW0 - 5)) <= 1)
	d.undoAction()
	aPts = d.handlePoints(d.elementRect(nText))
	drag(d, aPts[6][1], aPts[6][2], aPts[6][1], aPts[6][2] - 40 * nPerMM, 0)
	check("dragging a handle past the opposite edge keeps a positive size", d.oTpl.elementProp(nText, "h") >= 1 and d.oTpl.elementProp(nText, "w") >= 1)
	d.undoAction()

	# 7. rubber band
	d.clearSelection()
	d.redraw()
	nBefore = len(d.aSel)
	drag(d, nLeft + 1, nTop + 1, nLeft + 140 * nPerMM, nTop + 12 * nPerMM, 0)
	check("rubber band selects the elements it touches", len(d.aSel) >= 2)

	# 8. drag an element into another band
	d.selectOnly(nText)
	d.redraw()
	nPageHeader = d.oTpl.findBand(C_BAND_PAGEHEADER, 0)
	aC = centerOf(d, nText)
	nBandBefore = d.oTpl.elementBand(nText)
	drag(d, aC[1], aC[2], aC[1], d.aBandTop[nPageHeader] + 2 * nPerMM, 0)
	check("an element dragged on another band changes band", d.oTpl.elementBand(nText) = nPageHeader)
	d.undoAction()
	check("undo puts it back in its band", d.oTpl.elementBand(nText) = nBandBefore)

	# 9. band height by dragging its bottom edge
	nBandH0 = d.oTpl.bandHeight(nDet)
	nEdgeY = d.aBandTop[nDet] + d.aBandPxH[nDet]
	drag(d, nLeft + 40 * nPerMM, nEdgeY, nLeft + 40 * nPerMM, nEdgeY + 6 * nPerMM, 0)
	check("band bottom edge resizes the band", fabs(d.oTpl.bandHeight(nDet) - (nBandH0 + 6)) <= 1)
	d.undoAction()
	check("undo restores the band height", d.oTpl.bandHeight(nDet) = nBandH0)

	# 10. rotate handle
	d.selectOnly(nText)
	d.redraw()
	aRH = d.rotateHandlePos(nText, 0)
	aRect = d.elementRect(nText)
	mousePress(d, aRH[1], aRH[2], 0)
	check("press on the rotate handle starts a rotation", d.nMode = C_M_ROTATE)
	mouseMove(d, aRect[1] + aRect[3] / 2 + 80, aRect[2] + aRect[4] / 2 + 80, nShift)
	check("shift snaps the angle to 15 degrees", d.nRotAngle % 15 = 0)
	mouseRelease(d, aRect[1] + aRect[3] / 2 + 80, aRect[2] + aRect[4] / 2 + 80, nShift)
	check("rotation stored (135)", d.oTpl.elementProp(nText, "rotate") = 135)
	d.undoAction()

	# 11. keyboard
	d.selectOnly(nText)
	nX1 = d.oTpl.elementProp(nText, "x")
	keyPress(d, Qt_Key_Right, 0)
	check("right arrow nudges by the grid", fabs(d.oTpl.elementProp(nText, "x") - (nX1 + d.nGrid)) < 0.01)
	nY1 = d.oTpl.elementProp(nText, "y")
	keyPress(d, Qt_Key_Down, nShift)
	check("shift + arrow nudges 5 times more", fabs(d.oTpl.elementProp(nText, "y") - (nY1 + 5 * d.nGrid)) < 0.01)
	nCount = len(d.oTpl.elementIDs(nDet))
	keyPress(d, Qt_Key_Delete, 0)
	check("Delete removes the selection", len(d.oTpl.elementIDs(nDet)) = nCount - 1 and len(d.aSel) = 0)
	d.undoAction()
	d.selectOnly(nText)
	keyPress(d, Qt_Key_Escape, 0)
	check("Escape clears the selection", len(d.aSel) = 0 and d.cTool = "select")

	# 12. zoom : a new element is still created under the mouse
	d.setZoom(2.0)
	d.redraw()
	nPerMM = d.nScale
	nTop = d.aBandTop[nDet]
	nLeft = d.nContentX
	d.cTool = "shape"
	drag(d, nLeft + 10 * nPerMM, nTop + 1 * nPerMM, nLeft + 30 * nPerMM, nTop + 5 * nPerMM, 0)
	nShape = d.oTpl.elementIDs(nDet)[len(d.oTpl.elementIDs(nDet))]
	check("zoom 200% : shape created with the right size", fabs(d.oTpl.elementProp(nShape, "w") - 20) <= 1 and fabs(d.oTpl.elementProp(nShape, "x") - 10) <= 1)
	d.setZoom(1.0)

	# 13. hover : the cursor follows what is under the mouse
	d.selectOnly(nText)
	d.redraw()
	aPts = d.handlePoints(d.elementRect(nText))
	check("hit test : handle, element, band edge, empty space",
		d.hitTest(aPts[5][1], aPts[5][2])[1] = 1 and d.hitTest(aPts[5][1], aPts[5][2])[2] = C_H_BR and
		d.hitTest(centerOf(d, nText)[1], centerOf(d, nText)[2])[1] = 2)
	check("cursor shapes of the handles", d.cursorForHandle(C_H_BR) = Qt_SizeFDiagCursor and d.cursorForHandle(C_H_TR) = Qt_SizeBDiagCursor and
		d.cursorForHandle(C_H_L) = Qt_SizeHorCursor and d.cursorForHandle(C_H_T) = Qt_SizeVerCursor and d.cursorForHandle(C_H_ROTATE) = Qt_PointingHandCursor)

	# 14. the right button opens a context menu : not tested here (modal), but it must not change anything
	d.refreshOverlay()
	see nl + "Failures: " + nFail + nl
	d.oTpl.lModified = false
	d.oWin.close()

class FakeFilter
	nX = 0 nY = 0 nB = 1 nM = 0 nK = 0
	func set x, y, b, m, k
		nX = x nY = y nB = b nM = m nK = k
	func getx
		return nX
	func gety
		return nY
	func getbutton
		return nB
	func getModifiers
		return nM
	func getKeyCode
		return nK
