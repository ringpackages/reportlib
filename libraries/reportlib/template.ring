/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/template.ring
**	Purpose : Report template model (bands, elements, groups, parameters)
**
**	The template is plain Ring data (lists/hash tables) so it can be saved as
**	JSON and manipulated easily.  ReportTemplate wraps this data and provides
**	the operations used by the designer and by the engine.
**
**	All sizes in the template are in millimeters.
*/

# Default values of the element properties (only non default values are saved)
func rptElementDefaults cType
	aCommon = [
		:x = 0, :y = 0, :w = 30, :h = 6,
		:name = "", :visible = "", :stretch = 0, :rotate = 0, :rules = []
	]
	switch cType {
		case C_EL_TEXT
			return rptMergeLists(aCommon, [
				:text = "Text",
				:fontname = C_RPT_DEFAULTFONT, :fontsize = C_RPT_DEFAULTSIZE,
				:bold = 0, :italic = 0, :underline = 0,
				:color = "#000000", :fill = "", :fill2 = "", :gradient = "vertical",
				:align = "left", :valign = "middle", :rotate = 0, :opacity = 100,
				:wrap = 1, :grow = 0, :format = "", :rich = 0, :rtl = "",
				:border = "", :bordercolor = "#000000", :borderwidth = 0.2,
				:padding = 0.8, :hidedup = 0
			])
		case C_EL_LINE
			return rptMergeLists(aCommon, [
				:style = "horizontal", :linecolor = "#000000",
				:linewidth = 0.3, :pen = "solid"
			])
		case C_EL_SHAPE
			return rptMergeLists(aCommon, [
				:shape = "rect", :fill = "", :fill2 = "", :gradient = "vertical",
				:bordercolor = "#000000", :borderwidth = 0.3, :pen = "solid", :radius = 2,
				:opacity = 100, :shadow = 0, :percent = "", :trackcolor = "#e3e8ee"
			])
		case C_EL_IMAGE
			return rptMergeLists(aCommon, [
				:source = "", :fit = "keep", :border = "",
				:bordercolor = "#000000", :borderwidth = 0.2, :fill = "",
				:fill2 = "", :gradient = "vertical", :clip = "", :radius = 2, :opacity = 100
			])
		case C_EL_CHART
			return rptMergeLists(aCommon, [
				:kind = "bar", :title = "", :source = "", :label = "", :values = "",
				:seriesnames = "", :aggregate = "sum", :sort = "none", :top = 0,
				:stacked = 0, :showvalues = 1, :grid = 1, :legend = "auto",
				:colors = "", :format = "",
				:fontname = C_RPT_DEFAULTFONT, :fontsize = 8,
				:fill = "#ffffff", :fill2 = "", :gradient = "vertical",
				:bordercolor = "#d9e0e7", :borderwidth = 0.2,
				:titlecolor = "#1d2b36", :textcolor = "#52606d"
			])
		case C_EL_CROSSTAB
			return rptMergeLists(aCommon, [
				:source = "", :rows = "", :cols = "", :value = "", :aggregate = "sum",
				:rowsort = "asc", :colsort = "asc", :toprows = 0,
				:format = "", :empty = "", :rowtotals = 1, :coltotals = 1, :totallabel = "Total",
				:cornertext = "", :rowh = 6, :labelw = 35, :grow = 1,
				:fontname = C_RPT_DEFAULTFONT, :fontsize = 8,
				:headfill = "#37474f", :headcolor = "#ffffff",
				:labelfill = "#eef2f5", :labelcolor = "#1d2b36", :textcolor = "#263238",
				:totalfill = "#dfe6ec", :zebra = 1, :zebrafill = "#f7f9fb",
				:heat = 0, :heatcolor = "#2e86de",
				:gridcolor = "#d5dde4", :bordercolor = "#b0bec5", :borderwidth = 0.2
			])
		case C_EL_SUBREPORT
			return rptMergeLists(aCommon, [
				:file = "", :source = "", :params = "", :grow = 1
			])
		case C_EL_BARCODE
			return rptMergeLists(aCommon, [
				:data = "123456789", :kind = "code39", :showtext = 1,
				:qrlevel = "M", :quiet = 2, :fill = "",
				:color = "#000000", :fontname = C_RPT_DEFAULTFONT, :fontsize = 8
			])
	}
	return aCommon

