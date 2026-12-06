# Simulated mouse drag of the rotate handle through canvasPress/Move/Release, then a screenshot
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

$oFake = NULL

new qApp {
	openWindow(:ReportDesignerController)
	oTimer = new qTimer(NULL) {
		setInterval(800)
		setTimeoutEvent("runTry()")
		start()
	}
	exec()
}

func runTry
	oTimer.stop()
	d = $oRptDesigner
	d.openReportFile("../../../samples/UsingReportLib/invoice.rrpt")
	d.redraw()
	aIDs = d.oTpl.elementIDs(1)
	nID = aIDs[1]
	d.selectOnly(nID)
	d.redraw()
	d.oFilter = new FakeFilter
	aRH = d.rotateHandlePos(nID, d.elementAngle(nID))
	aRect = d.elementRect(nID)
	see "element " + nID + " angle before: " + d.elementAngle(nID) + nl
	d.oFilter.set(aRH[1], aRH[2], 1, 0)
	d.canvasPress()
	see "mode after press: " + d.nMode + " (rotate=" + C_M_ROTATE + ")" + nl
	# drag to the right of the center (expect 90) then release
	d.oFilter.set(aRect[1] + aRect[3] / 2 + 80, aRect[2] + aRect[4] / 2 + 3, 1, 0)
	d.canvasMove()
	see "live angle: " + d.nRotAngle + nl
	d.oWin.resize(1400, 860)
	oRect = new qRect() { setRect(0, 0, 1400, 860) }
	d.oWin.grab(oRect).save("shot_rotate_drag.png", "PNG", 100)
	d.canvasRelease()
	see "angle after release: " + d.elementAngle(nID) + nl
	d.undoAction()
	see "angle after undo: " + d.elementAngle(nID) + nl
	d.oTpl.lModified = false
	d.oWin.close()

class FakeFilter
	nX = 0 nY = 0 nB = 1 nM = 0
	func set x, y, b, m
		nX = x nY = y nB = b nM = m
	func getx
		return nX
	func gety
		return nY
	func getbutton
		return nB
	func getModifiers
		return nM
