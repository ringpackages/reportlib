/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/generator.ring
**	Purpose : The report generator - combines the template with the data and
**		  produces the pages (lists of display items)
**
**	Flow : compile() -> prepareRecords() -> runPass() (twice when the report
**	uses {#pages}) -> pages.
**
**	A page is a list of display items in layout units (1/10 mm), relative to
**	the top-left corner of the page content area :
**		[ type, x, y, w, h, element index, data ]
*/

# Display item types
	C_IT_TEXT    = 1		# data = list of lines
	C_IT_LINE    = 2
	C_IT_SHAPE   = 3
	C_IT_IMAGE   = 4		# data = file name
	C_IT_BARCODE = 5		# data = text to encode
	C_IT_SUBREPORT = 8		# data = [ items (relative to the element), used height, design placeholder ]
	C_IT_CROSSTAB = 7		# data = [ column labels, row labels, matrix, row totals, column totals, grand total ]
	C_IT_CHART   = 6		# data = [ labels, series names, values (series x labels) ]

# Display item fields
	C_I_TYPE = 1
	C_I_X    = 2
	C_I_Y    = 3
	C_I_W    = 4
	C_I_H    = 5
	C_I_EL   = 6
	C_I_DATA = 7

class ReportGenerator

	oFonts      = NULL
	aTpl        = []		# template data
	cBaseDir    = ""		# folder used to resolve relative image paths
	aDataSets   = []
	aParams     = []
	lDesignMode = false		# design mode : raw texts, no data

	# Compiled report
	aElDefs     = []		# all elements (full property tables + compiled expressions)
	aBands      = []		# compiled bands
	oAggs       = NULL
	oAggsKeep   = NULL
	oCtxKeep    = NULL
	oParser     = NULL
	oCtx        = NULL
	aGroupAST   = []
	aSortAST    = []
	aSortDesc   = []
	aFilterAST  = []
	lCompiled   = false
	lNeedPages  = false
	lPageAggs   = false
	nGroups     = 0
	nMainDS     = 0
	aOrder      = []

	# Page geometry (layout units)
	nPageW = 0
	nPageH = 0
	nContentW = 0
	nContentH = 0
	nMarginL = 0
	nMarginT = 0

	# Generation state
	aPages      = []
	aPageItems  = []
	nY          = 0
	nBottom     = 0
	nBodyStart  = 0
	nPageNo     = 0
	nStartPage  = 1
	lRtl        = false	# the report is right to left (Arabic, Hebrew ...)
	nSection    = 1		# page numbering section (restarts at groups)
	nSecFirst   = 1		# physical page where the section starts
	lNewSection = false
	aOpenGroups = []		# groups whose header is printed and footer not yet
	lBreakNext  = false		# a band asked for a page break after itself
	aSecLen     = []		# pages per section (previous pass)
	aSecCount   = []		# pages per section (current pass)
	nFooterH    = 0
	aDupLast    = []
	lCollect    = false		# collecting the printed texts for the CSV export
	cCsvMode    = "detail"
	aCsvHead    = []
	lCsvHead    = false
	aCsvRows    = []
	lSubReport  = false		# generating a sub-report : one tall page, no page header / footer
	nUsedHeight = 0			# height used by the content (sub-reports)
	aSubGens    = []		# one generator per sub-report element

	func init oFontsObject
		oFonts = ref(oFontsObject)

	func setCollect cMode
		lCollect = true
		cCsvMode = lower(cMode)
		aCsvHead = []
		lCsvHead = false
		aCsvRows = []

	func collectBand cTag, aEval
		# CSV : the texts of a printed band, from left to right
		if not lCollect or lSubReport or aEval[1] = 0 { return }
		if cTag = "columnheader" {
			if lCsvHead { return }
			lCsvHead = true
		elseif cCsvMode != "all" and cTag != "detail"
			return
		}
		aKeys = []
		aIdx = []
		for aItem in aEval[2] {
			if aItem[C_I_TYPE] != C_IT_TEXT { loop }
			aKeys + aItem[C_I_X]
			aIdx + len(aKeys)
		}
		aTexts = []
		for aItem in aEval[2] {
			if aItem[C_I_TYPE] != C_IT_TEXT { loop }
			cText = ""
			lRich = aElDefs[aItem[C_I_EL]][:rich]
			for xLine in aItem[C_I_DATA] {
				if cText != "" { cText += " " }
				if lRich {
					for aSeg in xLine[1] { cText += aSeg[1] }
				else
					cText += xLine
				}
			}
			aTexts + cText
		}
		aRow = []
		for k in rptMergeSort(aKeys, aIdx, false) { aRow + aTexts[k] }
		if cTag = "columnheader" {
			aCsvHead = aRow
		else
			if cCsvMode = "all" { aRow = rptCsvPrefix(cTag, aRow) }
			aCsvRows + aRow
		}

	func setSubReport
		lSubReport = true

	func setTemplate aTemplateData, cDir
		aTpl = aTemplateData
		cBaseDir = cDir
		lCompiled = false

	func setData aDS, aPar
		aDataSets = aDS
		aParams = aPar

	# Compile : parse expressions, resolve fonts, convert units
	#--------------------------------------------------------------------------

	func compile
		aElDefs = []
		aDupLast = []
		aBands = []
		oAggs = new ReportAggregates
		oAggsKeep = ref(oAggs)		# extra reference : the object is shared, not copied
		oParser = new ReportExprParser(oAggs)
		lNeedPages = false
		nGroups = len(aTpl[:groups])
		aPageInfo = aTpl[:page]
		nPageW = rptU(aPageInfo[:width])
		nPageH = rptU(aPageInfo[:height])
		nMarginL = rptU(aPageInfo[:ml])
		nMarginT = rptU(aPageInfo[:mt])
		nContentW = nPageW - nMarginL - rptU(aPageInfo[:mr])
		nContentH = nPageH - nMarginT - rptU(aPageInfo[:mb])
		nStartPage = floor(rptNum(rptGet(aPageInfo, "startpage", 1)))
		lRtl = ( rptNum(rptGet(aPageInfo, "rtl", 0)) != 0 )

		aGroupAST = []
		for aGroup in aTpl[:groups] {
			aGroupAST + oParser.parse(aGroup[:expr], C_SCOPE_REPORT, 0)
		}
		aFilterAST = []
		if trim(aTpl[:filter]) != "" {
			aFilterAST = oParser.parse(aTpl[:filter], C_SCOPE_REPORT, 0)
		}
		compileSort(aTpl[:sort])

		nFooterH = 0
		for aBand in aTpl[:bands] {
			if lSubReport and ( aBand[:type] = C_BAND_PAGEHEADER or aBand[:type] = C_BAND_PAGEFOOTER ) { loop }
			aCB = compileBand(aBand)
			aBands + aCB
			if aCB[:type] = C_BAND_PAGEFOOTER { nFooterH = aCB[:h] }
		}
		lPageAggs = false
		for i = 1 to oAggs.count() {
			if oAggs.aScope[i] = C_SCOPE_PAGE { lPageAggs = true }
		}
		lCompiled = true

	func compileSort cSort
		aSortAST = []
		aSortDesc = []
		for cPart in rptSplit(cSort, ",") {
			cPart = trim(cPart)
			if cPart = "" { loop }
			lDesc = false
			cLower = lower(cPart)
			if right(cLower, 5) = " desc" {
				lDesc = true
				cPart = trim(left(cPart, len(cPart) - 5))
			elseif right(cLower, 4) = " asc"
				cPart = trim(left(cPart, len(cPart) - 4))
			}
			aSortAST + oParser.parse(cPart, C_SCOPE_REPORT, 0)
			aSortDesc + lDesc
		}

	func compileBand aBand
		cType = aBand[:type]
		nLevel = rptGet(aBand, "level", 0)
		nScope = C_SCOPE_REPORT
		nScopeLevel = 0
		switch cType {
			case C_BAND_PAGEHEADER	nScope = C_SCOPE_PAGE
			case C_BAND_PAGEFOOTER	nScope = C_SCOPE_PAGE
			case C_BAND_GROUPHEADER
				nScope = C_SCOPE_GROUP
				nScopeLevel = nLevel
			case C_BAND_GROUPFOOTER
				nScope = C_SCOPE_GROUP
				nScopeLevel = nLevel
			case C_BAND_DETAIL
				if nGroups > 0 {
					nScope = C_SCOPE_GROUP
					nScopeLevel = nGroups
				}
		}
		aVisible = []
		cVisible = rptGet(aBand, "visible", "")
		if trim(cVisible) != "" { aVisible = oParser.parse(cVisible, nScope, nScopeLevel) }
		cSource = trim(rptGet(aBand, "source", ""))
		aSource = []
		if cSource != "" { aSource = oParser.parse(cSource, C_SCOPE_REPORT, 0) }
		cFilter = trim(rptGet(aBand, "filter", ""))
		aFilter = []
		if cFilter != "" { aFilter = oParser.parse(cFilter, nScope, nScopeLevel) }
		aEls = []
		for aEl in aBand[:elements] {
			aEls + compileElement(aEl, nScope, nScopeLevel)
		}
		cBreak = trim(rptGet(aBand, "breakwhen", ""))
		aBreak = []
		if cBreak != "" and not lDesignMode { aBreak = oParser.parse(cBreak, nScope, nScopeLevel) }
		return [
			:type = cType, :level = nLevel,
			:h = rptU(aBand[:height]),
			:newpage = rptGet(aBand, "newpage", 0),
			:breakafter = rptGet(aBand, "breakafter", 0),
			:breakwhen = aBreak,
			:visible = aVisible, :source = cSource, :sourceast = aSource,
			:filter = aFilter, :els = aEls
		]

	func compileParts cText, nScope, nLevel
		# Text with {expression} placeholders -> [ [0,"literal"], [1,AST] ... ]
		if lower(cText) != substr(lower(cText), "#pages", "") { lNeedPages = true }
		if lower(cText) != substr(lower(cText), "#sheets", "") { lNeedPages = true }
		aParts = []
		nLen = len(cText)
		cLit = ""
		i = 1
		while i <= nLen {
			c = cText[i]
			if c = "{" {
				if i < nLen and cText[i+1] = "{" {
					cLit += "{"
					i += 2
					loop
				}
				nDepth = 1
				cQuote = ""
				j = i + 1
				while j <= nLen {
					cj = cText[j]
					if cQuote != "" {
						if cj = cQuote { cQuote = "" }
					elseif cj = '"' or cj = "'"
						cQuote = cj
					elseif cj = "{"
						nDepth++
					elseif cj = "}"
						nDepth--
						if nDepth = 0 { exit }
					}
					j++
				}
				if nDepth != 0 {	# missing } : keep as text
					cLit += substr(cText, i)
					i = nLen + 1
					loop
				}
				if cLit != "" { aParts + [ 0, cLit ] cLit = "" }
				aParts + [ 1, oParser.parse(substr(cText, i + 1, j - i - 1), nScope, nLevel) ]
				i = j + 1
			elseif c = "}" and i < nLen and cText[i+1] = "}"
				cLit += "}"
				i += 2
			else
				cLit += c
				i++
			}
		}
		if cLit != "" { aParts + [ 0, cLit ] }
		return aParts

	func compileElement aEl, nScope, nLevel
		cType = aEl[:type]
		aDef = rptMergeLists(rptElementDefaults(cType), aEl)
		aDef[:ux] = rptU(aDef[:x])
		aDef[:uy] = rptU(aDef[:y])
		aDef[:uw] = rptU(aDef[:w])
		aDef[:uh] = rptU(aDef[:h])
		# Rotation (degrees, clockwise) : 90 and 270 swap the width and the height of the content
		nRot = rptNum(aDef[:rotate]) % 360
		if nRot < 0 { nRot += 360 }
		aDef[:rotdeg] = nRot
		aDef[:rotswap] = ( nRot = 90 or nRot = 270 )
		aDef[:vis] = []
		if trim(aDef[:visible]) != "" and not lDesignMode {
			aDef[:vis] = oParser.parse(aDef[:visible], nScope, nLevel)
		}
		# Conditional formatting : every rule is compiled as a variant of the element
		aDef[:rulesel] = []
		aRules = rptGet(aEl, "rules", [])
		if islist(aRules) and not lDesignMode {
			for aRule in aRules {
				cWhen = trim(rptGet(aRule, "when", ""))
				cSet = rptGet(aRule, "set", "")
				if cWhen = "" or cSet = "" { loop }
				aOver = rptParseStyle(cSet)
				aOver + [ "rules", [] ]
				nVariant = compileElement(rptMergeLists(aEl, aOver), nScope, nLevel)
				aDef[:rulesel] + [ oParser.parse(cWhen, nScope, nLevel), nVariant ]
			}
		}
		switch cType {
			case C_EL_TEXT
				aDef[:parts] = compileParts(aDef[:text], nScope, nLevel)
				aDef[:font] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]),
						aDef[:bold], aDef[:italic], aDef[:underline])
				aDef[:padu] = rptU(aDef[:padding])
				aDef[:bwu] = rptMax(1, rptU(aDef[:borderwidth]))
				aDef[:border] = upper(aDef[:border])
				# Text direction : the element's own setting, else the report's
				switch lower(aDef[:rtl]) {
					case "rtl"	aDef[:rtl] = true
					case "ltr"	aDef[:rtl] = false
					else		aDef[:rtl] = lRtl
				}
			case C_EL_IMAGE
				aDef[:parts] = compileParts(aDef[:source], nScope, nLevel)
				aDef[:ru] = rptU(aDef[:radius])
				aDef[:bwu] = rptMax(1, rptU(aDef[:borderwidth]))
				aDef[:border] = upper(aDef[:border])
			case C_EL_BARCODE
				aDef[:parts] = compileParts(aDef[:data], nScope, nLevel)
				aDef[:font] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]), 0, 0, 0)
			case C_EL_CHART
				compileChart(aDef, nScope, nLevel)
			case C_EL_CROSSTAB
				compileCrosstab(aDef, nScope, nLevel)
			case C_EL_SUBREPORT
				compileSubreport(aDef, nScope, nLevel)
			case C_EL_LINE
				aDef[:lwu] = rptMax(1, rptU(aDef[:linewidth]))
			case C_EL_SHAPE
				aDef[:bwu] = rptMax(1, rptU(aDef[:borderwidth]))
				aDef[:ru] = rptU(aDef[:radius])
				aDef[:shadowu] = rptU(aDef[:shadow])
				aDef[:pparts] = []
				if trim(aDef[:percent]) != "" {
					aDef[:pparts] = compileParts("{" + trim(aDef[:percent]) + "}", nScope, nLevel)
				}
		}
		aElDefs + aDef
		aDupLast + ""
		return len(aElDefs)

	# Charts
	#--------------------------------------------------------------------------

	func compileChart aDef, nScope, nLevel
		aDef[:font] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]), 0, 0, 0)
		aDef[:fontb] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]), 1, 0, 0)
		aDef[:fontt] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize] + 3), 1, 0, 0)
		aDef[:bwu] = rptMax(1, rptU(aDef[:borderwidth]))
		aDef[:srcast] = []
		if trim(aDef[:source]) != "" and not lDesignMode {
			aDef[:srcast] = oParser.parse(aDef[:source], C_SCOPE_REPORT, 0)
		}
		aDef[:labelast] = []
		if trim(aDef[:label]) != "" {
			aDef[:labelast] = oParser.parse(aDef[:label], C_SCOPE_REPORT, 0)
		}
		aDef[:valuetexts] = rptSplitTop(aDef[:values], ",")
		aDef[:valueasts] = []
		for cValue in aDef[:valuetexts] {
			aDef[:valueasts] + oParser.parse(cValue, C_SCOPE_REPORT, 0)
		}
		aNames = rptSplitTop(aDef[:seriesnames], ",")
		nLenNames2 = len(aNames)
		nLenDefValuetexts = len(aDef[:valuetexts])
		for i = nLenNames2 + 1 to nLenDefValuetexts { aNames + aDef[:valuetexts][i] }
		aDef[:names] = aNames
		aColors = rptSplitTop(aDef[:colors], ",")
		if len(aColors) = 0 { aColors = rptChartPalette() }
		aDef[:colorlist] = aColors

	# Sub-reports
	#--------------------------------------------------------------------------

	func compileSubreport aDef, nScope, nLevel
		aDef[:font] = oFonts.fontIndex(C_RPT_DEFAULTFONT, rptFontPx(8), 0, 0, 0)
		aDef[:subidx] = 0
		aDef[:subbase] = 0
		aDef[:subname] = "main"
		aDef[:subpars] = []
		aDef[:suberror] = ""
		aDef[:srcast] = []
		if trim(aDef[:source]) != "" { aDef[:srcast] = oParser.parse(aDef[:source], nScope, nLevel) }
		aDef[:pairs] = []
		for cPair in rptSplit(aDef[:params], ";") {
			nEq = substr(cPair, "=")
			if nEq < 2 { loop }
			aDef[:pairs] + [ lower(trim(left(cPair, nEq - 1))), oParser.parse(trim(substr(cPair, nEq + 1)), nScope, nLevel) ]
		}
		aDef[:grow] = ( aDef[:grow] != 0 )
		if lDesignMode or trim(aDef[:file]) = "" { return }
		cFile = rptResolvePath(aDef[:file], cBaseDir)
		oSubTpl = new ReportTemplate()
		if not oSubTpl.loadFile(cFile) {
			aDef[:suberror] = rptLastError()
			return
		}
		aSubData = oSubTpl.aData
		# One tall page without margins as wide as the element
		aSubData[:page][:width] = aDef[:w]
		aSubData[:page][:height] = 5000
		aSubData[:page][:ml] = 0
		aSubData[:page][:mr] = 0
		aSubData[:page][:mt] = 0
		aSubData[:page][:mb] = 0
		aSubData[:page][:startpage] = 1
		aSubGens + new ReportGenerator(ref(oFonts))
		nGen = len(aSubGens)
		aSubGens[nGen].setSubReport()
		aSubGens[nGen].setTemplate(aSubData, rptFileDir(cFile))
		aSubGens[nGen].compile()
		aDef[:subidx] = nGen
		if trim(aSubData[:dataset]) != "" { aDef[:subname] = trim(aSubData[:dataset]) }
		aDef[:subpars] = oSubTpl.defaultParams()
		# The definitions of the sub-report elements follow the ones of this report
		aDef[:subbase] = len(aElDefs)
		for aSubDef in aSubGens[nGen].aElDefs {
			aElDefs + aSubDef
			aDupLast + ""
		}

	func setSubParam aList, cName, value
		nPos = find(aList, cName, 1)
		if nPos > 0 { aList[nPos][2] = value else aList + [ cName, value ] }

	func runSubreport nEl
		# Generates the sub-report for the current row : [ items, used height, design flag ]
		aDef = aElDefs[nEl]
		nGen = aDef[:subidx]
		if nGen = 0 { return [ [], 0, false ] }
		aSubPars = []
		for aPair in aDef[:subpars] { setSubParam(aSubPars, lower(aPair[1]), aPair[2]) }
		for aPair in aParams { setSubParam(aSubPars, lower(aPair[1]), aPair[2]) }
		for aPair in aDef[:pairs] { setSubParam(aSubPars, aPair[1], rptEval(aPair[2], oCtx)) }
		aSubDS = aDataSets
		if len(aDef[:srcast]) > 0 {
			aSubDS = []
			xSource = rptEval(aDef[:srcast], oCtx)
			if islist(xSource) {
				aSubDS = [ rptMakeDataSet(aDef[:subname], xSource, []) ]
			elseif isstring(xSource)
				nDS = oCtx.dataSetIndex(xSource)
				if nDS > 0 {
					aOne = oCtx.aDataSets[nDS]
					aOne[:name] = aDef[:subname]
					aSubDS = [ aOne ]
				}
			}
		}
		aSubGens[nGen].setData(aSubDS, aSubPars)
		aSubGens[nGen].generate()
		aItems = aSubGens[nGen].pageItems(1)
		nLenItems2 = len(aItems)
		for i = 1 to nLenItems2 { aItems[i][C_I_EL] += aDef[:subbase] }
		return [ aItems, aSubGens[nGen].nUsedHeight, false ]

	func compileCrosstab aDef, nScope, nLevel
		aDef[:font] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]), 0, 0, 0)
		aDef[:fontb] = oFonts.fontIndex(aDef[:fontname], rptFontPx(aDef[:fontsize]), 1, 0, 0)
		aDef[:rowhu] = rptMax(rptU(aDef[:rowh]), 10)
		aDef[:labelwu] = rptU(aDef[:labelw])
		aDef[:rtl] = lRtl
		aDef[:bwu] = rptMax(1, rptU(aDef[:borderwidth]))
		aDef[:srcast] = []
		if trim(aDef[:source]) != "" and not lDesignMode {
			aDef[:srcast] = oParser.parse(aDef[:source], C_SCOPE_REPORT, 0)
		}
		aDef[:rowast] = []
		if trim(aDef[:rows]) != "" { aDef[:rowast] = oParser.parse(aDef[:rows], C_SCOPE_REPORT, 0) }
		aDef[:colast] = []
		if trim(aDef[:cols]) != "" { aDef[:colast] = oParser.parse(aDef[:cols], C_SCOPE_REPORT, 0) }
		aDef[:valast] = []
		if trim(aDef[:value]) != "" { aDef[:valast] = oParser.parse(aDef[:value], C_SCOPE_REPORT, 0) }
		for cKey in [ "rowtotals", "coltotals", "zebra", "heat", "grow" ] {
			if aDef[cKey] { aDef[cKey] = 1 else aDef[cKey] = 0 }
		}

	func crosstabSampleData nEl
		# Design mode : fake data so the table can be seen on the canvas
		aDef = aElDefs[nEl]
		aRowKeys = []
		aColKeys = []
		aValues = []
		for r = 1 to 4 {
			for c = 1 to 3 {
				aRowKeys + ("Row " + r)
				aColKeys + ("Col " + char(64 + c))
				aValues + ( 20 + (r * 37 + c * 23) % 70 )
			}
		}
		return rptCrosstab(aRowKeys, aColKeys, aValues, "sum", "none", "none", 0)

	func crosstabData nEl
		aDef = aElDefs[nEl]
		aRowKeys = []
		aColKeys = []
		aValues = []
		if len(aDef[:rowast]) = 0 or len(aDef[:colast]) = 0 {
			return rptCrosstab(aRowKeys, aColKeys, aValues, "sum", "none", "none", 0)
		}
		cSource = trim(aDef[:source])
		lTemp = false
		nMainDS = findMainDataSet()
		if cSource = "" { nDS = nMainDS else nDS = oCtx.dataSetIndex(cSource) }
		if nDS = 0 and len(aDef[:srcast]) > 0 {
			xList = rptEval(aDef[:srcast], oCtx)
			if islist(xList) {
				nDS = oCtx.addDataSet(rptMakeDataSet("", xList, []))
				lTemp = true
			}
		}
		if nDS = 0 { return rptCrosstab(aRowKeys, aColKeys, aValues, "sum", "none", "none", 0) }
		aRows = []
		if nDS = nMainDS and not lTemp {
			aRows = aOrder
		else
			nLenCtxADataSetsNDSRows = len(oCtx.aDataSets[nDS][:rows])
			for r = 1 to nLenCtxADataSetsNDSRows { aRows + r }
		}
		oCtx.pushFrame(nDS, 0)
		for r in aRows {
			oCtx.setRow(r)
			aRowKeys + rptStr(rptEval(aDef[:rowast], oCtx))
			aColKeys + rptStr(rptEval(aDef[:colast], oCtx))
			if len(aDef[:valast]) > 0 { aValues + rptNum(rptEval(aDef[:valast], oCtx)) else aValues + 1 }
		}
		oCtx.popFrame()
		if lTemp { oCtx.removeLastDataSet() }
		return rptCrosstab(aRowKeys, aColKeys, aValues, aDef[:aggregate], aDef[:rowsort], aDef[:colsort], aDef[:toprows])

	func chartSampleData nEl
		# Design mode : fake data so the chart can be seen on the canvas
		aDef = aElDefs[nEl]
		nSeries = rptMax(len(aDef[:valueasts]), 1)
		if aDef[:kind] = "pie" or aDef[:kind] = "donut" { nSeries = 1 }
		aLabels = [ "A", "B", "C", "D", "E" ]
		aNames = []
		aValues = []
		nLenNamesDef = len(aDef[:names])
		for s = 1 to nSeries {
			if s <= nLenNamesDef { aNames + aDef[:names][s] else aNames + ("Series " + s) }
			aSeries = []
			for i = 1 to 5 { aSeries + ( 30 + (i * 37 + s * 23) % 60 ) }
			aValues + aSeries
		}
		return [ aLabels, aNames, aValues ]

	func chartData nEl
		# Reads the rows of the source data set and builds [ labels, names, values ]
		aDef = aElDefs[nEl]
		nSeries = len(aDef[:valueasts])
		aLabels = []
		aValues = []
		for s = 1 to nSeries { aValues + [] }
		if nSeries = 0 { return [ aLabels, aDef[:names], aValues ] }
		cSource = trim(aDef[:source])
		lTemp = false
		nMainDS = findMainDataSet()
		if cSource = "" { nDS = nMainDS else nDS = oCtx.dataSetIndex(cSource) }
		if nDS = 0 and len(aDef[:srcast]) > 0 {
			xList = rptEval(aDef[:srcast], oCtx)
			if islist(xList) {
				nDS = oCtx.addDataSet(rptMakeDataSet("", xList, []))
				lTemp = true
			}
		}
		if nDS = 0 { return [ aLabels, aDef[:names], aValues ] }
		# Rows (the main data set uses the filtered and sorted records)
		aRows = []
		if nDS = nMainDS and not lTemp {
			aRows = aOrder
		else
			nLenCtxADataSetsNDSRows = len(oCtx.aDataSets[nDS][:rows])
			for r = 1 to nLenCtxADataSetsNDSRows { aRows + r }
		}
		aRawLabels = []
		aRawValues = []
		for s = 1 to nSeries { aRawValues + [] }
		oCtx.pushFrame(nDS, 0)
		for r in aRows {
			oCtx.setRow(r)
			if len(aDef[:labelast]) > 0 {
				aRawLabels + rptStr(rptEval(aDef[:labelast], oCtx))
			else
				aRawLabels + ("" + (len(aRawLabels) + 1))
			}
			for s = 1 to nSeries {
				aRawValues[s] + rptNum(rptEval(aDef[:valueasts][s], oCtx))
			}
		}
		oCtx.popFrame()
		if lTemp { oCtx.removeLastDataSet() }
		# Group rows with the same label
		cAggregate = lower(aDef[:aggregate])
		if cAggregate = "none" or len(aDef[:labelast]) = 0 {
			aLabels = aRawLabels
			aValues = aRawValues
		else
			aCounts = []
			nLenRawLabels = len(aRawLabels)
			for r = 1 to nLenRawLabels {
				nPos = find(aLabels, aRawLabels[r])
				if nPos = 0 {
					aLabels + aRawLabels[r]
					aCounts + 0
					nPos = len(aLabels)
					for s = 1 to nSeries { aValues[s] + chartStart(cAggregate, aRawValues[s][r]) }
				}
				aCounts[nPos] = aCounts[nPos] + 1
				if aCounts[nPos] > 1 {
					for s = 1 to nSeries {
						aValues[s][nPos] = chartJoin(cAggregate, aValues[s][nPos], aRawValues[s][r])
					}
				}
			}
			if cAggregate = "avg" {
				for s = 1 to nSeries {
					nLenLabels = len(aLabels)
					for i = 1 to nLenLabels { aValues[s][i] = aValues[s][i] / aCounts[i] }
				}
			}
		}
		# Sort by the first series and keep the top N
		cSort = lower(aDef[:sort])
		if (cSort = "asc" or cSort = "desc") and len(aLabels) > 1 {
			aIdx = []
			nLenLabels = len(aLabels)
			for i = 1 to nLenLabels { aIdx + i }
			aIdx = rptMergeSort(aValues[1], aIdx, cSort = "desc")
			aNewLabels = []
			aNewValues = []
			for s = 1 to nSeries { aNewValues + [] }
			for i in aIdx {
				aNewLabels + aLabels[i]
				for s = 1 to nSeries { aNewValues[s] + aValues[s][i] }
			}
			aLabels = aNewLabels
			aValues = aNewValues
		}
		nTop = floor(rptNum(aDef[:top]))
		if nTop > 0 and len(aLabels) > nTop {
			for s = 1 to nSeries {
				nValueCount = len(aValues[s])
				while nValueCount > nTop {
					del(aValues[s], nValueCount)
					nValueCount--
				}
			}
			nLabelCount = len(aLabels)
			while nLabelCount > nTop {
				del(aLabels, nLabelCount)
				nLabelCount--
			}
		}
		return [ aLabels, aDef[:names], aValues ]

	func chartStart cAggregate, nValue
		if cAggregate = "count" { return 1 }
		return nValue

	func chartJoin cAggregate, nOld, nNew
		switch cAggregate {
			case "min"	return rptMin(nOld, nNew)
			case "max"	return rptMax(nOld, nNew)
			case "count"	return nOld + 1
		}
		return nOld + nNew		# sum and avg

	# Records : filter + sort
	#--------------------------------------------------------------------------

	func findMainDataSet
		cName = aTpl[:dataset]
		if cName != "" { return oCtx.dataSetIndex(cName) }
		if len(aDataSets) = 1 { return 1 }
		return 0

	func prepareRecords
		aOrder = []
		nMainDS = findMainDataSet()
		oCtx.clearFrames()
		if nMainDS = 0 { return }
		nCount = len(aDataSets[nMainDS][:rows])
		nKeys = nGroups + len(aSortAST)
		aKeyLists = []
		for k = 1 to nKeys { aKeyLists + [] }
		oCtx.pushFrame(nMainDS, 1)
		oCtx.lGrand = false
		for i = 1 to nCount {
			oCtx.setRow(i)
			if len(aFilterAST) > 0 and not rptBool(rptEval(aFilterAST, oCtx)) {
				loop
			}
			aOrder + i
			for g = 1 to nGroups {
				aKeyLists[g] + rptEval(aGroupAST[g], oCtx)
			}
			nLenSortAST = len(aSortAST)
			for s = 1 to nLenSortAST {
				aKeyLists[nGroups + s] + rptEval(aSortAST[s], oCtx)
			}
		}
		# Stable sort : from the least important key to the most important one
		if nKeys > 0 and len(aOrder) > 1 {
			aPos = []
			nLenOrder = len(aOrder)
			for i = 1 to nLenOrder { aPos + i }
			for k = nKeys to 1 step -1 {
				lDesc = false
				if k > nGroups { lDesc = aSortDesc[k - nGroups] else lDesc = ( rptGet(aTpl[:groups][k], "desc", 0) != 0 ) }
				aPos = rptMergeSort(aKeyLists[k], aPos, lDesc)
			}
			aNewOrder = []
			for p in aPos { aNewOrder + aOrder[p] }
			aOrder = aNewOrder
		}
		oCtx.popFrame()

	# Generate
	#--------------------------------------------------------------------------

	func generate
		# Returns the number of pages
		aPages = []
		if not lCompiled { compile() }
		oCtx = new ReportContext(aDataSets, aParams, oAggs)
		oCtxKeep = ref(oCtx)
		oCtx.cTitle = aTpl[:title]
		prepareRecords()
		oCtx.nRecords = len(aOrder)
		# Grand totals (used by the header bands)
		oAggs.resetAll()
		oAggs.resetTotals()
		if oAggs.hasAny() and nMainDS > 0 {
			oCtx.pushFrame(nMainDS, 1)
			for nRow in aOrder {
				oCtx.setRow(nRow)
				oAggs.accumulate(oCtx, C_SCOPE_REPORT, true)
			}
			oCtx.popFrame()
		}
		aSecLen = []
		if lNeedPages {
			runPass()
			aSecLen = aSecCount
			oCtx.nSheets = len(aPages)
		}
		runPass()
		return len(aPages)

	func runPass
		aPages = []
		aCsvHead = []
		lCsvHead = false
		aCsvRows = []
		oAggs.resetAll()
		oCtx.clearFrames()
		oCtx.nRow = 0
		oCtx.nGroupRow = 0
		oCtx.nPage = 1
		nLenDupLast = len(aDupLast)
		for i = 1 to nLenDupLast { aDupLast[i] = "" }
		nPageNo = 0
		nSection = 1
		nSecFirst = 1
		lNewSection = false
		lBreakNext = false
		aSecCount = []
		aOpenGroups = []
		for g = 1 to nGroups { aOpenGroups + false }
		beginPage(true)
		nRecords = len(aOrder)
		aPrevKeys = []
		if nMainDS > 0 { oCtx.pushFrame(nMainDS, 1) }
		for k = 1 to nRecords {
			nRow = aOrder[k]
			oCtx.nRow = k
			oCtx.setRow(nRow)
			aKeys = []
			for g = 1 to nGroups { aKeys + rptEval(aGroupAST[g], oCtx) }
			nChange = 0
			if k = 1 {
				if nGroups > 0 { nChange = 1 }
			else
				for g = 1 to nGroups {
					if rptCompare(aKeys[g], aPrevKeys[g]) != 0 { nChange = g exit }
				}
			}
			if k > 1 and nChange > 0 {
				oCtx.setRow(aOrder[k-1])
				for g = nGroups to nChange step -1 { printGroupBand(C_BAND_GROUPFOOTER, g, false) }
				oCtx.setRow(nRow)
			}
			if nChange > 0 { keepGroupTogether(k, nChange, aKeys) }
			if nChange > 0 {
				for g = nChange to nGroups {
					oAggs.reset(C_SCOPE_GROUP, g)
					oCtx.nGroupRow = 0
				}
				for g = nChange to nGroups { printGroupBand(C_BAND_GROUPHEADER, g, k = 1) }
			}
			oCtx.nGroupRow++
			aPrevKeys = aKeys
			oAggs.accumulate(oCtx, C_SCOPE_REPORT, false)
			oAggs.accumulate(oCtx, C_SCOPE_GROUP, false)
			if not summaryOnly() { printDetail() }
			if lPageAggs { oAggs.accumulate(oCtx, C_SCOPE_PAGE, false) }
		}
		if nRecords > 0 {
			oCtx.setRow(aOrder[nRecords])
			for g = nGroups to 1 step -1 { printGroupBand(C_BAND_GROUPFOOTER, g, false) }
		}
		if nMainDS > 0 { oCtx.popFrame() }
		oCtx.clearFrames()
		printReportFooter()
		nUsedHeight = nY
		finishPage()

	# Pages and bands
	#--------------------------------------------------------------------------

	func findBandIndex cType, nLevel
		nLenBands = len(aBands)
		for i = 1 to nLenBands {
			if aBands[i][:type] = cType and aBands[i][:level] = nLevel and aBands[i][:source] = "" {
				return i
			}
		}
		return 0

	func beginPage lFirst
		nPageNo++
		lBreakNext = false
		if lNewSection {
			nSection++
			nSecFirst = nPageNo
			lNewSection = false
		}
		nSecCountLen = len(aSecCount)
		for nPad = nSecCountLen + 1 to nSection { aSecCount + 0 }
		aSecCount[nSection]++
		oCtx.nSheet = nPageNo
		oCtx.nPage = nPageNo - nSecFirst + nStartPage
		if nSection <= len(aSecLen) {
			oCtx.nPages = aSecLen[nSection] + nStartPage - 1
		else
			oCtx.nPages = oCtx.nPage
		}
		aPageItems = []
		nY = 0
		nBottom = nContentH - nFooterH
		oAggs.reset(C_SCOPE_PAGE, 0)
		if lFirst {
			printSimpleBand(C_BAND_REPORTHEADER)
			nRH = findBandIndex(C_BAND_REPORTHEADER, 0)
			if nRH > 0 and nY > 0 and aBands[nRH][:breakafter] {
				# Cover page : the report header alone, the report continues on the next page
				finishPage()
				beginPage(false)
				return
			}
		}
		printSimpleBand(C_BAND_PAGEHEADER)
		printSimpleBand(C_BAND_COLUMNHEADER)
		# Group headers marked "repeat" are printed again when their group continues on a new page
		if not lFirst {
			for g = 1 to nGroups {
				if aOpenGroups[g] and rptGet(aTpl[:groups][g], "repeat", 0) { printRepeatedHeader(g) }
			}
		}
		nBodyStart = nY

	func finishPage
		nIdx = findBandIndex(C_BAND_PAGEFOOTER, 0)
		if nIdx > 0 {
			oCtx.lGrand = false
			aEval = evalBand(aBands[nIdx])
			if aEval[1] > 0 {
				placeBand(aEval, nContentH - aEval[1])
			}
		}
		aPages + aPageItems

	func pageBreak
		finishPage()
		beginPage(false)

	func printRepeatedHeader nLevel
		nIdx = findBandIndex(C_BAND_GROUPHEADER, nLevel)
		if nIdx = 0 { return }
		oCtx.lGrand = true
		aEval = evalBand(aBands[nIdx])
		oCtx.lGrand = false
		placeBand(aEval, nY)
		nY += aEval[1]

	func ensureSpace nHeight
		# Start a new page if the height does not fit. Returns true if a new page started
		if nY + nHeight <= nBottom or nY <= nBodyStart { return false }
		pageBreak()
		return true

	func keepGroupTogether k, nChange, aKeys
		# A group with the option "keep together" moves to a new page when it does not fit
		# in the rest of the page but would fit on a page of its own (height is an estimate :
		# header + footer + detail rows, growing texts are not measured)
		nDetail = findBandIndex(C_BAND_DETAIL, 0)
		nRowH = 0
		if nDetail > 0 { nRowH = aBands[nDetail][:h] }
		for g = nChange to nGroups {
			if not rptGet(aTpl[:groups][g], "keep", 0) { loop }
			nRows = 1
			nLenOrder = len(aOrder)
			for j = k + 1 to nLenOrder {
				oCtx.setRow(aOrder[j])
				lSame = true
				for h = 1 to g {
					if rptCompare(rptEval(aGroupAST[h], oCtx), aKeys[h]) != 0 { lSame = false exit }
				}
				if not lSame { exit }
				nRows++
			}
			oCtx.setRow(aOrder[k])
			nNeed = nRows * nRowH
			for cBandType in [ C_BAND_GROUPHEADER, C_BAND_GROUPFOOTER ] {
				nIdx = findBandIndex(cBandType, g)
				if nIdx > 0 { nNeed += aBands[nIdx][:h] }
			}
			if nNeed <= nBottom - nBodyStart and nY + nNeed > nBottom and nY > nBodyStart {
				pageBreak()
				return
			}
		}

	func wantBreak aB
		# Page break before a band : its own flag, its expression, or a break asked by the previous band
		if lBreakNext or aB[:newpage] { return true }
		if len(aB[:breakwhen]) > 0 and rptBool(rptEval(aB[:breakwhen], oCtx)) { return true }
		return false

	func placeBand aEval, nTop
		for aItem in aEval[2] {
			aItem[C_I_Y] += nTop
			aPageItems + aItem
		}

	func printSimpleBand cType
		nIdx = findBandIndex(cType, 0)
		if nIdx = 0 { return }
		oCtx.lGrand = ( cType != C_BAND_PAGEFOOTER )
		aEval = evalBand(aBands[nIdx])
		oCtx.lGrand = false
		if cType = C_BAND_COLUMNHEADER {
			collectBand("columnheader", aEval)
		but cType = C_BAND_REPORTHEADER
			collectBand("report header", aEval)
		}
		placeBand(aEval, nY)
		nY += aEval[1]

	func printGroupBand cType, nLevel, lFirstRecord
		nIdx = findBandIndex(cType, nLevel)
		if nIdx = 0 { return }
		aB = aBands[nIdx]
		if cType = C_BAND_GROUPFOOTER and nLevel <= len(aOpenGroups) { aOpenGroups[nLevel] = false }
		if cType = C_BAND_GROUPHEADER {
			oCtx.lGrand = true
			if nLevel <= len(aTpl[:groups]) and not lFirstRecord {
				lRestart = rptGet(aTpl[:groups][nLevel], "restart", 0)
				if nY > nBodyStart {
					if rptGet(aTpl[:groups][nLevel], "newpage", 0) or lRestart {
						if lRestart { lNewSection = true }
						pageBreak()
					}
				elseif lRestart
					# The page is still empty : the new numbering section starts on it
					aSecCount[nSection]--
					nSection++
					nSecFirst = nPageNo
					nSecCountLen = len(aSecCount)
					for nPad = nSecCountLen + 1 to nSection { aSecCount + 0 }
					aSecCount[nSection]++
					oCtx.nPage = nStartPage
					if nSection <= len(aSecLen) { oCtx.nPages = aSecLen[nSection] + nStartPage - 1 else oCtx.nPages = nStartPage }
				}
			}
		}
		aEval = evalBand(aB)
		oCtx.lGrand = false
		if aEval[1] = 0 { return }
		nNeed = aEval[1]
		if cType = C_BAND_GROUPHEADER {
			# Keep the group header together with its first detail rows
			nDetail = findBandIndex(C_BAND_DETAIL, 0)
			nMin = 1
			if nLevel <= len(aTpl[:groups]) { nMin = rptMax(1, floor(rptNum(rptGet(aTpl[:groups][nLevel], "minrows", 1)))) }
			if nDetail > 0 { nNeed += aBands[nDetail][:h] * nMin }
		}
		if wantBreak(aB) and nY > nBodyStart {
			pageBreak()
			oCtx.lGrand = ( cType = C_BAND_GROUPHEADER )
			aEval = evalBand(aB)
			oCtx.lGrand = false
		elseif ensureSpace(nNeed)
			oCtx.lGrand = ( cType = C_BAND_GROUPHEADER )
			aEval = evalBand(aB)
			oCtx.lGrand = false
		}
		if cType = C_BAND_GROUPHEADER { collectBand("group header " + nLevel, aEval) else collectBand("group footer " + nLevel, aEval) }
		placeBand(aEval, nY)
		nY += aEval[1]
		if cType = C_BAND_GROUPHEADER and nLevel <= len(aOpenGroups) { aOpenGroups[nLevel] = true }
		if aB[:breakafter] { lBreakNext = true }

	func summaryOnly
		# True when a group is marked "summary only" : the detail rows are hidden
		for g = 1 to nGroups {
			if rptGet(aTpl[:groups][g], "summary", 0) { return true }
		}
		return false

	func printDetail
		nIdx = findBandIndex(C_BAND_DETAIL, 0)
		if nIdx > 0 { printBodyBand(aBands[nIdx]) }
		# Child detail bands (master/detail)
		for aB in aBands {
			if aB[:type] = C_BAND_DETAIL and aB[:source] != "" { printChildBand(aB) }
		}

	func printBodyBand aB
		aEval = evalBand(aB)
		if aEval[1] = 0 { return }
		if wantBreak(aB) and nY > nBodyStart {
			pageBreak()
			aEval = evalBand(aB)
		elseif ensureSpace(aEval[1])
			aEval = evalBand(aB)
		}
		collectBand("detail", aEval)
		placeBand(aEval, nY)
		nY += aEval[1]
		if aB[:breakafter] { lBreakNext = true }

	func printChildBand aB
		nDS = oCtx.dataSetIndex(aB[:source])
		lTemp = false
		if nDS = 0 {
			value = rptEval(aB[:sourceast], oCtx)
			if islist(value) {
				nDS = oCtx.addDataSet(rptMakeDataSet("", value, []))
				lTemp = true
			}
		}
		if nDS = 0 { return }
		nRows = len(oCtx.aDataSets[nDS][:rows])
		oCtx.pushFrame(nDS, 0)
		for r = 1 to nRows {
			oCtx.setRow(r)
			if len(aB[:filter]) > 0 and not rptBool(rptEval(aB[:filter], oCtx)) { loop }
			printBodyBand(aB)
		}
		oCtx.popFrame()
		if lTemp { oCtx.removeLastDataSet() }

	func printReportFooter
		nIdx = findBandIndex(C_BAND_REPORTFOOTER, 0)
		if nIdx = 0 { return }
		oCtx.lGrand = false
		aB = aBands[nIdx]
		aEval = evalBand(aB)
		if aEval[1] = 0 { return }
		if wantBreak(aB) and nY > nBodyStart {
			pageBreak()
			aEval = evalBand(aB)
		elseif ensureSpace(aEval[1])
			aEval = evalBand(aB)
		}
		collectBand("report footer", aEval)
		placeBand(aEval, nY)
		nY += aEval[1]

	# Band / element evaluation
	#--------------------------------------------------------------------------

	func evalBand aB
		# Returns [ height, items ]  (items relative to the band top)
		if len(aB[:visible]) > 0 and not lDesignMode {
			if not rptBool(rptEval(aB[:visible], oCtx)) { return [ 0, [] ] }
		}
		nHeight = aB[:h]
		aItems = []
		aGrown = []
		for nEl in aB[:els] {
			aItem = evalElement(nEl)
			if len(aItem) = 0 { loop }
			aItems + aItem
			if ( aElDefs[nEl][:type] = C_EL_TEXT or aElDefs[nEl][:type] = C_EL_CROSSTAB or aElDefs[nEl][:type] = C_EL_SUBREPORT ) and aElDefs[nEl][:grow] {
				if aItem[C_I_Y] + aItem[C_I_H] > nHeight { nHeight = aItem[C_I_Y] + aItem[C_I_H] }
			}
		}
		nLenItems2 = len(aItems)
		for i = 1 to nLenItems2 {
			if aElDefs[aItems[i][C_I_EL]][:stretch] {
				aItems[i][C_I_H] = nHeight - aItems[i][C_I_Y]
			}
		}
		return [ nHeight, aItems ]

	func evalParts aParts, cFormat
		nParts = len(aParts)
		if nParts = 1 and aParts[1][1] = 1 {
			value = rptEval(aParts[1][2], oCtx)
			if cFormat != "" { return rptFormat(value, cFormat) }
			return rptStr(value)
		}
		cOut = ""
		for aPart in aParts {
			if aPart[1] = 0 {
				cOut += aPart[2]
			else
				cOut += rptStr( rptEval(aPart[2], oCtx) )
			}
		}
		return cOut

	func evalRichParts aParts, cFormat
		# Like evalParts for rich text : the values of the expressions are escaped, the literal text is markup
		nParts = len(aParts)
		if nParts = 1 and aParts[1][1] = 1 {
			value = rptEval(aParts[1][2], oCtx)
			if cFormat != "" { return rptRichEscape(rptFormat(value, cFormat)) }
			return rptRichEscape(rptStr(value))
		}
		cOut = ""
		for aPart in aParts {
			if aPart[1] = 0 {
				cOut += aPart[2]
			else
				cOut += rptRichEscape(rptStr(rptEval(aPart[2], oCtx)))
			}
		}
		return cOut

	func evalElement nEl
		# Returns the display item or [] when the element is not visible
		cType = aElDefs[nEl][:type]
		if len(aElDefs[nEl][:vis]) > 0 {
			if not rptBool(rptEval(aElDefs[nEl][:vis], oCtx)) { return [] }
		}
		# The first matching formatting rule replaces the element by its variant
		for aRuleSel in aElDefs[nEl][:rulesel] {
			if rptBool(rptEval(aRuleSel[1], oCtx)) {
				nEl = aRuleSel[2]
				exit
			}
		}
		cType = aElDefs[nEl][:type]
		nX = aElDefs[nEl][:ux]
		nYpos = aElDefs[nEl][:uy]
		nW = aElDefs[nEl][:uw]
		nH = aElDefs[nEl][:uh]
		switch cType {
			case C_EL_TEXT
				if lDesignMode {
					cText = aElDefs[nEl][:text]
					if aElDefs[nEl][:rtl] { cText = rptKeepExprLtr(cText) }
				elseif aElDefs[nEl][:rich]
					cText = evalRichParts(aElDefs[nEl][:parts], aElDefs[nEl][:format])
				else
					cText = evalParts(aElDefs[nEl][:parts], aElDefs[nEl][:format])
					if aElDefs[nEl][:hidedup] {
						if cText = aDupLast[nEl] { cText = "" else aDupLast[nEl] = cText }
					}
				}
				nPad = aElDefs[nEl][:padu]
				# A text rotated by 90 or 270 degrees runs along the height of the element
				if aElDefs[nEl][:rotswap] { nFrame = nH else nFrame = nW }
				nInner = nFrame - 2 * nPad
				if substr(aElDefs[nEl][:border], "L") > 0 { nInner -= aElDefs[nEl][:bwu] }
				if substr(aElDefs[nEl][:border], "R") > 0 { nInner -= aElDefs[nEl][:bwu] }
				if aElDefs[nEl][:rich] {
					aLines = rptRichLayout(oFonts, cText, aElDefs[nEl], rptMax(nInner, 1))
					nTextH = 0
					for aRichLine in aLines { nTextH += aRichLine[3] }
				else
					aLines = oFonts.wrap(aElDefs[nEl][:font], cText, rptMax(nInner, 1), aElDefs[nEl][:wrap])
					nTextH = len(aLines) * oFonts.lineHeight(aElDefs[nEl][:font])
				}
				if aElDefs[nEl][:grow] and aElDefs[nEl][:rotdeg] = 0 and not lDesignMode {
					nNeed = nTextH + 2 * nPad
					if nNeed > nH { nH = nNeed }
				}
				return [ C_IT_TEXT, nX, nYpos, nW, nH, nEl, aLines ]
			case C_EL_LINE
				return [ C_IT_LINE, nX, nYpos, nW, nH, nEl, "" ]
			case C_EL_SHAPE
				xData = ""
				if len(aElDefs[nEl][:pparts]) > 0 {
					if lDesignMode { xData = 65 else xData = rptNum(evalParts(aElDefs[nEl][:pparts], "")) }
				}
				return [ C_IT_SHAPE, nX, nYpos, nW, nH, nEl, xData ]
			case C_EL_IMAGE
				if lDesignMode { cPath = aElDefs[nEl][:source] else cPath = evalParts(aElDefs[nEl][:parts], "") }
				return [ C_IT_IMAGE, nX, nYpos, nW, nH, nEl, rptResolvePath(cPath, cBaseDir) ]
			case C_EL_CHART
				if lDesignMode { aChart = chartSampleData(nEl) else aChart = chartData(nEl) }
				return [ C_IT_CHART, nX, nYpos, nW, nH, nEl, aChart ]
			case C_EL_SUBREPORT
				if lDesignMode { return [ C_IT_SUBREPORT, nX, nYpos, nW, nH, nEl, [ [], 0, true ] ] }
				aSub = runSubreport(nEl)
				if aElDefs[nEl][:grow] and aSub[2] > nH { nH = aSub[2] }
				return [ C_IT_SUBREPORT, nX, nYpos, nW, nH, nEl, aSub ]
			case C_EL_CROSSTAB
				if lDesignMode { aTable = crosstabSampleData(nEl) else aTable = crosstabData(nEl) }
				# A growing table takes the height of its rows (the band grows with it)
				if aElDefs[nEl][:grow] and not lDesignMode {
					nNeed = aElDefs[nEl][:rowhu] * ( 1 + len(aTable[2]) + aElDefs[nEl][:coltotals] )
					if nNeed > nH { nH = nNeed }
				}
				return [ C_IT_CROSSTAB, nX, nYpos, nW, nH, nEl, aTable ]
			case C_EL_BARCODE
				if lDesignMode { cData = aElDefs[nEl][:data] else cData = evalParts(aElDefs[nEl][:parts], "") }
				return [ C_IT_BARCODE, nX, nYpos, nW, nH, nEl, cData ]
		}
		return []

	# Design mode : items of one band with raw texts (used by the designer canvas)
	#--------------------------------------------------------------------------

	func designBandItems nBand
		return designBand(nBand)[2]

	func designBand nBand
		if not lCompiled { return [ 0, [] ] }
		oCtx = new ReportContext([], [], oAggs)
		oCtxKeep = ref(oCtx)
		return evalBand(aBands[nBand])

	func pageCount
		return len(aPages)

	func pageItems nPage
		return aPages[nPage]
