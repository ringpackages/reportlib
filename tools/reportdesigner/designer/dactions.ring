/*
**	Project : Ring Report Designer
**	File    : designer/dactions.ring
**	Purpose : Designer commands - arrange/align, files, sample data, preview
*/

class DesignerActions from DesignerProperties

	# Tools
	#--------------------------------------------------------------------------

	func setTool cName
		cTool = cName
		updateToolButtons()
		if cName = "select" { setCursorShape(Qt_ArrowCursor) else setCursorShape(Qt_CrossCursor) }

	# Arrange
	#--------------------------------------------------------------------------

	func selectionBounds
		# [ left, top, right, bottom ] of the selected elements (mm, band relative)
		nLeftEdge = 100000
		nT = 100000
		nR = -100000
		nB = -100000
		for nID in aSel {
			nX = oTpl.elementProp(nID, "x")
			nYpos = oTpl.elementProp(nID, "y")
			nW = oTpl.elementProp(nID, "w")
			nH = oTpl.elementProp(nID, "h")
			if nX < nLeftEdge { nLeftEdge = nX }
			if nYpos < nT { nT = nYpos }
			if nX + nW > nR { nR = nX + nW }
			if nYpos + nH > nB { nB = nYpos + nH }
		}
		return [ nLeftEdge, nT, nR, nB ]

	func arrange cOperation
		if len(aSel) < 1 { return }
		if len(aSel) < 2 and cOperation != "centerband" { return }
		pushUndo()
		aBounds = selectionBounds()
		nFirst = aSel[1]
		for nID in aSel {
			nX = oTpl.elementProp(nID, "x")
			nYpos = oTpl.elementProp(nID, "y")
			nW = oTpl.elementProp(nID, "w")
			nH = oTpl.elementProp(nID, "h")
			switch cOperation {
				case "left"	oTpl.setElementProp(nID, "x", aBounds[1])
				case "right"	oTpl.setElementProp(nID, "x", rptRound(aBounds[3] - nW, 2))
				case "top"	oTpl.setElementProp(nID, "y", aBounds[2])
				case "bottom"	oTpl.setElementProp(nID, "y", rptRound(aBounds[4] - nH, 2))
				case "centerh"	oTpl.setElementProp(nID, "x", rptRound((aBounds[1] + aBounds[3]) / 2 - nW / 2, 2))
				case "centerv"	oTpl.setElementProp(nID, "y", rptRound((aBounds[2] + aBounds[4]) / 2 - nH / 2, 2))
				case "samewidth"	oTpl.setElementProp(nID, "w", oTpl.elementProp(nFirst, "w"))
				case "sameheight"	oTpl.setElementProp(nID, "h", oTpl.elementProp(nFirst, "h"))
				case "centerband"
					oTpl.setElementProp(nID, "x", rptRound((oTpl.contentWidth() - nW) / 2, 2))
			}
		}
		redraw()
		refreshProperties()

	func distribute cDirection
		if len(aSel) < 3 { return }
		pushUndo()
		aKeys = []
		aIdx = []
		nLenSel = len(aSel)
		for i = 1 to nLenSel {
			if cDirection = "h" { aKeys + oTpl.elementProp(aSel[i], "x") else aKeys + oTpl.elementProp(aSel[i], "y") }
			aIdx + i
		}
		aIdx = rptMergeSort(aKeys, aIdx, false)
		nSize = "w"
		nPosKey = "x"
		if cDirection = "v" { nSize = "h" nPosKey = "y" }
		nFirstID = aSel[aIdx[1]]
		nLastID = aSel[aIdx[len(aIdx)]]
		nStart = oTpl.elementProp(nFirstID, nPosKey)
		nEnd = oTpl.elementProp(nLastID, nPosKey) + oTpl.elementProp(nLastID, nSize)
		nTotal = 0
		for i in aIdx { nTotal += oTpl.elementProp(aSel[i], nSize) }
		nGap = (nEnd - nStart - nTotal) / (len(aIdx) - 1)
		nPos = nStart
		for i in aIdx {
			oTpl.setElementProp(aSel[i], nPosKey, rptRound(nPos, 2))
			nPos += oTpl.elementProp(aSel[i], nSize) + nGap
		}
		redraw()
		refreshProperties()

	func bringFront
		if len(aSel) = 0 { return }
		pushUndo()
		for nID in aSel { oTpl.bringToFront(nID) }
		redraw()
		refreshStructure()

	func sendBack
		if len(aSel) = 0 { return }
		pushUndo()
		for nID in aSel { oTpl.sendToBack(nID) }
		redraw()
		refreshStructure()

	# Bands
	#--------------------------------------------------------------------------

	func addBandOfType cType
		if cType = C_BAND_GROUPHEADER or cType = C_BAND_GROUPFOOTER {
			groupsDialog()
			return
		}
		if cType != C_BAND_DETAIL and oTpl.hasBand(cType) {
			MsgInfo(C_APP_NAME, "The report already has a " + rptBandTitle(cType) + " band")
			return
		}
		pushUndo()
		nHeight = 8
		if cType = C_BAND_REPORTHEADER { nHeight = 18 }
		nNew = oTpl.addBand(cType, 0, nHeight)
		if cType = C_BAND_DETAIL and oTpl.findBand(C_BAND_DETAIL, 0) != nNew {
			oTpl.setBandProp(nNew, "source", "children")
		}
		clearSelection()
		nBand = nNew
		refreshAll()

	func deleteBand
		if nBand = 0 { return }
		cType = oTpl.bandType(nBand)
		if cType = C_BAND_GROUPHEADER or cType = C_BAND_GROUPFOOTER {
			MsgInfo(C_APP_NAME, "Use Report > Groups to remove a group")
			return
		}
		if confirmMsg(C_APP_NAME, "Delete the band " + oTpl.bandTitle(nBand) + " with its elements ?") = 0 { return }
		pushUndo()
		oTpl.removeBand(nBand)
		clearSelection()
		nBand = 0
		refreshAll()

	# Quick report : fills the column header and the detail band from a data set
	#--------------------------------------------------------------------------

	func quickReport cDataSet
		aFields = dataSetFields(cDataSet)
		if len(aFields) = 0 {
			MsgInfo(C_APP_NAME, "The data set has no fields. Define the fields in Report > Data Sets")
			return
		}
		pushUndo()
		oTpl.setValue(:dataset, cDataSet)
		if not oTpl.hasBand(C_BAND_COLUMNHEADER) { oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8) }
		if not oTpl.hasBand(C_BAND_DETAIL) { oTpl.addBand(C_BAND_DETAIL, 0, 7) }
		nHeader = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
		nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
		# Remove the old elements of both bands
		for nID in oTpl.elementIDs(nHeader) { oTpl.removeElement(nID) }
		for nID in oTpl.elementIDs(nDetail) { oTpl.removeElement(nID) }
		nTotalWidth = oTpl.contentWidth()
		# Column widths are proportional to the field name length (min 10)
		nSum = 0
		aWidths = []
		for cField in aFields {
			nW = rptMax(len(cField) + 6, 10)
			aWidths + nW
			nSum += nW
		}
		nX = 0
		nLenFields = len(aFields)
		for i = 1 to nLenFields {
			nW = rptRound(aWidths[i] * nTotalWidth / nSum, 2)
			oTpl.addElementTo(nHeader, C_EL_TEXT, [ :x = nX, :y = 0, :w = nW, :h = 8,
				:text = rptTitleCase(substr(aFields[i], "_", " ")), :bold = 1, :fill = "#e3eaf2",
				:border = "B", :padding = 1 ])
			oTpl.addElementTo(nDetail, C_EL_TEXT, [ :x = nX, :y = 0, :w = nW, :h = 7,
				:text = "{" + aFields[i] + "}", :padding = 1 ])
			nX += nW
		}
		oTpl.setBandHeight(nHeader, 8)
		oTpl.setBandHeight(nDetail, 7)
		clearSelection()
		nBand = nDetail
		refreshAll()

	# Files
	#--------------------------------------------------------------------------

	func mirrorAction
		# Right to left : the first column goes to the right (calling it again restores the layout)
		pushUndo()
		oTpl.mirrorLayout()
		clearSelection()
		refreshAll()

	func confirmDiscard
		# Returns true if it is OK to discard the current report
		if not oTpl.lModified { return true }
		return confirmMsg(C_APP_NAME, "The report has unsaved changes. Discard them ?") = 1

	func newReport
		if not confirmDiscard() { return }
		oTpl.newDefaultReport()
		resetDocument()
		refreshAll()
		updateTitle()

	func openReport
		if not confirmDiscard() { return }
		cName = ""
		new qFileDialog(NULL) {
			cName = getOpenFileName(this.oWin, "Open report", currentdir(), "Report files (*.rrpt);;All files (*.*)")
		}
		if cName = "" { return }
		openReportFile(cName)

	func openReportFile cName
		if not oTpl.loadFile(cName) {
			MsgInfo(C_APP_NAME, "Could not open the report : " + rptLastError())
			return false
		}
		resetDocument()
		cFile = cName
		loadSampleDataFile(oTpl.getValue(:sampledata), true)
		refreshAll()
		updateTitle()
		return true

	func saveReport
		if cFile = "" { return saveReportAs() }
		return saveToFile(cFile)

	func saveReportAs
		cName = ""
		new qFileDialog(NULL) {
			cName = getSaveFileName(this.oWin, "Save report", currentdir(), "Report files (*.rrpt)")
		}
		if cName = "" { return false }
		if lower(right(cName, 5)) != C_RPT_FILEEXT { cName += C_RPT_FILEEXT }
		return saveToFile(cName)

	func saveToFile cName
		if not oTpl.saveFile(cName) {
			MsgInfo(C_APP_NAME, "Could not save the report : " + rptLastError())
			return false
		}
		cFile = cName
		updateTitle()
		showStatus("Saved " + cName)
		return true

	func chooseImageFile
		cName = ""
		new qFileDialog(NULL) {
			cName = getOpenFileName(this.oWin, "Choose image", currentdir(),
				"Images (*.png *.jpg *.jpeg *.bmp *.gif);;All files (*.*)")
		}
		return substr(cName, "\", "/")

	# Sample data (used by the designer preview)
	#--------------------------------------------------------------------------

	func chooseSampleData
		cName = ""
		new qFileDialog(NULL) {
			cName = getOpenFileName(this.oWin, "Load sample data", currentdir(),
				"Sample data (*.ring *.json);;All files (*.*)")
		}
		if cName = "" { return }
		pushUndo()
		if loadSampleDataFile(cName, false) {
			oTpl.setValue(:sampledata, cName)
			refreshFields()
			showStatus("Sample data loaded : " + cName)
		}

	func loadSampleDataFile cName, lSilent
		if cName = "" { return false }
		cPath = rptResolvePath(cName, baseDir())
		if not fexists(cPath) {
			if not lSilent { MsgInfo(C_APP_NAME, "File not found : " + cPath) }
			return false
		}
		aJson = rptDataToList(rptReadText(cPath))
		if not islist(aJson) or len(aJson) = 0 or not rptIsHashRow(aJson) {
			if not lSilent { MsgInfo(C_APP_NAME, "The sample data file must be a Ring list : aSampleData = [ :dataset = [ rows ] ] (or JSON)" + nl + rptLastError()) }
			return false
		}
		aSampleDS = []
		for aPair in aJson {
			cDSName = aPair[1]
			aRows = aPair[2]
			if not islist(aRows) { loop }
			aColumns = oTpl.fieldNames(cDSName)
			if len(aRows) > 0 and rptIsHashRow(aRows[1]) { aColumns = [] }
			aDS = rptMakeDataSet(cDSName, aRows, aColumns)
			aSampleDS + aDS
			if len(oTpl.fieldNames(cDSName)) = 0 { oTpl.setDataSetSchema(cDSName, aDS[:fields]) }
		}
		cSampleFile = cPath
		return true

	func sampleValue cField, i
		# Create a sample value for a field using its name as a hint
		cLower = lower(cField)
		if substr(cLower, "date") > 0 {
			return rptAddDays("01/01/2025", i * 3)
		}
		for cWord in [ "price", "amount", "total", "salary", "balance", "cost", "value", "sales", "debit", "credit" ] {
			if substr(cLower, cWord) > 0 { return rptRound(50 + (i * 37.31) % 950, 2) }
		}
		for cWord in [ "qty", "quantity", "count", "age", "score", "number", "rate", "stock" ] {
			if substr(cLower, cWord) > 0 { return 1 + (i * 7) % 60 }
		}
		if cLower = "id" or right(cLower, 2) = "id" or right(cLower, 3) = "_no" or right(cLower, 4) = "code" {
			return 1000 + i
		}
		for cWord in [ "city", "country", "category", "type", "group", "status", "department", "region" ] {
			if substr(cLower, cWord) > 0 {
				aValues = [ "North", "South", "East", "West" ]
				return aValues[ i % 4 + 1 ]
			}
		}
		return upper(left(cField, 1)) + substr(cField, 2) + " " + i

	func buildSampleDataSets
		# Returns the data sets for the preview : loaded sample data or generated rows
		aOut = aSampleDS
		for cName in oTpl.dataSetNames() {
			lFound = false
			for aDS in aOut {
				if lower(aDS[:name]) = lower(cName) { lFound = true }
			}
			if lFound { loop }
			aFields = oTpl.fieldNames(cName)
			aRows = []
			for i = 1 to 40 {
				aRow = []
				for cField in aFields { aRow + sampleValue(cField, i) }
				aRows + aRow
			}
			aOut + rptMakeDataSet(cName, aRows, aFields)
		}
		return aOut

	# Preview / print / export
	#--------------------------------------------------------------------------

	func buildReport
		oReport = new Report("")
		oReport.setTemplate(oTpl.aData)
		oReport.setBaseDir(baseDir())
		for aDS in buildSampleDataSets() {
			aColumns = []
			if aDS[:kind] = 1 { aColumns = aDS[:fields] }
			oReport.setData(aDS[:name], aDS[:rows], aColumns)
		}
		for aParam in oTpl.defaultParams() { oReport.setParam(aParam[1], aParam[2]) }
		return oReport

	func previewAction
		oPreviewReport = buildReport()
		oPreviewReport.generate()
		oPreviewReport.preview()

	func exportPDFAction
		cName = ""
		new qFileDialog(NULL) {
			cName = getSaveFileName(this.oWin, "Export PDF", currentdir(), "PDF (*.pdf)")
		}
		if cName = "" { return }
		if lower(right(cName, 4)) != ".pdf" { cName += ".pdf" }
		oPreviewReport = buildReport()
		if oPreviewReport.exportPDF(cName) { showStatus("Exported " + cName) }

	func exportHTMLAction
		cName = ""
		new qFileDialog(NULL) {
			cName = getSaveFileName(this.oWin, "Export HTML", currentdir(), "HTML (*.html)")
		}
		if cName = "" { return }
		if lower(right(cName, 5)) != ".html" { cName += ".html" }
		oPreviewReport = buildReport()
		if oPreviewReport.exportHTML(cName) { showStatus("Exported " + cName) }

	func exportCSVAction
		cName = ""
		new qFileDialog(NULL) {
			cName = getSaveFileName(this.oWin, "Export CSV", currentdir(), "CSV (*.csv)")
		}
		if cName = "" { return }
		if lower(right(cName, 4)) != ".csv" { cName += ".csv" }
		oPreviewReport = buildReport()
		oPreviewReport.setOption("csvbom", 1)
		if oPreviewReport.exportCSV(cName) { showStatus("Exported " + cName) }
