/*
**	Project : Ring Report Designer
**	File    : designer/ddialogs.ring
**	Purpose : Dialogs - text editor, groups, data sets & parameters, context menu, about
*/

class DesignerDialogs from DesignerActions

	oDlg         = NULL
	oDlgEdit     = NULL
	oDlgCombo    = NULL
	oDlgList     = NULL
	oDlgTable1   = NULL
	oDlgTable2   = NULL
	oDlgTable3   = NULL		# the rows of the sample data window
	oDlgText     = NULL		# the same rows as a Ring list
	oDlgInfo     = NULL
	nViewMaxRows = 1000		# the rows that the window shows
	aViewDS      = []		# the data sets of the sample data window
	nCtxX        = 0
	nCtxY        = 0

	# Dialog helpers
	#--------------------------------------------------------------------------

	func newDialog cTitle, nWidth, nHeight
		oDlg = new qDialog(NULL) {
			setWindowTitle(cTitle)
			resize(nWidth, nHeight)
		}
		return oDlg

	func okCancelButtons
		# A horizontal layout with OK / Cancel buttons
		oOK = new qPushButton(NULL) {
			setText("OK")
			setClickEvent(this.Method(:dialogOK))
		}
		oCancel = new qPushButton(NULL) {
			setText("Cancel")
			setClickEvent(this.Method(:dialogCancel))
		}
		oButtons = new qHBoxLayout() {
			addStretch(1)
			addWidget(oOK)
			addWidget(oCancel)
		}
		return oButtons

	func dialogOK
		oDlg.accept()

	func dialogCancel
		oDlg.reject()

	# Text / expression editor
	#--------------------------------------------------------------------------

	func tokenList
		# Expressions that can be inserted in a text
		aTokens = []
		cMain = oTpl.getValue(:dataset)
		for cName in allDataSetNames() {
			for cField in dataSetFields(cName) {
				if lower(cName) = lower(cMain) or cMain = "" {
					aTokens + ( "{" + cField + "}" )
				else
					aTokens + ( "{" + cName + "." + cField + "}" )
				}
			}
		}
		for cParam in oTpl.paramNames() { aTokens + ( "{@" + cParam + "}" ) }
		for cVar in [ "page", "pages", "row", "date", "time", "now" ] { aTokens + ( "{#" + cVar + "}" ) }
		for cFn in [ "sum(x)", "count()", "avg(x)", "min(x)", "max(x)", 'format(x,"#,##0.00")',
			     "iif(cond,a,b)", "upper(x)", "round(x,2)" ] {
			aTokens + ( "{" + cFn + "}" )
		}
		return aTokens

	func memoDialog cTitle, cInitial
		# Returns [ accepted, text ]
		newDialog(cTitle, 560, 380)
		oDlgEdit = new qPlainTextEdit(NULL) { setPlainText(cInitial) }
		oDlgCombo = new qComboBox(NULL)
		for cToken in tokenList() { oDlgCombo.addItem(cToken, 0) }
		oInsert = new qPushButton(NULL) {
			setText("Insert")
			setClickEvent(this.Method(:memoInsert))
		}
		oHelp = new qLabel(NULL) {
			setText('Use {field}, {@parameter}, {#page}, {sum(field)}, {format(field,"0.00")} ...  Use {{ for a literal {')
			setWordWrap(true)
			setStyleSheet("color: #607d8b;")
		}
		oTop = new qHBoxLayout() {
			addWidget(this.oDlgCombo)
			addWidget(oInsert)
		}
		# Rich text : buttons that wrap the selection in tags
		oRichBar = new qHBoxLayout()
		lRich = false
		if len(aSel) = 1 {
			if oTpl.elementType(aSel[1]) = C_EL_TEXT and rptNum(oTpl.elementProp(aSel[1], "rich")) != 0 { lRich = true }
		}
		if lRich {
			for aBtn in [ [ "B", "richBold" ], [ "I", "richItalic" ], [ "U", "richUnderline" ], [ "Color...", "richColor" ],
				      [ "Size...", "richSize" ], [ "Line break", "richBreak" ] ] {
				oRichBar.addWidget(new qPushButton(NULL) {
					setText(aBtn[1])
					setClickEvent(this.Method(aBtn[2]))
				})
			}
			oRichBar.addStretch(1)
			oHelp.setTextFormat(0)
			oHelp.setText("Rich text : select a part of the text and use the buttons, or type tags : <b>bold</b> <i>italic</i> <u>underline</u> " +
				'<font color="#c62828" size="14">colored</font> <br>. Write &lt; for a literal <. ' +
				"Fields : {field}, {@parameter}, {#page}")
		}
		oLayout = new qVBoxLayout() {
			addLayout(oTop)
			addLayout(oRichBar)
			addWidget(this.oDlgEdit)
			addWidget(oHelp)
			addLayout(this.okCancelButtons())
		}
		oDlg.setLayout(oLayout)
		lOK = ( oDlg.exec() = 1 )
		return [ lOK, oDlgEdit.toPlainText() ]

	func richWrap cOpen, cClose
		cSelected = oDlgEdit.textCursor().selectedText()
		oDlgEdit.insertPlainText(cOpen + cSelected + cClose)
		oDlgEdit.setFocus(0)

	func richBold
		richWrap("<b>", "</b>")

	func richItalic
		richWrap("<i>", "</i>")

	func richUnderline
		richWrap("<u>", "</u>")

	func richBreak
		oDlgEdit.insertPlainText("<br>")
		oDlgEdit.setFocus(0)

	func richColor
		cColor = rptPickColor("#c62828")
		richWrap('<font color="' + cColor + '">', "</font>")

	func richSize
		cSize = InputBox("Font size", "Size in points:")
		if isnull(cSize) or trim(cSize) = "" { return }
		richWrap('<font size="' + trim(cSize) + '">', "</font>")

	func memoInsert
		oDlgEdit.insertPlainText(oDlgCombo.currentText())
		oDlgEdit.setFocus(0)

	func listChoiceDialog cTitle, cLabel, aItems
		# Returns [ accepted, selected text ]
		newDialog(cTitle, 340, 130)
		oDlgCombo = new qComboBox(NULL)
		for cItem in aItems { oDlgCombo.addItem(cItem, 0) }
		oLayout = new qVBoxLayout() {
			addWidget(new qLabel(NULL) { setText(cLabel) })
			addWidget(this.oDlgCombo)
			addLayout(this.okCancelButtons())
		}
		oDlg.setLayout(oLayout)
		lOK = ( oDlg.exec() = 1 )
		return [ lOK, oDlgCombo.currentText() ]

	# Groups
	#--------------------------------------------------------------------------

	func groupsDialog
		newDialog("Report Groups", 460, 320)
		oDlgList = new qListWidget(NULL)
		fillGroupsList()
		oAdd = new qPushButton(NULL) {
			setText("Add...")
			setClickEvent(this.Method(:groupAdd))
		}
		oEditBtn = new qPushButton(NULL) {
			setText("Edit...")
			setClickEvent(this.Method(:groupEdit))
		}
		oRemove = new qPushButton(NULL) {
			setText("Remove")
			setClickEvent(this.Method(:groupRemove))
		}
		oUpBtn = new qPushButton(NULL) {
			setText("Move up")
			setClickEvent(this.Method(:groupUp))
		}
		oDownBtn = new qPushButton(NULL) {
			setText("Move down")
			setClickEvent(this.Method(:groupDown))
		}
		oClose = new qPushButton(NULL) {
			setText("Close")
			setClickEvent(this.Method(:dialogOK))
		}
		oSide = new qVBoxLayout() {
			addWidget(oAdd)
			addWidget(oEditBtn)
			addWidget(oRemove)
			addWidget(oUpBtn)
			addWidget(oDownBtn)
			addStretch(1)
			addWidget(oClose)
		}
		oHelp = new qLabel(NULL) {
			setText("Each group adds a Group Header and a Group Footer band. " +
				"The records are sorted by the group expressions.")
			setWordWrap(true)
			setStyleSheet("color: #607d8b;")
		}
		oMain = new qHBoxLayout() {
			addWidget(this.oDlgList)
			addLayout(oSide)
		}
		oLayout = new qVBoxLayout() {
			addLayout(oMain)
			addWidget(oHelp)
		}
		oDlg.setLayout(oLayout)
		oDlg.exec()
		refreshAll()

	func fillGroupsList
		oDlgList.clear()
		for i = 1 to oTpl.groupCount() {
			aGroup = oTpl.aData[:groups][i]
			cText = "" + i + " : " + aGroup[:expr]
			if aGroup[:newpage] { cText += "   (new page)" }
			if rptGet(aGroup, "restart", 0) { cText += "   (restart page numbers)" }
			if rptGet(aGroup, "keep", 0) { cText += "   (keep together)" }
			if rptGet(aGroup, "desc", 0) { cText += "   (descending)" }
			if rptGet(aGroup, "repeat", 0) { cText += "   (repeat header)" }
			if rptGet(aGroup, "summary", 0) { cText += "   (summary only)" }
			oDlgList.addItem(cText)
		}

	func groupAdd
		cExpr = InputBox("New group", "Group expression (field name or expression):")
		if isnull(cExpr) or trim(cExpr) = "" { return }
		pushUndo()
		oTpl.addGroup("group" + (oTpl.groupCount() + 1), trim(cExpr))
		fillGroupsList()

	func groupEdit
		nRow = oDlgList.currentRow() + 1
		if nRow < 1 { return }
		aGroup = oTpl.aData[:groups][nRow]
		oGroupDlg = oDlg
		oEdit = new qDialog(NULL) {
			setWindowTitle("Group " + nRow)
			resize(520, 360)
		}
		oDlg = oEdit
		oExpr = new qLineEdit(NULL) { setText(aGroup[:expr]) }
		oNewPage = new qCheckBox(NULL) {
			setText("Start every group on a new page")
			setChecked(rptGet(aGroup, "newpage", 0) != 0)
		}
		oRestart = new qCheckBox(NULL) {
			setText("Restart page numbers at every group (#page, #pages count inside the group)")
			setChecked(rptGet(aGroup, "restart", 0) != 0)
		}
		oKeep = new qCheckBox(NULL) {
			setText("Keep the group on one page when it fits on a page (moves to the next page otherwise)")
			setChecked(rptGet(aGroup, "keep", 0) != 0)
		}
		oDesc = new qCheckBox(NULL) {
			setText("Sort the groups in descending order")
			setChecked(rptGet(aGroup, "desc", 0) != 0)
		}
		oRepeat = new qCheckBox(NULL) {
			setText("Repeat the group header at the top of every page the group continues on")
			setChecked(rptGet(aGroup, "repeat", 0) != 0)
		}
		oSummary = new qCheckBox(NULL) {
			setText("Summary only : hide the detail rows (totals and group bands are kept)")
			setChecked(rptGet(aGroup, "summary", 0) != 0)
		}
		oMinRows = new qLineEdit(NULL) { setText("" + rptGet(aGroup, "minrows", 1)) }
		oLayout = new qVBoxLayout() {
			addWidget(new qLabel(NULL) { setText("Group expression :") })
			addWidget(this.oExpr)
			addWidget(this.oNewPage)
			addWidget(this.oRestart)
			addWidget(this.oKeep)
			addWidget(this.oDesc)
			addWidget(this.oRepeat)
			addWidget(this.oSummary)
			addWidget(new qLabel(NULL) { setText("Minimum detail rows kept with the group header (widow control) :") })
			addWidget(this.oMinRows)
			addStretch(1)
			addLayout(this.okCancelButtons())
		}
		oEdit.setLayout(oLayout)
		lOK = ( oEdit.exec() = 1 )
		oDlg = oGroupDlg
		if not lOK { return }
		cExpr = trim(oExpr.text())
		if cExpr = "" { return }
		pushUndo()
		oTpl.aData[:groups][nRow][:expr] = cExpr
		oTpl.aData[:groups][nRow][:newpage] = groupFlag(oNewPage.isChecked())
		oTpl.aData[:groups][nRow][:restart] = groupFlag(oRestart.isChecked())
		oTpl.aData[:groups][nRow][:keep] = groupFlag(oKeep.isChecked())
		oTpl.aData[:groups][nRow][:desc] = groupFlag(oDesc.isChecked())
		oTpl.aData[:groups][nRow][:repeat] = groupFlag(oRepeat.isChecked())
		oTpl.aData[:groups][nRow][:summary] = groupFlag(oSummary.isChecked())
		nMin = floor(0 + trim(oMinRows.text()))
		if nMin < 1 { nMin = 1 }
		oTpl.aData[:groups][nRow][:minrows] = nMin
		oTpl.lModified = true
		fillGroupsList()

	func groupFlag lValue
		if lValue { return 1 }
		return 0

	func groupUp
		groupMove(-1)

	func groupDown
		groupMove(1)

	func groupMove nDir
		nRow = oDlgList.currentRow() + 1
		if nRow < 1 { return }
		pushUndo()
		if oTpl.moveGroup(nRow, nDir) {
			fillGroupsList()
			oDlgList.setCurrentRow(nRow + nDir - 1)
			redraw()
		}

	func groupRemove
		nRow = oDlgList.currentRow() + 1
		if nRow < 1 { return }
		if confirmMsg("Remove group", "Remove the group and its header/footer bands ?") = 0 { return }
		pushUndo()
		oTpl.removeGroup(nRow)
		clearSelection()
		nBand = 0
		fillGroupsList()

	# Conditional formatting : rules of the selected element
	#--------------------------------------------------------------------------

	func rulesDialog
		if len(aSel) != 1 {
			MsgInfo(C_APP_NAME, "Select one element first")
			return
		}
		nRuleEl = aSel[1]
		newDialog("Conditional Formatting", 560, 340)
		oDlgList = new qListWidget(NULL)
		fillRulesList()
		oAdd = new qPushButton(NULL) {
			setText("Add...")
			setClickEvent(this.Method(:ruleAdd))
		}
		oEditBtn = new qPushButton(NULL) {
			setText("Edit...")
			setClickEvent(this.Method(:ruleEdit))
		}
		oRemove = new qPushButton(NULL) {
			setText("Remove")
			setClickEvent(this.Method(:ruleRemove))
		}
		oUp = new qPushButton(NULL) {
			setText("Move up")
			setClickEvent(this.Method(:ruleUp))
		}
		oClose = new qPushButton(NULL) {
			setText("Close")
			setClickEvent(this.Method(:dialogOK))
		}
		oSide = new qVBoxLayout() {
			addWidget(oAdd)
			addWidget(oEditBtn)
			addWidget(oRemove)
			addWidget(oUp)
			addStretch(1)
			addWidget(oClose)
		}
		oHelp = new qLabel(NULL) {
			setText("Rules are tested in order, the first true condition formats the element. " +
				"Condition : an expression such as  balance < 0  or  status = 'Late'. " +
				"Style : property=value pairs separated by ;  for example  color=#c62828; bold=1; fill=#ffebee")
			setWordWrap(true)
			setStyleSheet("color: #607d8b;")
		}
		oMain = new qHBoxLayout() {
			addWidget(this.oDlgList)
			addLayout(oSide)
		}
		oLayout = new qVBoxLayout() {
			addLayout(oMain)
			addWidget(oHelp)
		}
		oDlg.setLayout(oLayout)
		oDlg.exec()
		refreshAll()

	func elementRules
		aRules = oTpl.elementProp(nRuleEl, "rules")
		if not islist(aRules) { return [] }
		return aRules

	func fillRulesList
		oDlgList.clear()
		for aRule in elementRules() {
			oDlgList.addItem("if  " + rptGet(aRule, "when", "") + "   ->   " + rptGet(aRule, "set", ""))
		}

	func storeRules aRules
		pushUndo()
		oTpl.setElementProp(nRuleEl, "rules", aRules)
		fillRulesList()

	func ruleAdd
		cWhen = InputBox("New rule", "Condition (expression, e.g. balance < 0):")
		if isnull(cWhen) or trim(cWhen) = "" { return }
		cSet = InputBox("New rule", "Style (property=value; ...) e.g. color=#c62828; bold=1; fill=#ffebee")
		if isnull(cSet) or trim(cSet) = "" { return }
		aRules = elementRules()
		aRules + [ [ "when", trim(cWhen) ], [ "set", trim(cSet) ] ]
		storeRules(aRules)

	func ruleEdit
		nRow = oDlgList.currentRow() + 1
		if nRow < 1 { return }
		aRules = elementRules()
		cWhen = InputBox("Edit rule", "Condition (current : " + rptGet(aRules[nRow], "when", "") + "):")
		if isnull(cWhen) or trim(cWhen) = "" { return }
		cSet = InputBox("Edit rule", "Style (current : " + rptGet(aRules[nRow], "set", "") + "):")
		if isnull(cSet) or trim(cSet) = "" { return }
		aRules[nRow] = [ [ "when", trim(cWhen) ], [ "set", trim(cSet) ] ]
		storeRules(aRules)

	func ruleRemove
		nRow = oDlgList.currentRow() + 1
		if nRow < 1 { return }
		aRules = elementRules()
		del(aRules, nRow)
		storeRules(aRules)

	func ruleUp
		nRow = oDlgList.currentRow() + 1
		if nRow < 2 { return }
		aRules = elementRules()
		aTemp = aRules[nRow]
		aRules[nRow] = aRules[nRow - 1]
		aRules[nRow - 1] = aTemp
		storeRules(aRules)
		oDlgList.setCurrentRow(nRow - 2)

	# Data sets and parameters
	#--------------------------------------------------------------------------

	func dataDialog
		newDialog("Data Sets and Parameters", 640, 480)
		oDlgTable1 = new qTableWidget(NULL) {
			setColumnCount(2)
			setHorizontalHeaderLabels(rptStringList([ "Data set name", "Fields (comma separated)" ]))
			setColumnWidth(0, 150)
			horizontalHeader().setStretchLastSection(true)
		}
		aNames = oTpl.dataSetNames()
		oDlgTable1.setRowCount(len(aNames))
		nLenNames3 = len(aNames)
		for i = 1 to nLenNames3 {
			oDlgTable1.setItem(i - 1, 0, new qTableWidgetItem(aNames[i]))
			oDlgTable1.setItem(i - 1, 1, new qTableWidgetItem(rptJoin(oTpl.fieldNames(aNames[i]), ", ")))
		}
		oDlgTable2 = new qTableWidget(NULL) {
			setColumnCount(2)
			setHorizontalHeaderLabels(rptStringList([ "Parameter name", "Default value" ]))
			setColumnWidth(0, 150)
			horizontalHeader().setStretchLastSection(true)
		}
		aParams = oTpl.aData[:params]
		oDlgTable2.setRowCount(len(aParams))
		nLenParams = len(aParams)
		for i = 1 to nLenParams {
			oDlgTable2.setItem(i - 1, 0, new qTableWidgetItem(aParams[i][:name]))
			oDlgTable2.setItem(i - 1, 1, new qTableWidgetItem(rptStr(aParams[i][:default])))
		}
		oAddDS = new qPushButton(NULL) {
			setText("Add data set")
			setClickEvent(this.Method(:dataAddRow + "(1)"))
		}
		oDelDS = new qPushButton(NULL) {
			setText("Remove")
			setClickEvent(this.Method(:dataRemoveRow + "(1)"))
		}
		oAddP = new qPushButton(NULL) {
			setText("Add parameter")
			setClickEvent(this.Method(:dataAddRow + "(2)"))
		}
		oDelP = new qPushButton(NULL) {
			setText("Remove")
			setClickEvent(this.Method(:dataRemoveRow + "(2)"))
		}
		oBar1 = new qHBoxLayout() {
			addWidget(oAddDS)
			addWidget(oDelDS)
			addStretch(1)
		}
		oBar2 = new qHBoxLayout() {
			addWidget(oAddP)
			addWidget(oDelP)
			addStretch(1)
		}
		oHelp = new qLabel(NULL) {
			setText("The field names are used by the designer (field list, quick report). " +
				"The application passes the real data using Report.setData().")
			setWordWrap(true)
			setStyleSheet("color: #607d8b;")
		}
		oLayout = new qVBoxLayout() {
			addWidget(new qLabel(NULL) { setText("Data sets") })
			addWidget(this.oDlgTable1)
			addLayout(oBar1)
			addWidget(new qLabel(NULL) { setText("Parameters") })
			addWidget(this.oDlgTable2)
			addLayout(oBar2)
			addWidget(oHelp)
			addLayout(this.okCancelButtons())
		}
		oDlg.setLayout(oLayout)
		if oDlg.exec() = 1 { applyDataDialog() }

	func dataAddRow nTable
		if nTable = 1 { oTable = oDlgTable1 else oTable = oDlgTable2 }
		nRow = oTable.rowCount()
		oTable.setRowCount(nRow + 1)
		oTable.setItem(nRow, 0, new qTableWidgetItem(""))
		oTable.setItem(nRow, 1, new qTableWidgetItem(""))

	func dataRemoveRow nTable
		if nTable = 1 { oTable = oDlgTable1 else oTable = oDlgTable2 }
		nRow = oTable.currentRow()
		if nRow >= 0 { oTable.removeRow(nRow) }

	func applyDataDialog
		pushUndo()
		oTpl.aData[:datasets] = []
		for i = 0 to oDlgTable1.rowCount() - 1 {
			cName = trim(oDlgTable1.item(i, 0).text())
			if cName != "" {
				oTpl.aData[:datasets] + [ :name = cName, :fields = rptSplitCSV(oDlgTable1.item(i, 1).text()) ]
			}
		}
		oTpl.aData[:params] = []
		for i = 0 to oDlgTable2.rowCount() - 1 {
			cName = trim(oDlgTable2.item(i, 0).text())
			if cName != "" {
				oTpl.aData[:params] + [ :name = cName, :default = oDlgTable2.item(i, 1).text() ]
			}
		}
		oTpl.lModified = true
		refreshAll()

	# Sample data window : the rows that the preview uses (read only)
	#--------------------------------------------------------------------------

	func sampleDataDialog
		aViewDS = buildSampleDataSets()
		if len(aViewDS) = 0 {
			MsgInfo(C_APP_NAME, "There is no data set yet. Define one in Report > Data Sets, or load sample data with File > Load Sample Data")
			return
		}
		newDialog("Sample Data", 760, 520)
		oDlgCombo = new qComboBox(NULL)
		for aDS in aViewDS { oDlgCombo.addItem(aDS[:name], 0) }
		oDlgCombo.setCurrentIndexChangedEvent(this.Method(:viewDataSet))
		oDlgInfo = new qLabel(NULL) { setStyleSheet("color: #607d8b;") setWordWrap(true) }
		oDlgTable3 = new qTableWidget(NULL) {
			setEditTriggers(0)
			horizontalHeader().setStretchLastSection(true)
		}
		oDlgText = new qPlainTextEdit(NULL) { setReadOnly(true) }
		oTabs = new qTabWidget(NULL)
		oTabs.addTab(oDlgTable3, "Table")
		oTabs.addTab(oDlgText, "Ring list")
		oCopy = new qPushButton(NULL) {
			setText("Copy as Ring list")
			setClickEvent(this.Method(:copyViewText))
		}
		oClose = new qPushButton(NULL) {
			setText("Close")
			setClickEvent(this.Method(:dialogOK))
		}
		oButtons = new qHBoxLayout() {
			addWidget(oCopy)
			addStretch(1)
			addWidget(oClose)
		}
		oLayout = new qVBoxLayout() {
			addWidget(this.oDlgCombo)
			addWidget(this.oDlgInfo)
			addWidget(oTabs)
			addLayout(oButtons)
		}
		oDlg.setLayout(oLayout)
		viewDataSet()
		oDlg.exec()

	func viewDataSet
		nIdx = oDlgCombo.currentIndex() + 1
		if nIdx < 1 or nIdx > len(aViewDS) { return }
		aDS = aViewDS[nIdx]
		aFields = aDS[:fields]
		aRows = aDS[:rows]
		nLenFields = len(aFields)
		nRows = len(aRows)
		nShown = rptMin(nRows, nViewMaxRows)
		cSource = "loaded from the sample data file"
		if not viewIsLoaded(aDS[:name]) {
			cSource = "generated from the field names : no sample data file is loaded for this data set"
		}
		cInfo = cSource + " - " + nRows + " rows, " + nLenFields + " fields (the preview uses these rows)"
		if nShown < nRows { cInfo += ". The table shows the first " + nShown + " rows" }
		oDlgInfo.setText(cInfo)
		oDlgTable3.clear()
		oDlgTable3.setColumnCount(nLenFields)
		oDlgTable3.setRowCount(nShown)
		oDlgTable3.setHorizontalHeaderLabels(rptStringList(aFields))
		for r = 1 to nShown {
			for c = 1 to nLenFields {
				oDlgTable3.setItem(r - 1, c - 1, new qTableWidgetItem(viewCell(aDS, aRows[r], c)))
			}
		}
		oDlgText.setPlainText("aSampleData = " + rptCodeValue([ [ aDS[:name], aRows ] ], 0))

	func viewIsLoaded cName
		for aDS in aSampleDS {
			if lower(aDS[:name]) = lower(cName) { return true }
		}
		return false

	func viewCell aDS, aRow, nField
		# The text of one value of a row (a list row has the values in the order of the fields, a hash row has pairs)
		if not islist(aRow) { return rptStr(aRow) }
		if aDS[:kind] = 2 {
			xValue = rptGet(aRow, aDS[:fields][nField], "")
		else
			xValue = ""
			if nField <= len(aRow) { xValue = aRow[nField] }
		}
		if islist(xValue) { return "[ " + len(xValue) + " rows ]" }
		return rptStr(xValue)

	func copyViewText
		oDlgText.selectAll()
		oDlgText.copy()
		showStatus("The rows of the data set are copied as a Ring list")

	# Quick report
	#--------------------------------------------------------------------------

	func quickReportDialog
		aNames = allDataSetNames()
		if len(aNames) = 0 {
			MsgInfo(C_APP_NAME, "Define a data set first (Report > Data Sets) or load sample data")
			return
		}
		aResult = listChoiceDialog("Quick Report", "Create a tabular layout from the data set :", aNames)
		if aResult[1] { quickReport(aResult[2]) }

	# Context menu of the canvas
	#--------------------------------------------------------------------------

	func contextAction cName, cMethod
		oAction = new qAction(NULL) {
			setText(cName)
			setClickEvent(cMethod)
		}
		return oAction

	func canvasContextMenu nX, nYpos
		nCtxX = nX
		nCtxY = nYpos
		aHit = hitTest(nX, nYpos)
		oMenu = new qMenu(NULL)
		if aHit[1] = 2 {
			if not isSelected(aHit[2]) { selectOnly(aHit[2]) refreshProperties() refreshOverlay() }
			oMenu.addAction(contextAction("Edit content...", this.Method(:editElementContent)))
			oMenu.addAction(contextAction("Conditional formatting...", this.Method(:rulesDialog)))
			oMenu.addSeparator()
			oMenu.addAction(contextAction("Cut", this.Method(:cutAction)))
			oMenu.addAction(contextAction("Copy", this.Method(:copyAction)))
			oMenu.addAction(contextAction("Paste", this.Method(:pasteAction)))
			oMenu.addAction(contextAction("Duplicate", this.Method(:duplicateAction)))
			oMenu.addAction(contextAction("Delete", this.Method(:deleteAction)))
			oMenu.addSeparator()
			oMenu.addAction(contextAction("Bring to front", this.Method(:bringFront)))
			oMenu.addAction(contextAction("Send to back", this.Method(:sendBack)))
		else
			nTarget = bandAtY(nYpos)
			if nTarget > 0 and nX >= C_D_GUTTER - 6 {
				clearSelection()
				nBand = nTarget
				refreshProperties()
				redraw()
				for aItem in [ [ "Text", "text" ], [ "Line", "line" ], [ "Rectangle", "shape" ],
					       [ "Ellipse", "ellipse" ], [ "Image", "image" ], [ "Barcode", "barcode" ], [ "QR Code", "qr" ], [ "Chart", "chart" ], [ "Cross-tab", "crosstab" ], [ "Sub-report", "subreport" ] ] {
					oMenu.addAction(contextAction("Insert " + aItem[1], this.Method(:contextInsert + "('" + aItem[2] + "')")))
				}
				oMenu.addSeparator()
				oMenu.addAction(contextAction("Paste", this.Method(:pasteAction)))
			elseif nTarget > 0
				clearSelection()
				nBand = nTarget
				refreshProperties()
				redraw()
				oMenu.addAction(contextAction("Band properties", this.Method(:refreshProperties)))
				oMenu.addAction(contextAction("Delete band", this.Method(:deleteBand)))
			}
		}
		oCur = new qCursor()
		oMenu.exec(oCur.pos())

	func contextInsert cToolName
		nTarget = nearestBand(nCtxY)
		if nTarget = 0 { return }
		aMM = pointToBandMM(nCtxX, nCtxY, nTarget)
		cType = elementTypeForTool(cToolName)
		aSize = toolSize(cToolName, cType)
		aProps = [ :x = rptMax(snapValue(aMM[1]), 0), :y = rptMax(snapValue(aMM[2]), 0),
			   :w = aSize[1], :h = aSize[2] ]
		for aPair in initialProps(cToolName) { aProps + aPair }
		pushUndo()
		nID = oTpl.addElementTo(nTarget, cType, aProps)
		selectOnly(nID)
		refreshAll()

	# About
	#--------------------------------------------------------------------------

	func aboutDialog
		MsgInfo("About", C_APP_NAME + " " + C_APP_VERSION + nl +
			"A visual report designer for the Ring programming language" + nl +
			"Built using Ring and RingQt" + nl + nl +
			"Reports are designed visually (bands, groups, expressions)" + nl +
			"and generated from Ring lists." )
