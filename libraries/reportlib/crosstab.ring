/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/crosstab.ring
**	Purpose : Cross-tab (pivot table) calculation
*/

func rptCrosstab aRowKeys, aColKeys, aValues, cAggregate, cRowSort, cColSort, nTopRows
	# aRowKeys, aColKeys, aValues : one entry per source record.
	# Returns [ column labels, row labels, matrix (rows x columns, "" = no data),
	#           row totals, column totals, grand total ]
	cAggregate = lower(cAggregate)
	aRows = []
	aCols = []
	nRecords = len(aValues)
	aRowOf = []
	aColOf = []
	for i = 1 to nRecords {
		cR = rptStr(aRowKeys[i])
		cC = rptStr(aColKeys[i])
		nR = find(aRows, cR)
		if nR = 0 { aRows + cR  nR = len(aRows) }
		nC = find(aCols, cC)
		if nC = 0 { aCols + cC  nC = len(aCols) }
		aRowOf + nR
		aColOf + nC
	}
	nRows = len(aRows)
	nCols = len(aCols)
	# Accumulators : [ sum, count, min, max ] for every cell, row, column and the grand total
	aCell = []
	for r = 1 to nRows {
		aLine = []
		for c = 1 to nCols { aLine + [ 0, 0, 0, 0 ] }
		aCell + aLine
	}
	aRowAcc = []
	for r = 1 to nRows { aRowAcc + [ 0, 0, 0, 0 ] }
	aColAcc = []
	for c = 1 to nCols { aColAcc + [ 0, 0, 0, 0 ] }
	aGrand = [ 0, 0, 0, 0 ]
	for i = 1 to nRecords {
		nV = rptNum(aValues[i])
		rptCtAdd(aCell[aRowOf[i]][aColOf[i]], nV)
		rptCtAdd(aRowAcc[aRowOf[i]], nV)
		rptCtAdd(aColAcc[aColOf[i]], nV)
		rptCtAdd(aGrand, nV)
	}
	# Row and column order
	aRowIdx = rptCtOrder(aRows, aRowAcc, cRowSort, cAggregate)
	aColIdx = rptCtOrder(aCols, aColAcc, cColSort, cAggregate)
	nTopRows = floor(rptNum(nTopRows))
	if nTopRows > 0 {
		nRowCount = len(aRowIdx)
		while nRowCount > nTopRows {
			del(aRowIdx, nRowCount)
			nRowCount--
		}
	}
	aColLabels = []
	for c in aColIdx { aColLabels + aCols[c] }
	aRowLabels = []
	aMatrix = []
	aRowTot = []
	for r in aRowIdx {
		aRowLabels + aRows[r]
		aLine = []
		for c in aColIdx {
			if aCell[r][c][2] = 0 { aLine + "" else aLine + rptCtValue(aCell[r][c], cAggregate) }
		}
		aMatrix + aLine
		aRowTot + rptCtValue(aRowAcc[r], cAggregate)
	}
	aColTot = []
	for c in aColIdx { aColTot + rptCtValue(aColAcc[c], cAggregate) }
	return [ aColLabels, aRowLabels, aMatrix, aRowTot, aColTot, rptCtValue(aGrand, cAggregate) ]

func rptCtAdd aAcc, nValue
	if aAcc[2] = 0 {
		aAcc[3] = nValue
		aAcc[4] = nValue
	else
		if nValue < aAcc[3] { aAcc[3] = nValue }
		if nValue > aAcc[4] { aAcc[4] = nValue }
	}
	aAcc[1] = aAcc[1] + nValue
	aAcc[2] = aAcc[2] + 1

func rptCtValue aAcc, cAggregate
	switch cAggregate {
		case "count"	return aAcc[2]
		case "avg"
			if aAcc[2] = 0 { return 0 }
			return aAcc[1] / aAcc[2]
		case "min"	return aAcc[3]
		case "max"	return aAcc[4]
	}
	return aAcc[1]

func rptCtOrder aLabels, aAcc, cSort, cAggregate
	# Index order of the labels : asc / desc by label, totalasc / totaldesc by total, none = first seen
	aIdx = []
	nLenLabels = len(aLabels)
	for i = 1 to nLenLabels { aIdx + i }
	cSort = lower(cSort)
	if cSort = "asc" or cSort = "desc" { return rptMergeSort(aLabels, aIdx, cSort = "desc") }
	if cSort = "totalasc" or cSort = "totaldesc" {
		aTotals = []
		nLenLabels = len(aLabels)
		for i = 1 to nLenLabels { aTotals + rptCtValue(aAcc[i], cAggregate) }
		return rptMergeSort(aTotals, aIdx, cSort = "totaldesc")
	}
	return aIdx