func rptMergeLists aBase, aOverride
	# Merge two hash tables (second one wins)
	aOut = aBase
	for aPair in aOverride {
		if not islist(aPair) or len(aPair) < 2 { loop }
		if rptHasKey(aOut, aPair[1]) { aOut[aPair[1]] = aPair[2] else aOut + aPair }
	}
	return aOut

func rptBandTitle cType
	switch cType {
		case C_BAND_REPORTHEADER	return "Report Header"
		case C_BAND_PAGEHEADER		return "Page Header"
		case C_BAND_COLUMNHEADER	return "Column Header"
		case C_BAND_GROUPHEADER		return "Group Header"
		case C_BAND_DETAIL		return "Detail"
		case C_BAND_GROUPFOOTER		return "Group Footer"
		case C_BAND_REPORTFOOTER	return "Report Footer"
		case C_BAND_PAGEFOOTER		return "Page Footer"
	}
	return cType

func rptBandRank cType
	# Printing order of the bands
	switch cType {
		case C_BAND_REPORTHEADER	return 1
		case C_BAND_PAGEHEADER		return 2
		case C_BAND_COLUMNHEADER	return 3
		case C_BAND_GROUPHEADER		return 4
		case C_BAND_DETAIL		return 5
		case C_BAND_GROUPFOOTER		return 6
		case C_BAND_REPORTFOOTER	return 7
		case C_BAND_PAGEFOOTER		return 8
	}
	return 9

