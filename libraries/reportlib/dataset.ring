/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/dataset.ring
**	Purpose : Data sets (Ring lists used as report data) and the evaluation context
**
**	A data set is created from ordinary Ring lists, three shapes are supported
**
**	(1) 2D list (rows of values) + column names
**		aRows = [ [ "Ali", 30 ], [ "Sara", 25 ] ]
**		setData( "people", aRows, [ "name", "age" ] )
**
**	(2) List of hash tables (rows are lists of [ key, value ] pairs)
**		aRows = [ [ :name = "Ali", :age = 30 ], [ :name = "Sara", :age = 25 ] ]
**		setData( "people", aRows )
**
**	(3) Single hash table (one record) - used for headers, company data, etc.
**		setRecord( "company", [ :name = "Future Co", :city = "Cairo" ] )
**
**	A field value may itself be a list (nested rows) - detail bands can use it
**	as a child data set (master/detail reports).
*/

# Data set = hash table :
#	:name    data set name
#	:kind    1 = array rows, 2 = hash rows
#	:fields  field names
#	:lfields field names in lower case (for lookup)
#	:rows    the rows

func rptMakeDataSet cName, aData, aColumns
	nKind = 1
	aFields = []
	if not islist(aData) { aData = [] }
	if islist(aColumns) and len(aColumns) > 0 {
		for cField in aColumns { aFields + rptStr(cField) }
	elseif len(aData) > 0 and rptIsHashRow(aData[1])
		nKind = 2
		aFields = rptCollectKeys(aData)
	else
		nMax = 0
		nLenData2 = len(aData)
		for i = 1 to rptMin(nLenData2, 50) {
			if islist(aData[i]) and len(aData[i]) > nMax { nMax = len(aData[i]) }
		}
		for i = 1 to nMax { aFields + ( "col" + i ) }
	}
	aLower = []
	for cField in aFields { aLower + lower(cField) }
	return [
		:name = cName,
		:kind = nKind,
		:fields = aFields,
		:lfields = aLower,
		:rows = aData
	]

func rptCollectKeys aRows
	# Field names of hash rows (union of the keys of the first rows)
	aFields = []
	nLenRows = len(aRows)
	for i = 1 to rptMin(nLenRows, 100) {
		aRow = aRows[i]
		if not islist(aRow) { loop }
		for aPair in aRow {
			if islist(aPair) and len(aPair) = 2 and isstring(aPair[1]) {
				if find(aFields, aPair[1]) = 0 { aFields + aPair[1] }
			}
		}
	}
	return aFields

func rptMakeRecordDataSet cName, aHash
	return rptMakeDataSet(cName, [ aHash ], [])

func rptDSRowCount aDS
	return len(aDS[:rows])

# Evaluation context
#-----------------------------------------------------------------------------
# The context gives expressions access to the current record(s), parameters,
# system variables and aggregates.  A master/detail report pushes one frame per
# level (frame 1 = main data set, frame 2 = child rows, ...)

class ReportContext

	aDataSets  = []		# all data sets (hash tables)
	aFrameDS   = []		# frame -> data set index
	aFrameRow  = []		# frame -> current row number
	aParams    = []		# [ [ "name", value ], ... ]  (lower case names)
	oAggs      = NULL
	lGrand     = false	# true while printing header bands (report totals)
	nPage      = 1
	nPages     = 1
	nSheet     = 1
	nSheets    = 1
	nRow       = 0		# record number in the main data set
	nGroupRow  = 0		# record number in the innermost group
	nRecords   = 0
	cTitle     = ""
	cDate      = ""
	cTime      = ""
	lFound     = false	# set by rawValue()

	func init aDS, aPar, oAggregates
		aDataSets = aDS
		oAggs = ref(oAggregates)
		aParams = []
		for aParam in aPar {
			aParams + [ lower(aParam[1]), aParam[2] ]
		}
		cDate = date()
		cTime = time()

	func dataSetIndex cName
		cName = lower(cName)
		nLenDataSets = len(aDataSets)
		for i = 1 to nLenDataSets {
			if lower(aDataSets[i][:name]) = cName { return i }
		}
		return 0

	func addDataSet aDS
		aDataSets + aDS
		return len(aDataSets)

	func removeLastDataSet
		del(aDataSets, len(aDataSets))

	func pushFrame nDS, nRowNumber
		aFrameDS + nDS
		aFrameRow + nRowNumber

	func popFrame
		del(aFrameDS, len(aFrameDS))
		del(aFrameRow, len(aFrameRow))

	func setRow nRowNumber
		aFrameRow[len(aFrameRow)] = nRowNumber

	func frameCount
		return len(aFrameDS)

	func clearFrames
		aFrameDS = []
		aFrameRow = []

	func rawValue nFrame, cKey
		# Value of a field from a frame (lFound tells if the field exists)
		nDS = aFrameDS[nFrame]
		nIdx = find(aDataSets[nDS][:lfields], cKey)
		lFound = ( nIdx > 0 )
		if nIdx = 0 { return "" }
		nRowNumber = aFrameRow[nFrame]
		if nRowNumber < 1 or nRowNumber > len(aDataSets[nDS][:rows]) { return "" }
		if aDataSets[nDS][:kind] = 1 {
			if nIdx > len(aDataSets[nDS][:rows][nRowNumber]) { return "" }
			return aDataSets[nDS][:rows][nRowNumber][nIdx]
		}
		nPos = find(aDataSets[nDS][:rows][nRowNumber], aDataSets[nDS][:fields][nIdx], 1)
		if nPos = 0 { return "" }
		return aDataSets[nDS][:rows][nRowNumber][nPos][2]

	func fieldValue cName
		cKey = lower(cName)
		nFrames = len(aFrameDS)
		nStart = nFrames
		if left(cKey, 7) = "master." {
			cKey = substr(cKey, 8)
			nStart = nFrames - 1
		elseif substr(cKey, ".") > 0
			# dataset.field
			nDot = substr(cKey, ".")
			nDS = dataSetIndex(left(cKey, nDot - 1))
			if nDS > 0 {
				cField = substr(cKey, nDot + 1)
				for f = nFrames to 1 step -1 {
					if aFrameDS[f] = nDS {
						v = rawValue(f, cField)
						if lFound { return v }
					}
				}
				# not an active frame : use the first record
				aFrameDS + nDS
				aFrameRow + 1
				v = rawValue(len(aFrameDS), cField)
				del(aFrameDS, len(aFrameDS))
				del(aFrameRow, len(aFrameRow))
				return v
			}
		}
		for f = nStart to 1 step -1 {
			v = rawValue(f, cKey)
			if lFound { return v }
		}
		return ""

	func paramValue cName
		nPos = find(aParams, cName, 1)
		if nPos = 0 { return "" }
		return aParams[nPos][2]

	func sysValue cName
		switch cName {
			case "page"		return nPage
			case "pages"		return nPages
			case "sheet"		return nSheet
			case "sheets"		return nSheets
			case "row"		return nRow
			case "grouprow"		return nGroupRow
			case "recordcount"	return nRecords
			case "date"		return cDate
			case "time"		return cTime
			case "now"		return cDate + " " + cTime
			case "datetime"		return cDate + " " + cTime
			case "title"		return cTitle
			case "reportname"	return cTitle
		}
		return ""

	func aggValue nID
		return oAggs.value(nID, lGrand)
