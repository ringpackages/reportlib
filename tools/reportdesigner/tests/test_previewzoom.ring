# The zoom percentage of the preview window follows the zoom buttons.
# Run from this folder :  ring test_previewzoom.ring
load "guilib.ring"
load "reportlib.ring"

nFail = 0
nStep = 0
cBefore = ""

new qApp {
	oReport = new Report("../../../samples/UsingReportLib/employees.rrpt")
	aRows = []
	for i = 1 to 150 { aRows + [ "Employee " + i, "Sales", 25 + i % 30, 1000 + i * 10, "City " + (i % 5) ] }
	oReport.setData("employees", aRows, [ "name", "department", "age", "salary", "city" ])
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

func pageText
	return trim($oRptPreviewWin.oPageLabel.text())

func realPage
	return "Page " + $oRptPreviewWin.oPreview.currentPage() + " of " + $oRptPreviewWin.oPreview.pageCount()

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
			w.firstPage()
			check("first page : " + pageText(), pageText() = realPage())
			w.nextPage()
			check("next page : " + pageText(), pageText() = realPage() and substr(pageText(), "Page 2") > 0)
			w.lastPage()
			check("last page : " + pageText(), pageText() = realPage() and substr(pageText(), "Page " + w.oPreview.pageCount() + " of") > 0)
			w.prevPage()
			check("previous page : " + pageText(), pageText() = realPage())
			# changes that do not come from the buttons (the mouse wheel and the scroll bars act on the widget in the same way)
			w.oPreview.setCurrentPage(3)
		case 6
			check("scrolling to another page updates the label : " + pageText(), pageText() = realPage() and substr(pageText(), "Page 3") > 0)
			w.oPreview.setZoomFactor(2)
		case 7
			check("zooming with the wheel updates the label : " + zoomText(), zoomText() = "200%")
			see "Failures: " + nFail + nl
			w.oWin.close()
			bye
	}
