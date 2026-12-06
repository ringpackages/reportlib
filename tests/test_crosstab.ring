# Cross-tab : calculation, generation and rendering
# Run from this folder :  ring test_crosstab.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
aSales = []
aRegions = [ "North", "South", "East", "West" ]
aQuarters = [ "Q1", "Q2", "Q3", "Q4" ]
for r = 1 to 4 {
	for q = 1 to 4 {
		aSales + [ :region = aRegions[r], :quarter = aQuarters[q], :amount = r * 100 + q * 10 ]
		if r = 2 and q = 3 { aSales + [ :region = "South", :quarter = "Q3", :amount = 5 ] }
	}
}

new qApp {
	# the calculation
	aT = rptCrosstab([ "a", "a", "b", "b", "a" ], [ "x", "y", "x", "x", "x" ], [ 1, 2, 3, 4, 5 ], "sum", "asc", "asc", 0)
	check("columns", aT[1][1] = "x" and aT[1][2] = "y" and len(aT[1]) = 2)
	check("rows", aT[2][1] = "a" and aT[2][2] = "b")
	check("cell sum a/x", aT[3][1][1] = 6)
	check("empty cell b/y", aT[3][2][2] = "")
	check("row totals", aT[4][1] = 8 and aT[4][2] = 7)
	check("column totals", aT[5][1] = 13 and aT[5][2] = 2)
	check("grand total", aT[6] = 15)
	aT = rptCrosstab([ "a", "a", "b" ], [ "x", "x", "x" ], [ 2, 4, 9 ], "avg", "asc", "asc", 0)
	check("avg cell and total", aT[3][1][1] = 3 and aT[5][1] = 5)
	aT = rptCrosstab([ "a", "a", "b" ], [ "x", "y", "x" ], [ 2, 4, 9 ], "count", "totaldesc", "none", 0)
	check("count + sort by total desc", aT[3][1][1] = 1 and aT[2][1] = "a" and aT[4][1] = 2)
	aT = rptCrosstab([ "a", "b", "c" ], [ "x", "x", "x" ], [ 1, 5, 3 ], "sum", "totaldesc", "none", 2)
	check("top 2 rows by total", len(aT[2]) = 2 and aT[2][1] = "b" and aT[2][2] = "c")
	# a report
	oRep = build(false)
	check("generated", oRep.pageCount() >= 1)
	aTable = findTable(oRep)
	check("table found", len(aTable) > 0)
	check("4 regions x 4 quarters", len(aTable[2]) = 4 and len(aTable[1]) = 4)
	nSouth = find(aTable[2], "South")
	check("rows sorted by total desc (West first)", aTable[2][1] = "West")
	check("South Q3 includes the extra record", aTable[3][nSouth][3] = 200 + 30 + 5)
	check("grand total", aTable[6] = 4405)
	oRep.exportPDF("tmp_crosstab.pdf")
	check("pdf written", fexists("tmp_crosstab.pdf"))
	remove("tmp_crosstab.pdf")
	oRep = build(true)
	oRep.exportPDF("tmp_crosstab.pdf")
	check("heat map pdf written", fexists("tmp_crosstab.pdf"))
	remove("tmp_crosstab.pdf")
	oRep.exportImages("shot_crosstab", 110)
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func build lHeat
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "sales")
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.setBandProp(nDet, "visible", "0")
	nRH = oT.findBand(C_BAND_REPORTHEADER, 0)
	oT.setBandHeight(nRH, 60)
	oT.addElementTo(nRH, C_EL_CROSSTAB, [ :x = 0,:y = 20,:w = 150,:h = 30,:rows = "region",:cols = "quarter",:value = "amount",
		:cornertext = "Region / Quarter",:format = "#,##0",:heat = lHeat,:rowsort = "totaldesc" ])
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("sales", aSales, [])
	oRep.generate()
	return oRep

func findTable oRep
	for aIt in oRep.oGen.pageItems(1) {
		if aIt[1] = C_IT_CROSSTAB { return aIt[7] }
	}
	return []
