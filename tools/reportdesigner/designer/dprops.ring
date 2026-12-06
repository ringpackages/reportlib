/*
**	Project : Ring Report Designer
**	File    : designer/dprops.ring
**	Purpose : Property editor, structure tree and data fields panels
*/

class DesignerProperties from DesignerCanvas

	oPropTable    = NULL
	oPropTitle    = NULL
	oStructTree   = NULL
	oFieldsTree   = NULL
	aPropRows     = []		# current schema rows
	aPropWidgets  = []		# widgets created in the value column ( by row )
	nOptionRow    = 0
	aOptionList   = []
	oRefreshTimer = NULL

	# Panels
	#--------------------------------------------------------------------------

	func createPropertiesPanel
		oPropTitle = new qLabel(NULL) {
			setText("Report")
			setStyleSheet("font-weight: bold; padding: 4px; background: #eceff1; color: #263238;")
		}
		oPropTable = new qTableWidget(NULL) {
			setColumnCount(2)
			setHorizontalHeaderLabels(rptStringList([ "Property", "Value" ]))
			setColumnWidth(0, 130)
			setColumnWidth(1, 150)
			horizontalHeader().setStretchLastSection(true)
			verticalHeader().hide()
			setSelectionBehavior(1)
			setCellChangedEvent(this.Method(:propCellChanged))
			setCellDoubleClickedEvent(this.Method(:propCellDoubleClicked))
		}
		oLayout = new qVBoxLayout() {
			setContentsMargins(0, 0, 0, 0)
			setSpacing(0)
			addWidget(this.oPropTitle)
			addWidget(this.oPropTable)
		}
		oPanel = new qWidget() { setLayout(oLayout) }
		return oPanel

	func createStructurePanel
		oStructTree = new qTreeWidget(NULL) {
			setColumnCount(2)
			setHeaderLabels(rptStringList([ "Structure", "" ]))
			setColumnWidth(0, 190)
			setItemClickedEvent(this.Method(:structureClicked))
		}
		return oStructTree

	func createFieldsPanel
		oFieldsTree = new qTreeWidget(NULL) {
			setColumnCount(2)
			setHeaderLabels(rptStringList([ "Data", "Expression" ]))
			setColumnWidth(0, 130)
			setItemDoubleClickedEvent(this.Method(:fieldDoubleClicked))
		}
		return oFieldsTree

	func refreshAll
		redraw()
		refreshProperties()
		refreshStructure()
		refreshFields()
		updateTitle()

	# Property rows
	#--------------------------------------------------------------------------

	func currentSchema
		if len(aSel) > 0 { return rptPropSchema(oTpl.elementType(aSel[1])) }
		if nBand > 0 { return rptBandSchema(oTpl.bandType(nBand)) }
		return rptReportSchema()

	func propValue cKey
		# The current value of a property (as stored/effective value)
		if len(aSel) > 0 { return oTpl.elementProp(aSel[1], cKey) }
		if nBand > 0 {
			if cKey = "height" { return oTpl.bandHeight(nBand) }
			return oTpl.bandProp(nBand, cKey, "")
		}
		if left(cKey, 2) = "p." { return oTpl.page(substr(cKey, 3)) }
		return oTpl.getValue(cKey)

	func selectionTitle
		if len(aSel) > 1 { return "" + len(aSel) + " elements selected" }
		if len(aSel) = 1 {
			cName = oTpl.elementProp(aSel[1], "name")
			cTitle = upper(left(oTpl.elementType(aSel[1]), 1)) + substr(oTpl.elementType(aSel[1]), 2)
			if cName != "" { cTitle += " : " + cName }
			return cTitle
		}
		if nBand > 0 { return oTpl.bandTitle(nBand) + " band" }
		return "Report : " + oTpl.getValue(:title)

	func refreshProperties
		if isstring(oPropTable) { return }
		aPropRows = currentSchema()
		aPropWidgets = []
		oPropTitle.setText(selectionTitle())
		oPropTable.blockSignals(true)
		oPropTable.clear()
		oPropTable.setRowCount(len(aPropRows))
		oPropTable.setColumnCount(2)
		oPropTable.setHorizontalHeaderLabels(rptStringList([ "Property", "Value" ]))
		nLenPropRows = len(aPropRows)
		for i = 1 to nLenPropRows {
			aRow = aPropRows[i]
			cKind = aRow[3]
			oLabel = new qTableWidgetItem(aRow[2])
			oLabel.setFlags(33)	# selectable + enabled (not editable)
			aPropWidgets + ""
			if cKind = "sec" {
				oLabel.setBackground(rptBrush("#cfd8dc"))
				oPropTable.setItem(i - 1, 0, oLabel)
				oValue = new qTableWidgetItem("")
				oValue.setFlags(32)
				oValue.setBackground(rptBrush("#cfd8dc"))
				oPropTable.setItem(i - 1, 1, oValue)
				loop
			}
			oPropTable.setItem(i - 1, 0, oLabel)
			value = propValue(aRow[1])
			switch cKind {
				case "bool"
					oBox = new qCheckBox(NULL) {
						setChecked(rptBool(value))
						setStateChangedEvent(this.Method(:propBoolChanged + "(" + i + ")"))
					}
					oPropTable.setCellWidget(i - 1, 1, oBox)
					aPropWidgets[i] = oBox
					oEmpty = new qTableWidgetItem("")
					oEmpty.setFlags(32)
					oPropTable.setItem(i - 1, 1, oEmpty)
				case "combo"
					oCombo = new qComboBox(NULL)
					for cOption in aRow[4] { oCombo.addItem(cOption, 0) }
					nIdx = find(aRow[4], rptStr(value))
					if nIdx > 0 { oCombo.setCurrentIndex(nIdx - 1) }
					oCombo.setCurrentIndexChangedEvent(this.Method(:propComboChanged + "(" + i + ")"))
					oPropTable.setCellWidget(i - 1, 1, oCombo)
					aPropWidgets[i] = oCombo
					oEmpty = new qTableWidgetItem("")
					oEmpty.setFlags(32)
					oPropTable.setItem(i - 1, 1, oEmpty)
				case "font"
					oCombo = new qComboBox(NULL)
					aFamilies = rptFontFamilies()
					for cFamily in aFamilies { oCombo.addItem(cFamily, 0) }
					nIdx = find(aFamilies, rptStr(value))
					if nIdx > 0 { oCombo.setCurrentIndex(nIdx - 1) }
					oCombo.setCurrentIndexChangedEvent(this.Method(:propFontChanged + "(" + i + ")"))
					oPropTable.setCellWidget(i - 1, 1, oCombo)
					aPropWidgets[i] = oCombo
					oEmpty = new qTableWidgetItem("")
					oEmpty.setFlags(32)
					oPropTable.setItem(i - 1, 1, oEmpty)
				case "color"
					oValue = new qTableWidgetItem(rptStr(value))
					if rptStr(value) != "" {
						oValue.setBackground(rptBrush(value))
						aRGB = rptColorToRGB(value)
						if aRGB[1] + aRGB[2] + aRGB[3] < 380 {
							oValue.setForeground(rptBrush("#ffffff"))
						}
					}
					oPropTable.setItem(i - 1, 1, oValue)
				case "num"
					oPropTable.setItem(i - 1, 1, new qTableWidgetItem(rptStr(rptRound(rptNum(value), 2))))
				else
					oPropTable.setItem(i - 1, 1, new qTableWidgetItem(rptStr(value)))
			}
		}
		oPropTable.blockSignals(false)

	func rowKind nRow
		# nRow is 0 based (table row)
		return aPropRows[nRow + 1][3]

	# Applying changes
	#--------------------------------------------------------------------------

	func propCellChanged
		nRow = oPropTable.currentRow()
		if nRow < 0 or nRow >= len(aPropRows) { return }
		if oPropTable.currentColumn() != 1 { return }
		cKind = rowKind(nRow)
		oItem = oPropTable.item(nRow, 1)
		cText = oItem.text()
		applyProperty(aPropRows[nRow + 1][1], cText, cKind)

	func propBoolChanged nRow
		oBox = aPropWidgets[nRow]
		nValue = 0
		if oBox.isChecked() { nValue = 1 }
		applyProperty(aPropRows[nRow][1], nValue, "bool")

	func propComboChanged nRow
		oCombo = aPropWidgets[nRow]
		applyProperty(aPropRows[nRow][1], oCombo.currentText(), "combo")
		if left(aPropRows[nRow][1], 2) = "p." { deferRefresh() }

	func propFontChanged nRow
		oCombo = aPropWidgets[nRow]
		applyProperty(aPropRows[nRow][1], oCombo.currentText(), "font")

	func propCellDoubleClicked
		nRow = oPropTable.currentRow()
		if nRow < 0 or nRow >= len(aPropRows) or oPropTable.currentColumn() != 1 { return }
		aRow = aPropRows[nRow + 1]
		cKey = aRow[1]
		switch aRow[3] {
			case "color"
				cOld = rptStr(propValue(cKey))
				cNew = rptPickColor(cOld)
				if cNew != cOld {
					applyProperty(cKey, cNew, "color")
					deferRefresh()
				}
			case "memo"
				aResult = memoDialog("Edit " + aRow[2], rptStr(propValue(cKey)))
				if aResult[1] {
					applyProperty(cKey, aResult[2], "memo")
					deferRefresh()
				}
			case "expr"
				aResult = memoDialog("Edit " + aRow[2], rptStr(propValue(cKey)))
				if aResult[1] {
					applyProperty(cKey, aResult[2], "expr")
					deferRefresh()
				}
			case "file"
				cFileName = chooseImageFile()
				if cFileName != "" {
					applyProperty(cKey, cFileName, "file")
					deferRefresh()
				}
			case "combo-edit"
				nOptionRow = nRow + 1
				aOptionList = aRow[4]
				oMenu = new qMenu(NULL)
				nLenOptionList = len(aOptionList)
				for i = 1 to nLenOptionList {
					cCaption = aOptionList[i]
					if cCaption = "" { cCaption = "(none)" }
					oAction = new qAction(oMenu) {
						setText(cCaption)
						setClickEvent(this.Method(:optionChosen + "(" + i + ")"))
					}
					oMenu.addAction(oAction)
				}
				oCur = new qCursor()
				oMenu.exec(oCur.pos())
		}

	func optionChosen nIndex
		applyProperty(aPropRows[nOptionRow][1], aOptionList[nIndex], "combo-edit")
		deferRefresh()

	func deferRefresh
		# Rebuild the property table after the current event is finished
		oRefreshTimer = new qTimer(NULL) {
			setInterval(10)
			setSingleShot(true)
			setTimeoutEvent(this.Method(:refreshProperties))
			start()
		}

	func convertValue value, cKind
		switch cKind {
			case "num"	return rptRound(rptNum(value), 2)
			case "bool"	return rptBool(value)
		}
		return value

	func applyProperty cKey, value, cKind
		value = convertValue(value, cKind)
		if cKind = "bool" { if value { value = 1 else value = 0 } }
		if len(aSel) > 0 {
			lChanged = false
			for nID in aSel {
				cType = oTpl.elementType(nID)
				if not rptHasKey(rptElementDefaults(cType), cKey) { loop }
				if oTpl.elementProp(nID, cKey) = value and
				   isnumber(oTpl.elementProp(nID, cKey)) = isnumber(value) { loop }
				if not lChanged { pushUndo() lChanged = true }
				oTpl.setElementProp(nID, cKey, value)
			}
			if lChanged {
				redraw()
				if cKey = "name" or cKey = "text" { refreshStructure() }
				if cKey = "name" and len(aSel) = 1 and oTpl.nameInUse(value, aSel[1]) {
					MsgInfo(C_APP_NAME, "Another element already has the name " + value + nl + "Names are only labels, but unique names are easier to find in the Report Structure")
				}
			}
		elseif nBand > 0
			pushUndo()
			if cKey = "height" {
				oTpl.setBandHeight(nBand, rptMax(value, 1))
			else
				oTpl.setBandProp(nBand, cKey, value)
			}
			redraw()
			refreshStructure()
		else
			pushUndo()
			if left(cKey, 2) = "p." {
				applyPageProperty(substr(cKey, 3), value)
			else
				oTpl.setValue(cKey, value)
			}
			redraw()
			updateTitle()
			refreshFields()
		}

	func applyPageProperty cKey, value
		switch cKey {
			case "size"
				oTpl.setPaper(value, oTpl.page(:orientation))
			case "orientation"
				oTpl.setPaper(oTpl.page(:size), value)
			case "width"
				oTpl.setPage(:width, rptMax(value, 20))
				oTpl.setPage(:size, "Custom")
			case "height"
				oTpl.setPage(:height, rptMax(value, 20))
				oTpl.setPage(:size, "Custom")
			else
				oTpl.setPage(cKey, rptMax(value, 0))
		}

	# Element content editing (double click on the canvas)
	#--------------------------------------------------------------------------

	func editElementContent
		if len(aSel) != 1 { return }
		nID = aSel[1]
		cType = oTpl.elementType(nID)
		switch cType {
			case C_EL_TEXT
				aResult = memoDialog("Edit text", rptStr(oTpl.elementProp(nID, "text")))
				if aResult[1] {
					pushUndo()
					oTpl.setElementProp(nID, "text", aResult[2])
					refreshAll()
				}
			case C_EL_BARCODE
				aResult = memoDialog("Barcode data", rptStr(oTpl.elementProp(nID, "data")))
				if aResult[1] {
					pushUndo()
					oTpl.setElementProp(nID, "data", aResult[2])
					refreshAll()
				}
			case C_EL_IMAGE
				cFileName = chooseImageFile()
				if cFileName != "" {
					pushUndo()
					oTpl.setElementProp(nID, "source", cFileName)
					refreshAll()
				}
		}

	# Structure tree
	#--------------------------------------------------------------------------

	func refreshStructure
		if isstring(oStructTree) { return }
		oStructTree.blockSignals(true)
		oStructTree.clear()
		oRoot = new qTreeWidgetItem()
		oRoot.setText(0, oTpl.getValue(:title))
		oRoot.setText(1, "report")
		oStructTree.addTopLevelItem(oRoot)
		for b = 1 to oTpl.bandCount() {
			oBandItem = new qTreeWidgetItem()
			oBandItem.setText(0, oTpl.bandTitle(b) + "  (" + rptRound(oTpl.bandHeight(b), 1) + " mm)")
			oBandItem.setText(1, "band:" + b)
			oRoot.addChild(oBandItem)
			for nID in oTpl.elementIDs(b) {
				oEl = new qTreeWidgetItem()
				cCaption = oTpl.elementType(nID)
				cName = oTpl.elementProp(nID, "name")
				if cName != "" { cCaption = cName }
				if oTpl.elementType(nID) = C_EL_TEXT and cName = "" {
					cCaption = "text : " + left(oTpl.elementProp(nID, "text"), 24)
				}
				oEl.setText(0, cCaption)
				oEl.setText(1, "el:" + nID)
				oBandItem.addChild(oEl)
			}
			oBandItem.setExpanded(true)
		}
		oRoot.setExpanded(true)
		oStructTree.blockSignals(false)

	func structureClicked
		oItem = oStructTree.currentItem()
		cToken = oItem.text(1)
		if left(cToken, 3) = "el:" {
			selectOnly(number(substr(cToken, 4)))
		elseif left(cToken, 5) = "band:"
			clearSelection()
			nBand = number(substr(cToken, 6))
		else
			clearSelection()
			nBand = 0
		}
		redraw()
		refreshProperties()

	# Data fields tree
	#--------------------------------------------------------------------------

	func allDataSetNames
		# Schema data sets + sample data sets
		aNames = oTpl.dataSetNames()
		for aDS in aSampleDS {
			if find(aNames, aDS[:name]) = 0 { aNames + aDS[:name] }
		}
		return aNames

	func dataSetFields cName
		aFields = oTpl.fieldNames(cName)
		if len(aFields) > 0 { return aFields }
		for aDS in aSampleDS {
			if lower(aDS[:name]) = lower(cName) { return aDS[:fields] }
		}
		return []

	func refreshFields
		if isstring(oFieldsTree) { return }
		oFieldsTree.clear()
		cMain = oTpl.getValue(:dataset)
		for cName in allDataSetNames() {
			oDS = new qTreeWidgetItem()
			oDS.setText(0, cName)
			if lower(cName) = lower(cMain) { oDS.setText(1, "(main data set)") }
			oFieldsTree.addTopLevelItem(oDS)
			for cField in dataSetFields(cName) {
				oField = new qTreeWidgetItem()
				oField.setText(0, cField)
				if lower(cName) = lower(cMain) or cMain = "" {
					oField.setText(1, "{" + cField + "}")
				else
					oField.setText(1, "{" + cName + "." + cField + "}")
				}
				oDS.addChild(oField)
			}
			oDS.setExpanded(true)
		}
		oParams = new qTreeWidgetItem()
		oParams.setText(0, "Parameters")
		oFieldsTree.addTopLevelItem(oParams)
		for cParam in oTpl.paramNames() {
			oItem = new qTreeWidgetItem()
			oItem.setText(0, cParam)
			oItem.setText(1, "{@" + cParam + "}")
			oParams.addChild(oItem)
		}
		oParams.setExpanded(true)
		oSys = new qTreeWidgetItem()
		oSys.setText(0, "System variables")
		oFieldsTree.addTopLevelItem(oSys)
		for cVar in [ "page", "pages", "row", "grouprow", "recordcount", "date", "time", "now", "title" ] {
			oItem = new qTreeWidgetItem()
			oItem.setText(0, cVar)
			oItem.setText(1, "{#" + cVar + "}")
			oSys.addChild(oItem)
		}
		oFns = new qTreeWidgetItem()
		oFns.setText(0, "Aggregates")
		oFieldsTree.addTopLevelItem(oFns)
		for cFn in [ "sum(field)", "count()", "avg(field)", "min(field)", "max(field)",
			     'sum(field,"report")', 'sum(field,"page")', 'sum(field,"group")' ] {
			oItem = new qTreeWidgetItem()
			oItem.setText(0, cFn)
			oItem.setText(1, "{" + cFn + "}")
			oFns.addChild(oItem)
		}

	func fieldDoubleClicked
		oItem = oFieldsTree.currentItem()
		cToken = oItem.text(1)
		if left(cToken, 1) != "{" { return }
		insertTextElement(cToken)

	func insertTextElement cText
		# Add a text element with the given text to the active band, next to the existing elements
		nTarget = activeBand()
		nNextX = 0
		for nID in oTpl.elementIDs(nTarget) {
			nRight = oTpl.elementProp(nID, "x") + oTpl.elementProp(nID, "w") + 1
			if nRight > nNextX { nNextX = nRight }
		}
		nWidth = 35
		if nNextX + nWidth > oTpl.contentWidth() { nNextX = 0 }
		pushUndo()
		nNew = oTpl.addElementTo(nTarget, C_EL_TEXT, [ :x = nNextX, :y = 0.5, :w = nWidth,
			:h = rptMax(oTpl.bandHeight(nTarget) - 1, 4), :text = cText,
			:name = oTpl.uniqueName("text") ])
		selectOnly(nNew)
		refreshAll()

	func updateTitle
		# Window title - implemented by the window layer
		return