class ReportTemplate

	aData = []		# the template (hash table)
	cFileName = ""		# last loaded/saved file
	lModified = false

	func init
		newReport()

	# New / Load / Save
	#--------------------------------------------------------------------------

	func newReport
		aData = [
			:version = C_RPT_FORMAT,
			:title = "Untitled Report",
			:dataset = "",
			:filter = "",
			:sort = "",
			:sampledata = "",
			:page = defaultPage(),
			:datasets = [],
			:params = [],
			:groups = [],
			:bands = [],
			:nextid = 1
		]
		cFileName = ""
		lModified = false

	func defaultPage
		return [
			:size = "A4", :orientation = "portrait",
			:width = 210, :height = 297,
			:ml = 15, :mt = 15, :mr = 15, :mb = 15, :startpage = 1, :rtl = 0
		]

	func newDefaultReport
		# A new report with the usual bands
		newReport()
		addBand(C_BAND_REPORTHEADER, 0, 18)
		addBand(C_BAND_PAGEHEADER, 0, 8)
		addBand(C_BAND_COLUMNHEADER, 0, 8)
		addBand(C_BAND_DETAIL, 0, 7)
		addBand(C_BAND_PAGEFOOTER, 0, 10)
		nW = contentWidth()
		addElementTo(1, C_EL_TEXT, [ :x = 0,:y = 2,:w = nW,:h = 12,:text = "Report Title",
			:fontsize = 20,:bold = 1,:align = "center" ])
		addElementTo(5, C_EL_LINE, [ :x = 0,:y = 0,:w = nW,:h = 0 ])
		addElementTo(5, C_EL_TEXT, [ :x = 0,:y = 2,:w = 60,:h = 6,:text = "{#date}",:fontsize = 8 ])
		addElementTo(5, C_EL_TEXT, [ :x = nW-60,:y = 2,:w = 60,:h = 6,
			:text = "Page {#page} of {#pages}",:fontsize = 8,:align = "right" ])
		lModified = false

	func toCode
		# The text of the report file : a Ring list
		return rptListToCode(aData)

	func fromCode cText
		# A report file : a Ring list that passes the security check (or JSON of the older versions)
		rptSetError("")
		aNew = rptCodeToList(cText)
		if not islist(aNew) or not rptHasKey(aNew, "bands") {
			if rptLastError() = "" { return rptSetError("Invalid report file") }
			return false
		}
		aData = aNew
		normalize()
		return true

	func snapshot
		# For undo / redo : a copy of the data
		return aData

	func restoreSnapshot aSnapshot
		aData = aSnapshot
		normalize()

	func toJson
		return rptListToJson(aData)

	func fromJson cJson
		aNew = rptJsonToList(cJson)
		if not islist(aNew) or not rptHasKey(aNew, "bands") {
			return rptSetError("Invalid report file")
		}
		aData = aNew
		normalize()
		return true

	func loadFile cFile
		if not fexists(cFile) { return rptSetError("File not found : " + cFile) }
		if not fromCode(rptReadText(cFile)) { return false }
		cFileName = cFile
		lModified = false
		return true

	func saveFile cFile
		if cFile = "" { cFile = cFileName }
		if cFile = "" { return rptSetError("No file name") }
		rptWriteText(cFile, toCode())
		cFileName = cFile
		lModified = false
		return true

	func normalize
		# Make sure all required keys exist (files written by other versions)
		aDefault = [
			:version = C_RPT_FORMAT, :title = "", :dataset = "",
			:filter = "", :sort = "", :sampledata = "", :page = defaultPage(),
			:datasets = [], :params = [], :groups = [], :bands = [],
			:nextid = 1
		]
		for aPair in aDefault {
			if not rptHasKey(aData, aPair[1]) { aData + aPair }
		}
		aData[:page] = rptMergeLists(defaultPage(), aData[:page])
		# Assign element ids when missing
		nMaxID = 0
		for aBand in aData[:bands] {
			for aEl in aBand[:elements] {
				nID = rptGet(aEl, "id", 0)
				if nID > nMaxID { nMaxID = nID }
			}
		}
		aData[:nextid] = nMaxID + 1
		nLenDataBands2 = len(aData[:bands])
		for b = 1 to nLenDataBands2 {
			if not rptHasKey(aData[:bands][b], "elements") { aData[:bands][b][:elements] = [] }
			nLenDataBandsBElements2 = len(aData[:bands][b][:elements])
			for e = 1 to nLenDataBandsBElements2 {
				if rptGet(aData[:bands][b][:elements][e], "id", 0) = 0 {
					aData[:bands][b][:elements][e][:id] = aData[:nextid]
					aData[:nextid]++
				}
			}
		}
		sortBands()

	# Report properties
	#--------------------------------------------------------------------------

	func getValue cKey
		return aData[cKey]

	func setValue cKey, value
		aData[cKey] = value
		lModified = true

	func page cKey
		return aData[:page][cKey]

	func setPage cKey, value
		aData[:page][cKey] = value
		lModified = true

	func setPaper cName, cOrientation
		# Set paper size and orientation (the width/height keys are always the final size)
		nW = 210
		nH = 297
		aSize = C_RPT_PAPERS[cName]
		if islist(aSize) { nW = aSize[1] nH = aSize[2] }
		if cName = "Custom" {
			nW = aData[:page][:width]
			nH = aData[:page][:height]
			if aData[:page][:orientation] = "landscape" and nW > nH {
				nT = nW nW = nH nH = nT	# normalize to portrait values first
			}
		}
		if cOrientation = "landscape" { nT = nW nW = nH nH = nT }
		aData[:page][:size] = cName
		aData[:page][:orientation] = cOrientation
		aData[:page][:width] = nW
		aData[:page][:height] = nH
		lModified = true

	func pageWidth
		return aData[:page][:width]

	func pageHeight
		return aData[:page][:height]

	func contentWidth
		return aData[:page][:width] - aData[:page][:ml] - aData[:page][:mr]

	func contentHeight
		return aData[:page][:height] - aData[:page][:mt] - aData[:page][:mb]

	func mirrorLayout
		# Right to left : every element goes to the opposite side of the page (the first
		# column of a table goes to the right) ; text alignments, borders and margins are
		# swapped too, and the report is marked right to left. Calling it twice restores the layout.
		nW = contentWidth()
		nLenDataBands2 = len(aData[:bands])
		for b = 1 to nLenDataBands2 {
			nLenDataBandsBElements2 = len(aData[:bands][b][:elements])
			for e = 1 to nLenDataBandsBElements2 {
				aEl = aData[:bands][b][:elements][e]
				nElW = rptNum(rptGet(aEl, "w", 30))
				aData[:bands][b][:elements][e][:x] = nW - rptNum(rptGet(aEl, "x", 0)) - nElW
				if aEl[:type] != C_EL_TEXT and aEl[:type] != C_EL_IMAGE { loop }
				if aEl[:type] = C_EL_TEXT {
					cAlign = rptGet(aEl, "align", "left")
					if cAlign = "left" {
						aData[:bands][b][:elements][e][:align] = "right"
					elseif cAlign = "right"
						aData[:bands][b][:elements][e][:align] = "left"
					}
				}
				cBorder = upper(rptGet(aEl, "border", ""))
				if cBorder != "" {
					cNew = ""
					nLenBorder = len(cBorder)
					for i = 1 to nLenBorder {
						c = cBorder[i]
						if c = "L" { c = "R" elseif c = "R" c = "L" }
						cNew += c
					}
					aData[:bands][b][:elements][e][:border] = cNew
				}
			}
		}
		nLeft = aData[:page][:ml]
		aData[:page][:ml] = aData[:page][:mr]
		aData[:page][:mr] = nLeft
		if rptNum(rptGet(aData[:page], "rtl", 0)) != 0 { aData[:page][:rtl] = 0 else aData[:page][:rtl] = 1 }
		lModified = true

	# Data sets (schema used by the designer - field names only)
	#--------------------------------------------------------------------------

	func dataSetNames
		aNames = []
		for aDS in aData[:datasets] { aNames + aDS[:name] }
		return aNames

	func fieldNames cDataSet
		for aDS in aData[:datasets] {
			if lower(aDS[:name]) = lower(cDataSet) { return aDS[:fields] }
		}
		return []

	func setDataSetSchema cName, aFields
		nLenDataDatasets = len(aData[:datasets])
		for i = 1 to nLenDataDatasets {
			if lower(aData[:datasets][i][:name]) = lower(cName) {
				aData[:datasets][i][:fields] = aFields
				lModified = true
				return
			}
		}
		aData[:datasets] + [ :name = cName, :fields = aFields ]
		lModified = true

	func removeDataSetSchema cName
		nLenDataDatasets = len(aData[:datasets])
		for i = 1 to nLenDataDatasets {
			if lower(aData[:datasets][i][:name]) = lower(cName) {
				del(aData[:datasets], i)
				lModified = true
				return
			}
		}

	# Parameters : [ :name, :default, :description ]
	#--------------------------------------------------------------------------

	func paramNames
		aNames = []
		for aParam in aData[:params] { aNames + aParam[:name] }
		return aNames

	func defaultParams
		aOut = []
		for aParam in aData[:params] { aOut + [ aParam[:name], aParam[:default] ] }
		return aOut

	# Groups : [ :name, :expr, :newpage ]
	#--------------------------------------------------------------------------

	func groupCount
		return len(aData[:groups])

	func addGroup cName, cExpr
		aData[:groups] + [ :name = cName, :expr = cExpr, :newpage = 0, :restart = 0, :keep = 0, :minrows = 1,
			 :desc = 0, :repeat = 0, :summary = 0 ]
		nLevel = len(aData[:groups])
		addBand(C_BAND_GROUPHEADER, nLevel, 8)
		addBand(C_BAND_GROUPFOOTER, nLevel, 8)
		lModified = true
		return nLevel

	func removeGroup nLevel
		# Remove the group and its bands, re-number the deeper groups
		del(aData[:groups], nLevel)
		nLenDataBands2 = len(aData[:bands])
		for b = nLenDataBands2 to 1 step -1 {
			cType = aData[:bands][b][:type]
			if cType = C_BAND_GROUPHEADER or cType = C_BAND_GROUPFOOTER {
				nBandLevel = aData[:bands][b][:level]
				if nBandLevel = nLevel {
					del(aData[:bands], b)
				elseif nBandLevel > nLevel
					aData[:bands][b][:level] = nBandLevel - 1
				}
			}
		}
		sortBands()
		lModified = true

	func moveGroup nLevel, nDir
		# Swap a group with the previous (nDir = -1) or the next one (nDir = 1) : its bands follow
		nOther = nLevel + nDir
		if nOther < 1 or nOther > len(aData[:groups]) { return false }
		aTemp = aData[:groups][nLevel]
		aData[:groups][nLevel] = aData[:groups][nOther]
		aData[:groups][nOther] = aTemp
		nLenDataBands2 = len(aData[:bands])
		for b = 1 to nLenDataBands2 {
			cType = aData[:bands][b][:type]
			if cType = C_BAND_GROUPHEADER or cType = C_BAND_GROUPFOOTER {
				nBandLevel = aData[:bands][b][:level]
				if nBandLevel = nLevel {
					aData[:bands][b][:level] = nOther
				elseif nBandLevel = nOther
					aData[:bands][b][:level] = nLevel
				}
			}
		}
		sortBands()
		lModified = true
		return true

	# Bands
	#--------------------------------------------------------------------------

	func bandCount
		return len(aData[:bands])

	func bandType nBand
		return aData[:bands][nBand][:type]

	func bandLevel nBand
		return rptGet(aData[:bands][nBand], "level", 0)

	func bandHeight nBand
		return aData[:bands][nBand][:height]

	func setBandHeight nBand, nHeight
		aData[:bands][nBand][:height] = rptMax(nHeight, 1)
		lModified = true

	func bandTitle nBand
		cType = aData[:bands][nBand][:type]
		cTitle = rptBandTitle(cType)
		nLevel = rptGet(aData[:bands][nBand], "level", 0)
		if nLevel > 0 { cTitle += " " + nLevel }
		if cType = C_BAND_DETAIL and rptGet(aData[:bands][nBand], "source", "") != "" {
			cTitle = "Detail (" + aData[:bands][nBand][:source] + ")"
		}
		return cTitle

	func findBand cType, nLevel
		nLenDataBands = len(aData[:bands])
		for i = 1 to nLenDataBands {
			if aData[:bands][i][:type] = cType and rptGet(aData[:bands][i], "level", 0) = nLevel {
				return i
			}
		}
		return 0

	func hasBand cType
		return findBand(cType, 0) > 0

	func addBand cType, nLevel, nHeight
		# Returns the band index
		aBand = [
			:type = cType, :level = nLevel, :height = nHeight,
			:visible = "", :newpage = 0, :breakafter = 0, :breakwhen = "", :source = "", :filter = "",
			:elements = []
		]
		aData[:bands] + aBand
		sortBands()
		lModified = true
		# Find it again (after sorting) : the last band with this type/level
		nFound = 0
		nLenDataBands = len(aData[:bands])
		for i = 1 to nLenDataBands {
			if aData[:bands][i][:type] = cType and aData[:bands][i][:level] = nLevel { nFound = i }
		}
		return nFound

	func removeBand nBand
		del(aData[:bands], nBand)
		lModified = true

	func sortBands
		# Keep the bands in printing order (stable, using the rank, level and order)
		aKeys = []
		aIdx = []
		nLenDataBands = len(aData[:bands])
		for i = 1 to nLenDataBands {
			cType = aData[:bands][i][:type]
			nLevel = rptGet(aData[:bands][i], "level", 0)
			nKey = rptBandRank(cType) * 10000 + i
			if cType = C_BAND_GROUPHEADER {
				nKey = rptBandRank(cType) * 10000 + nLevel * 100 + i / 1000
			but cType = C_BAND_GROUPFOOTER
				nKey = rptBandRank(cType) * 10000 + (99 - nLevel) * 100 + i / 1000
			}
			aKeys + nKey
			aIdx + i
		}
		aIdx = rptMergeSort(aKeys, aIdx, false)
		aNew = []
		for i in aIdx { aNew + aData[:bands][i] }
		aData[:bands] = aNew

	func setBandProp nBand, cKey, value
		aData[:bands][nBand][cKey] = value
		lModified = true

	func bandProp nBand, cKey, defaultValue
		return rptGet(aData[:bands][nBand], cKey, defaultValue)

	# Elements
	#--------------------------------------------------------------------------

	func elementCount nBand
		return len(aData[:bands][nBand][:elements])

	func nextID
		nID = aData[:nextid]
		aData[:nextid] = nID + 1
		return nID

	func addElementTo nBand, cType, aProps
		# Add an element, aProps = hash table of non default properties
		aEl = aProps
		insert(aEl, 0, [ "type", cType ])
		nID = nextID()
		insert(aEl, 0, [ "id", nID ])
		aData[:bands][nBand][:elements] + aEl
		lModified = true
		return aEl[:id]

	func addElementNamed nBand, cType, aProps
		nID = addElementTo(nBand, cType, aProps)
		return nID

	func findElement nID
		# Returns [ band, element ] positions or [0,0]
		nLenDataBands = len(aData[:bands])
		for b = 1 to nLenDataBands {
			nLenDataBandsBElements = len(aData[:bands][b][:elements])
			for e = 1 to nLenDataBandsBElements {
				if aData[:bands][b][:elements][e][:id] = nID { return [ b, e ] }
			}
		}
		return [ 0, 0 ]

	func elementType nID
		aPos = findElement(nID)
		if aPos[1] = 0 { return "" }
		return aData[:bands][aPos[1]][:elements][aPos[2]][:type]

	func elementProp nID, cKey
		# Effective value (the default value when the property is not stored)
		aPos = findElement(nID)
		if aPos[1] = 0 { return "" }
		aEl = aData[:bands][aPos[1]][:elements][aPos[2]]
		if rptHasKey(aEl, cKey) { return aEl[cKey] }
		return rptGet(rptElementDefaults(aEl[:type]), cKey, "")

	func setElementProp nID, cKey, value
		aPos = findElement(nID)
		if aPos[1] = 0 { return }
		aData[:bands][aPos[1]][:elements][aPos[2]][cKey] = value
		lModified = true

	func removeElement nID
		aPos = findElement(nID)
		if aPos[1] = 0 { return }
		del(aData[:bands][aPos[1]][:elements], aPos[2])
		lModified = true

	func elementBand nID
		return findElement(nID)[1]

	func moveElementToBand nID, nBand
		aPos = findElement(nID)
		if aPos[1] = 0 or aPos[1] = nBand { return }
		aEl = aData[:bands][aPos[1]][:elements][aPos[2]]
		del(aData[:bands][aPos[1]][:elements], aPos[2])
		aData[:bands][nBand][:elements] + aEl
		lModified = true

	func elementIDs nBand
		aIDs = []
		for aEl in aData[:bands][nBand][:elements] { aIDs + aEl[:id] }
		return aIDs

	func allElementIDs
		aIDs = []
		nLenDataBands = len(aData[:bands])
		for b = 1 to nLenDataBands {
			for aEl in aData[:bands][b][:elements] { aIDs + aEl[:id] }
		}
		return aIDs

	func copyElement nID
		# Returns a copy of the element data (without id)
		aPos = findElement(nID)
		if aPos[1] = 0 { return [] }
		aCopy = aData[:bands][aPos[1]][:elements][aPos[2]]
		del(aCopy, find(aCopy, "id", 1))
		return aCopy

	func pasteElement nBand, aCopy
		aEl = aCopy
		nID = nextID()
		insert(aEl, 0, [ "id", nID ])
		aData[:bands][nBand][:elements] + aEl
		lModified = true
		return aEl[:id]

	func bringToFront nID
		aPos = findElement(nID)
		if aPos[1] = 0 { return }
		aEl = aData[:bands][aPos[1]][:elements][aPos[2]]
		del(aData[:bands][aPos[1]][:elements], aPos[2])
		aData[:bands][aPos[1]][:elements] + aEl
		lModified = true

	func sendToBack nID
		aPos = findElement(nID)
		if aPos[1] = 0 { return }
		aEl = aData[:bands][aPos[1]][:elements][aPos[2]]
		del(aData[:bands][aPos[1]][:elements], aPos[2])
		insert(aData[:bands][aPos[1]][:elements], 0, aEl)
		lModified = true

	func nameInUse cName, nExceptID
		# True if another element already has this name (the name is only a label, so the designer just warns)
		if cName = "" { return false }
		for nID in allElementIDs() {
			if nID != nExceptID and elementProp(nID, "name") = cName { return true }
		}
		return false

	func uniqueName cPrefix
		# A free element name like text1, text2 ...
		nCount = 1
		while true {
			cName = cPrefix + nCount
			lFree = true
			nLenDataBands = len(aData[:bands])
			for b = 1 to nLenDataBands {
				for aEl in aData[:bands][b][:elements] {
					if rptGet(aEl, "name", "") = cName { lFree = false exit }
				}
				if not lFree { exit }
			}
			if lFree { return cName }
			nCount++
		}
