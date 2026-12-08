# The zoom percentage of the preview window follows the zoom buttons.
# Run from this folder :  ring test_previewzoom.ring
load "guilib.ring"
load "reportlib.ring"
load "../../../samples/UsingReportLib/sampledata.ring"

nFail = 0
nStep = 0
cBefore = ""

new qApp {
	oReport = new Report("../../../samples/UsingReportLib/orders.rrpt")
	oReport.setData("orders", sampleOrders(), [])
	oReport.setParam("company", "Ring Systems")
	oReport.preview()
	oTimer = new qTimer(NULL) {
		setInterval(700)
		setTimeoutEvent("zoomStep()")
		start()
	}
	exec()
}

func check cName, lOK
	if lOK { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func zoomText
	return trim($oRptPreviewWin.oZoomLabel.text())

func realZoom
	return "" + floor($oRptPreviewWin.oPreview.zoomFactor() * 100 + 0.5) + "%"

func zoomStep
	nStep++
	w = $oRptPreviewWin
	switch nStep {
		case 1
			cBefore = zoomText()
			check("the label shows the zoom at the start (" + cBefore + ")", cBefore = realZoom())
			w.zoomIn()
			check("zoom in changes the percentage (" + cBefore + " -> " + zoomText() + ")", zoomText() != cBefore and zoomText() = realZoom())
		case 2
			cBefore = zoomText()
			w.zoomIn()
			check("zoom in again (" + cBefore + " -> " + zoomText() + ")", zoomText() != cBefore and zoomText() = realZoom())
			cBefore = zoomText()
			w.zoomOut()
			w.zoomOut()
			check("zoom out twice (" + cBefore + " -> " + zoomText() + ")", zoomText() != cBefore and zoomText() = realZoom())
		case 3
			w.fitPage()
		case 4
			check("fit page : the label shows the real zoom (" + zoomText() + ")", zoomText() = realZoom())
			w.zoomIn()
			w.fitWidth()
		case 5
			check("fit width : the label shows the real zoom (" + zoomText() + ")", zoomText() = realZoom())
			for i = 1 to 30 { w.zoomOut() }
			check("zoom out stops at 10% (" + zoomText() + ")", zoomText() = "10%" and w.oPreview.zoomFactor() >= 0.0999)
			w.zoomIn()
			check("zoom in works again from the minimum (" + zoomText() + ")", w.oPreview.zoomFactor() > 0.11)
			for i = 1 to 30 { w.zoomIn() }
			check("zoom in stops at 500% (" + zoomText() + ")", zoomText() = "500%")
			w.zoomOut()
			check("zoom out works again from the maximum (" + zoomText() + ")", w.oPreview.zoomFactor() < 4.9)
			see "Failures: " + nFail + nl
			w.oWin.close()
			bye
	}
