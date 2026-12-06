/*
**	Project : Ring Report Designer
**	File    : designer/dwindow.ring
**	Purpose : The designer main window - menus, toolbars, dock panels
*/

$oRptDesigner = NULL		# the running designer (used by automated checks)

class ReportDesignerController from DesignerDialogs

	oWin          = NULL
	oWinFilter    = NULL
	oStatusLabel  = NULL
	oZoomLabel    = NULL
	oStatusBar    = NULL
	aToolActions  = []		# [ [ tool name, qAction ] ]
	oActGrid      = NULL
	oActGrid2     = NULL
	oActSnap      = NULL
	oActUndo      = NULL
	oActRedo      = NULL
	cShotFile     = ""
	oShotTimer    = NULL

	func start
		$oRptDesigner = ref(self)
		oTpl.newDefaultReport()
		createCanvas()
		oWin = new qMainWindow() {
			setWindowTitle(C_APP_NAME)
			resize(1400, 860)
			setCentralWidget(this.oScroll)
		}
		setAppIcon()
		createStatusBar()
		createMenus()
		createToolbars()
		createDocks()
		oWinFilter = new qAllEvents(oWin) {
			setCloseEvent(this.Method(:windowClosing))
		}
		oWin.installEventFilter(oWinFilter)
		oWin.show()
		refreshAll()
		updateTitle()
		updateToolButtons()
		updateZoomLabel()
		openStartupFile()

	func setAppIcon
		# reportdesigner.png sits in the folder of the program (tools/reportdesigner/)
		cProgram = substr(sysargv[2], "\", "/")
		nSlash = 0
		nLenProgram = len(cProgram)
		for nChar = 1 to nLenProgram {
			if cProgram[nChar] = "/" { nSlash = nChar }
		}
		cIcon = left(cProgram, nSlash) + "reportdesigner.png"
		if not fexists(cIcon) { cIcon = "reportdesigner.png" }
		if fexists(cIcon) {
			oWin.setWindowIcon(new qIcon(new qPixmap(cIcon)))
			# the preview window uses the same icon (a full path : the file dialogs may change the current folder)
			if substr(cIcon, ":") = 0 { cIcon = substr(currentdir(), "\", "/") + "/" + cIcon }
			$cRptWindowIcon = cIcon
		}

	func openStartupFile
		# ring reportdesigner.ring myreport.rrpt
		cShot = ""
		nLenSysargv2 = len(sysargv)
		for nArg = 3 to nLenSysargv2 {
			cArg = sysargv[nArg]
			if cArg = "--shot" and nArg < len(sysargv) {
				cShot = sysargv[nArg + 1]
				nArg++
			elseif fexists(cArg)
				openReportFile(cArg)
			}
		}
		if cShot != "" {
			cShotFile = cShot
			oShotTimer = new qTimer(oWin) {
				setInterval(1200)
				setTimeoutEvent(this.Method(:saveScreenshot))
				start()
			}
		}

	# Used for automated checks: ring reportdesigner.ring [file.rrpt] --shot out.png
	func saveScreenshot
		oShotTimer.stop()
		oRect = new qRect() { setRect(0, 0, this.oWin.width(), this.oWin.height()) }
		oShot = oWin.grab(oRect)
		oShot.save(cShotFile, "PNG", 100)
		oWin.close()

	# Window events
	#--------------------------------------------------------------------------

	func windowClosing
		if confirmDiscard() { oWinFilter.accept() else oWinFilter.ignore() }

	func exitAction
		oWin.close()

	func updateTitle
		oWin.setWindowTitle(documentTitle())

	func showStatus cText
		oStatusLabel.setText(cText)

	func updateZoomLabel
		oZoomLabel.setText("  " + floor(nZoom * 100 + 0.5) + "%  ")

	func createStatusBar
		oStatusLabel = new qLabel(NULL) { setText("Ready") }
		oZoomLabel = new qLabel(NULL) { setText("  100%  ") }
		oStatusBar = new qStatusBar(NULL)
		oStatusBar.addWidget(oStatusLabel, 1)
		oStatusBar.addPermanentWidget(oZoomLabel, 0)
		oWin.setStatusBar(oStatusBar)

	# Actions
	#--------------------------------------------------------------------------

	func newAction cText, cIcon, cShortcut, cMethod
		oAction = new qAction(oWin) {
			setText(cText)
			setClickEvent(cMethod)
		}
		if cIcon != "" { oAction.setIcon(rptIcon(cIcon)) }
		if cShortcut != "" { oAction.setShortcut(new qKeySequence(cShortcut)) }
		oAction.setToolTip(cText)
		return oAction

	func addMenuAction oMenu, cText, cIcon, cShortcut, cMethod
		oAction = newAction(cText, cIcon, cShortcut, cMethod)
		oMenu.addAction(oAction)
		return oAction

	func createMenus
		oBar = oWin.menuBar()
		# File
		oFile = oBar.addMenu("&File")
		addMenuAction(oFile, "New", "new", "Ctrl+N", this.Method(:newReport))
		addMenuAction(oFile, "Open...", "open", "Ctrl+O", this.Method(:openReport))
		addMenuAction(oFile, "Save", "save", "Ctrl+S", this.Method(:saveReport))
		addMenuAction(oFile, "Save As...", "", "Ctrl+Shift+S", this.Method(:saveReportAs))
		oFile.addSeparator()
		addMenuAction(oFile, "Load Sample Data...", "data", "", this.Method(:chooseSampleData))
		oFile.addSeparator()
		addMenuAction(oFile, "Preview", "preview", "F5", this.Method(:previewAction))
		addMenuAction(oFile, "Export PDF...", "pdf", "", this.Method(:exportPDFAction))
		addMenuAction(oFile, "Export HTML...", "", "", this.Method(:exportHTMLAction))
		addMenuAction(oFile, "Export CSV...", "", "", this.Method(:exportCSVAction))
		oFile.addSeparator()
		addMenuAction(oFile, "Exit", "close", "Ctrl+Q", this.Method(:exitAction))
		# Edit
		oEdit = oBar.addMenu("&Edit")
		oActUndo = addMenuAction(oEdit, "Undo", "undo", "Ctrl+Z", this.Method(:undoAction))
		oActRedo = addMenuAction(oEdit, "Redo", "redo", "Ctrl+Y", this.Method(:redoAction))
		oEdit.addSeparator()
		addMenuAction(oEdit, "Cut", "cut", "Ctrl+X", this.Method(:cutAction))
		addMenuAction(oEdit, "Copy", "copy", "Ctrl+C", this.Method(:copyAction))
		addMenuAction(oEdit, "Paste", "paste", "Ctrl+V", this.Method(:pasteAction))
		addMenuAction(oEdit, "Duplicate", "", "Ctrl+D", this.Method(:duplicateAction))
		addMenuAction(oEdit, "Delete", "delete", "", this.Method(:deleteAction))
		oEdit.addSeparator()
		addMenuAction(oEdit, "Select All", "", "Ctrl+A", this.Method(:selectAll))
		# Arrange
		oArr = oBar.addMenu("&Arrange")
		addMenuAction(oArr, "Bring to Front", "front", "", this.Method(:bringFront))
		addMenuAction(oArr, "Send to Back", "back", "", this.Method(:sendBack))
		oArr.addSeparator()
		addMenuAction(oArr, "Align Left", "alignleft", "", this.Method(:arrange + "('left')"))
		addMenuAction(oArr, "Align Right", "alignright", "", this.Method(:arrange + "('right')"))
		addMenuAction(oArr, "Align Top", "aligntop", "", this.Method(:arrange + "('top')"))
		addMenuAction(oArr, "Align Bottom", "alignbottom", "", this.Method(:arrange + "('bottom')"))
		addMenuAction(oArr, "Center Horizontally", "aligncenter", "", this.Method(:arrange + "('centerh')"))
		addMenuAction(oArr, "Center Vertically", "", "", this.Method(:arrange + "('centerv')"))
		addMenuAction(oArr, "Center in Band", "", "", this.Method(:arrange + "('centerband')"))
		oArr.addSeparator()
		addMenuAction(oArr, "Same Width", "", "", this.Method(:arrange + "('samewidth')"))
		addMenuAction(oArr, "Same Height", "", "", this.Method(:arrange + "('sameheight')"))
		addMenuAction(oArr, "Distribute Horizontally", "", "", this.Method(:distribute + "('h')"))
		addMenuAction(oArr, "Distribute Vertically", "", "", this.Method(:distribute + "('v')"))
		# Report
		oRep = oBar.addMenu("&Report")
		addMenuAction(oRep, "Report Properties", "settings", "", this.Method(:reportProperties))
		addMenuAction(oRep, "Data Sets and Parameters...", "data", "", this.Method(:dataDialog))
		addMenuAction(oRep, "Groups...", "groups", "", this.Method(:groupsDialog))
		addMenuAction(oRep, "Conditional Formatting...", "", "", this.Method(:rulesDialog))
		addMenuAction(oRep, "Quick Report...", "bands", "", this.Method(:quickReportDialog))
		addMenuAction(oRep, "Mirror Layout (right to left)", "", "", this.Method(:mirrorAction))
		oRep.addSeparator()
		oAdd = oRep.addMenu("Add Band")
		addMenuAction(oAdd, "Report Header", "", "", this.Method(:addBandOfType + "('reportheader')"))
		addMenuAction(oAdd, "Page Header", "", "", this.Method(:addBandOfType + "('pageheader')"))
		addMenuAction(oAdd, "Column Header", "", "", this.Method(:addBandOfType + "('columnheader')"))
		addMenuAction(oAdd, "Group Header/Footer...", "", "", this.Method(:groupsDialog))
		addMenuAction(oAdd, "Child Detail (master/detail)", "", "", this.Method(:addBandOfType + "('detail')"))
		addMenuAction(oAdd, "Report Footer", "", "", this.Method(:addBandOfType + "('reportfooter')"))
		addMenuAction(oAdd, "Page Footer", "", "", this.Method(:addBandOfType + "('pagefooter')"))
		addMenuAction(oRep, "Delete Selected Band", "", "", this.Method(:deleteBand))
		# View
		oView = oBar.addMenu("&View")
		addMenuAction(oView, "Zoom In", "zoomin", "Ctrl++", this.Method(:zoomIn))
		addMenuAction(oView, "Zoom Out", "zoomout", "Ctrl+-", this.Method(:zoomOut))
		addMenuAction(oView, "Zoom 100%", "", "Ctrl+0", this.Method(:zoomReset))
		addMenuAction(oView, "Fit Width", "fitwidth", "", this.Method(:zoomFitWidth))
		addMenuAction(oView, "Sample Data...", "data", "", this.Method(:sampleDataDialog))
		oView.addSeparator()
		oActGrid = addMenuAction(oView, "Show Grid", "grid", "", this.Method(:toggleGrid))
		oActGrid.setCheckable(true)
		oActGrid.setChecked(lShowGrid)
		oActSnap = addMenuAction(oView, "Snap to Grid", "snap", "", this.Method(:toggleSnap))
		oActSnap.setCheckable(true)
		oActSnap.setChecked(lSnap)
		oGrid = oView.addMenu("Grid Size")
		for nSize in [ 0.5, 1, 2, 2.5, 5 ] {
			addMenuAction(oGrid, "" + nSize + " mm", "", "", this.Method(:setGridSize + "(" + nSize + ")"))
		}
		# Help
		oHelp = oBar.addMenu("&Help")
		addMenuAction(oHelp, "About", "help", "", this.Method(:aboutDialog))

	func toolAdd oBar, oAction
		# qToolBar.addAction expects text; use the QWidget version for actions
		QWidget_addAction(oBar.pObject, oAction.pObject)

	func createToolbars
		oMain = new qToolBar(NULL) {
			setMovable(false)
			setIconSize(new qSize(22, 22))
		}
		oWin.addToolBar_2(Qt_TopToolBarArea, oMain)
		for aItem in [ [ "New", "new", "newReport" ], [ "Open", "open", "openReport" ],
			       [ "Save", "save", "saveReport" ] ] {
			toolAdd(oMain, newAction(aItem[1], aItem[2], "", this.Method(aItem[3])))
		}
		oMain.addSeparator()
		toolAdd(oMain, newAction("Undo", "undo", "", this.Method(:undoAction)))
		toolAdd(oMain, newAction("Redo", "redo", "", this.Method(:redoAction)))
		oMain.addSeparator()
		toolAdd(oMain, newAction("Cut", "cut", "", this.Method(:cutAction)))
		toolAdd(oMain, newAction("Copy", "copy", "", this.Method(:copyAction)))
		toolAdd(oMain, newAction("Paste", "paste", "", this.Method(:pasteAction)))
		toolAdd(oMain, newAction("Delete", "delete", "", this.Method(:deleteAction)))
		oMain.addSeparator()
		toolAdd(oMain, newAction("Zoom In", "zoomin", "", this.Method(:zoomIn)))
		toolAdd(oMain, newAction("Zoom Out", "zoomout", "", this.Method(:zoomOut)))
		toolAdd(oMain, newAction("Fit Width", "fitwidth", "", this.Method(:zoomFitWidth)))
		oMain.addSeparator()
		toolAdd(oMain, newAction("Groups", "groups", "", this.Method(:groupsDialog)))
		toolAdd(oMain, newAction("Data Sets and Parameters", "data", "", this.Method(:dataDialog)))
		toolAdd(oMain, newAction("Quick Report", "bands", "", this.Method(:quickReportDialog)))
		oMain.addSeparator()
		toolAdd(oMain, newAction("Preview (F5)", "preview", "", this.Method(:previewAction)))
		toolAdd(oMain, newAction("Export PDF", "pdf", "", this.Method(:exportPDFAction)))

		# Tools
		oTools = new qToolBar(NULL) {
			setMovable(false)
			setIconSize(new qSize(22, 22))
			setToolButtonStyle(C_QT_TEXTBESIDEICON)
		}
		oWin.addToolBar_2(Qt_TopToolBarArea, oTools)
		aToolActions = []
		for aTool in [ [ "select", "Select", "select" ], [ "text", "Text", "text" ], [ "line", "Line", "line" ],
			       [ "shape", "Rectangle", "rect" ], [ "ellipse", "Ellipse", "ellipse" ],
			       [ "image", "Image", "image" ], [ "barcode", "Barcode", "barcode" ], [ "qr", "QR Code", "qr" ], [ "chart", "Chart", "chart" ], [ "crosstab", "Cross-tab", "crosstab" ], [ "subreport", "Sub-report", "subreport" ] ] {
			oAction = newAction(aTool[2], aTool[3], "", this.Method(:setTool + "('" + aTool[1] + "')"))
			oAction.setCheckable(true)
			toolAdd(oTools, oAction)
			aToolActions + [ aTool[1], oAction ]
		}
		oTools.addSeparator()
		for aItem in [ [ "Align Left", "alignleft", "left" ], [ "Align Right", "alignright", "right" ],
			       [ "Align Top", "aligntop", "top" ], [ "Align Bottom", "alignbottom", "bottom" ],
			       [ "Center Horizontally", "aligncenter", "centerh" ] ] {
			toolAdd(oTools, newAction(aItem[1], aItem[2], "", this.Method(:arrange + "('" + aItem[3] + "')")))
		}
		oTools.addSeparator()
		toolAdd(oTools, newAction("Bring to Front", "front", "", this.Method(:bringFront)))
		toolAdd(oTools, newAction("Send to Back", "back", "", this.Method(:sendBack)))
		oTools.addSeparator()
		oActGrid2 = newAction("Show Grid", "grid", "", this.Method(:toggleGridFromToolbar))
		oActGrid2.setCheckable(true)
		oActGrid2.setChecked(lShowGrid)
		toolAdd(oTools, oActGrid2)

	func createDocks
		oFieldsDock = new qDockWidget(NULL, 0) {
			setWindowTitle("Data")
			setWidget(this.createFieldsPanel())
		}
		oWin.addDockWidget(Qt_LeftDockWidgetArea, oFieldsDock, Qt_Vertical)
		oPropsDock = new qDockWidget(NULL, 0) {
			setWindowTitle("Properties")
			setWidget(this.createPropertiesPanel())
		}
		oWin.addDockWidget(Qt_RightDockWidgetArea, oPropsDock, Qt_Vertical)
		oStructDock = new qDockWidget(NULL, 0) {
			setWindowTitle("Report Structure")
			setWidget(this.createStructurePanel())
		}
		oWin.addDockWidget(Qt_RightDockWidgetArea, oStructDock, Qt_Vertical)

	# Tool/View handlers
	#--------------------------------------------------------------------------

	func updateToolButtons
		for aTool in aToolActions {
			aTool[2].setChecked(aTool[1] = cTool)
		}

	func toggleGrid
		lShowGrid = oActGrid.isChecked()
		oActGrid2.setChecked(lShowGrid)
		redraw()

	func toggleGridFromToolbar
		lShowGrid = not lShowGrid
		oActGrid.setChecked(lShowGrid)
		oActGrid2.setChecked(lShowGrid)
		redraw()

	func toggleSnap
		lSnap = oActSnap.isChecked()

	func setGridSize nSize
		nGrid = nSize
		redraw()

	func reportProperties
		clearSelection()
		nBand = 0
		refreshProperties()
		redraw()
