/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/previewwindow.ring
**	Purpose : Print preview window (uses QPrintPreviewWidget)
**
**	Opened by Report.preview() - the report is passed using $oRptPreviewReport
*/

$oRptPreviewReport = NULL
$oRptPreviewWin = NULL		# the open preview window (used by automated checks)
$cRptWindowIcon = ""		# a PNG file for the icon of the preview window (the designer sets its own icon here)

class ReportPreviewWindow from WindowsControllerParent

	oReport    = NULL
	oWin       = NULL
	oPrinter   = NULL
	oPreview   = NULL
	oPageLabel = NULL
	oZoomLabel = NULL
	oZoomTimer = NULL
	oWatchTimer = NULL
	oStatus    = NULL

	func start
		oReport = $oRptPreviewReport
		oPrinter = new qPrinter(1)
		oReport.configurePrinter(oPrinter)
		oPreview = new qPrintPreviewWidget(oPrinter) {
			setPaintRequestedEvent(this.Method(:paintReport))
			setPreviewChangedEvent(this.Method(:previewChanged))
		}
		oPageLabel = new qLabel(NULL) {
			setText(" Page 1 of 1 ")
			setMinimumWidth(110)
			setAlignment(C_QT_ALIGNCENTER)
		}
		oZoomLabel = new qLabel(NULL) {
			setText(" 100% ")
			setMinimumWidth(60)
			setAlignment(C_QT_ALIGNCENTER)
		}
		cWinTitle = "Preview - " + oReport.title()
		oWin = new qMainWindow() {
			setWindowTitle(cWinTitle)
			resize(1000, 750)
			if $cRptWindowIcon != "" and fexists($cRptWindowIcon) { setWindowIcon(new qIcon(new qPixmap($cRptWindowIcon))) }
			setCentralWidget(this.oPreview)
			setStyleSheet("QToolBar { spacing: 3px; padding: 2px; }")
		}
		createToolbar()
		oStatus = new qStatusBar(NULL)
		oWin.setStatusBar(oStatus)
		oPreview.fitToWidth()
		$oRptPreviewWin = ref(self)
		oWin.show()
		previewChanged()
		# the mouse wheel and the scroll bars change the page and the zoom without sending any signal
		oWatchTimer = new qTimer(oWin) {
			setInterval(250)
			setTimeoutEvent(this.Method(:watchPreview))
			start()
		}

	func watchPreview
		updatePageLabel()
		updateZoomLabel()

	func addAction oBar, cIcon, cText, cMethod
		oAction = new qAction(oWin) {
			setIcon(rptIcon(cIcon))
			setText(cText)
			setToolTip(cText)
			setClickEvent(cMethod)
		}
		QWidget_addAction(oBar.pObject, oAction.pObject)
		return oAction

	func createToolbar
		oBar = new qToolBar(NULL) {
			setMovable(false)
			setIconSize(new qSize(24, 24))
			setToolButtonStyle(C_QT_TEXTUNDERICON)
		}
		oWin.addToolBar_2(Qt_TopToolBarArea, oBar)
		addAction(oBar, "print", "Print", this.Method(:printReport))
		addAction(oBar, "pdf", "PDF", this.Method(:pdfReport))
		addAction(oBar, "export", "Images", this.Method(:imagesReport))
		addAction(oBar, "export", "HTML", this.Method(:htmlReport))
		addAction(oBar, "export", "CSV", this.Method(:csvReport))
		oBar.addSeparator()
		addAction(oBar, "first", "First", this.Method(:firstPage))
		addAction(oBar, "prev", "Previous", this.Method(:prevPage))
		oBar.addWidget(oPageLabel)
		addAction(oBar, "next", "Next", this.Method(:nextPage))
		addAction(oBar, "last", "Last", this.Method(:lastPage))
		oBar.addSeparator()
		addAction(oBar, "zoomin", "Zoom In", this.Method(:zoomIn))
		oBar.addWidget(oZoomLabel)
		addAction(oBar, "zoomout", "Zoom Out", this.Method(:zoomOut))
		addAction(oBar, "fitwidth", "Fit Width", this.Method(:fitWidth))
		addAction(oBar, "fitpage", "Fit Page", this.Method(:fitPage))
		oBar.addSeparator()
		addAction(oBar, "single", "Single", this.Method(:singleView))
		addAction(oBar, "facing", "Facing", this.Method(:facingView))
		addAction(oBar, "allpages", "All", this.Method(:allView))
		oBar.addSeparator()
		addAction(oBar, "close", "Close", this.Method(:closeWindow))

	# Events
	#--------------------------------------------------------------------------

	func paintReport
		oPainter = new qPainter()
		oPainter.begin(oPrinter)
		oReport.drawAllPages(oPainter, oPrinter)
		oPainter.endPaint()

	func previewChanged
		updatePageLabel()
		updateZoomLabel()

	func updatePageLabel
		# The preview widget does not send previewChanged when only the current page changes
		cText = " Page " + oPreview.currentPage() + " of " + oPreview.pageCount() + " "
		if oPageLabel.text() != cText { oPageLabel.setText(cText) }

	func updateZoomLabel
		# The preview widget does not send previewChanged when only the zoom changes
		cText = " " + floor(oPreview.zoomFactor() * 100 + 0.5) + "% "
		if oZoomLabel.text() != cText { oZoomLabel.setText(cText) }

	func printReport
		oPreview.print()

	func pdfReport
		cFile = new qFileDialog(NULL).getSaveFileName(oWin, "Export PDF", currentdir(), "PDF (*.pdf)")
		if cFile = "" { return }
		if lower(right(cFile, 4)) != ".pdf" { cFile += ".pdf" }
		if oReport.exportPDF(cFile) {
			oStatus.showMessage("Saved : " + cFile, 5000)
		else
			oStatus.showMessage("Could not save the PDF file", 5000)
		}

	func htmlReport
		cFile = new qFileDialog(NULL).getSaveFileName(oWin, "Export HTML", currentdir(), "HTML (*.html)")
		if cFile = "" { return }
		if lower(right(cFile, 5)) != ".html" { cFile += ".html" }
		if oReport.exportHTML(cFile) {
			oStatus.showMessage("Saved : " + cFile, 5000)
		else
			oStatus.showMessage("Could not save the HTML file", 5000)
		}

	func csvReport
		cFile = new qFileDialog(NULL).getSaveFileName(oWin, "Export CSV", currentdir(), "CSV (*.csv)")
		if cFile = "" { return }
		if lower(right(cFile, 4)) != ".csv" { cFile += ".csv" }
		oReport.setOption("csvbom", 1)
		if oReport.exportCSV(cFile) {
			oStatus.showMessage("Saved : " + cFile, 5000)
		else
			oStatus.showMessage("Could not save the CSV file", 5000)
		}

	func imagesReport
		cFile = new qFileDialog(NULL).getSaveFileName(oWin, "Export pages as PNG", currentdir(), "PNG (*.png)")
		if cFile = "" { return }
		if lower(right(cFile, 4)) = ".png" { cFile = left(cFile, len(cFile) - 4) + "_" }
		nCount = oReport.exportImages(cFile, 150)
		oStatus.showMessage("Saved " + nCount + " image(s)", 5000)

	func firstPage
		oPreview.setCurrentPage(1)
		updatePageLabel()

	func prevPage
		if oPreview.currentPage() > 1 { oPreview.setCurrentPage(oPreview.currentPage() - 1) }
		updatePageLabel()

	func nextPage
		if oPreview.currentPage() < oPreview.pageCount() { oPreview.setCurrentPage(oPreview.currentPage() + 1) }
		updatePageLabel()

	func lastPage
		oPreview.setCurrentPage(oPreview.pageCount())
		updatePageLabel()

	func zoomIn
		oPreview.zoomIn(1.25)
		limitZoom()
		updateZoomLabel()

	func zoomOut
		oPreview.zoomOut(1.25)
		limitZoom()
		updateZoomLabel()

	func limitZoom
		# The zoom stays between 10% and 500% (the widget would zoom out towards 0%)
		nZoom = oPreview.zoomFactor()
		if nZoom < 0.1 { oPreview.setZoomFactor(0.1) }
		if nZoom > 5 { oPreview.setZoomFactor(5) }

	func fitWidth
		oPreview.fitToWidth()
		updateZoomLabel()
		refreshZoomLater()

	func fitPage
		oPreview.fitInView()
		updateZoomLabel()
		refreshZoomLater()

	func refreshZoomLater
		# the fit zoom is calculated when the view is laid out : read it again a moment later
		oZoomTimer = new qTimer(oWin) {
			setInterval(150)
			setSingleShot(true)
			setTimeoutEvent(this.Method(:updateZoomLabel))
			start()
		}

	func singleView
		oPreview.setSinglePageViewMode()

	func facingView
		oPreview.setFacingPagesViewMode()

	func allView
		oPreview.setAllPagesViewMode()

	func closeWindow
		oWin.close()
