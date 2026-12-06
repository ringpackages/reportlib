# Grouping : descending order, repeated header, summary only, moving groups
# Run from this folder :  ring test_grouping.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
aRowsData = []
for i = 1 to 30 { aRowsData + [ :g = "A", :h = "x", :n = i ] }
for i = 1 to 3 { aRowsData + [ :g = "B", :h = "y", :n = 100 + i ] }
for i = 1 to 3 { aRowsData + [ :g = "C", :h = "x", :n = 200 + i ] }

new qApp {
	# descending
	oRep = build("desc")
	aHeads = allTexts(oRep, "HEAD ")
	check("descending order C B A", len(aHeads) = 3 and aHeads[1] = "HEAD C" and aHeads[3] = "HEAD A")
	# ascending default
	oRep = build("")
	aHeads = allTexts(oRep, "HEAD ")
	check("ascending default A B C", aHeads[1] = "HEAD A" and aHeads[3] = "HEAD C")
	# repeat header : group A (30 rows) spans pages
	oRep = build("")
	nPlain = len(allTexts(oRep, "HEAD A"))
	oRep = build("repeat")
	nRepeat = len(allTexts(oRep, "HEAD A"))
	see "HEAD A printed " + nPlain + " time(s), with repeat " + nRepeat + nl
	check("header printed once without repeat", nPlain = 1)
	check("header repeated on continued pages", nRepeat > 1 and nRepeat = oRep.pageCount() - 0 - nPagesWithoutA(oRep))
	check("other groups not repeated", len(allTexts(oRep, "HEAD B")) = 1)
	# summary only
	oRep = build("summary")
	check("summary : no detail rows", len(allTexts(oRep, "row ")) = 0)
	check("summary : group headers kept", len(allTexts(oRep, "HEAD ")) = 3)
	# move groups : outer group becomes "h" (x, y)
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.addGroup("g", "g")
	oT.addGroup("h", "h")
	check("move down", oT.moveGroup(1, 1))
	check("groups swapped", oT.aData[:groups][1][:expr] = "h" and oT.aData[:groups][2][:expr] = "g")
	nHead1 = oT.findBand(C_BAND_GROUPHEADER, 1)
	nHead2 = oT.findBand(C_BAND_GROUPHEADER, 2)
	check("header bands follow the level", nHead1 > 0 and nHead2 > nHead1)
	check("cannot move past the end", not oT.moveGroup(2, 1))
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func build cMode
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "rows")
	oT.setPage(:height, 120)
	oT.addGroup("g", "g")
	if cMode = "desc" { oT.aData[:groups][1][:desc] = 1 }
	if cMode = "repeat" { oT.aData[:groups][1][:repeat] = 1 }
	if cMode = "summary" { oT.aData[:groups][1][:summary] = 1 }
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.addElementTo(nDet, C_EL_TEXT, [ :x = 0,:y = 0,:w = 40,:h = 7,:text = "row {n}" ])
	nGH = oT.findBand(C_BAND_GROUPHEADER, 1)
	oT.addElementTo(nGH, C_EL_TEXT, [ :x = 0,:y = 0,:w = 40,:h = 7,:text = "HEAD {g}" ])
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("rows", aRowsData, [])
	oRep.generate()
	return oRep

func allTexts oRep, cPrefix
	aOut = []
	for p = 1 to oRep.pageCount() {
		for aIt in oRep.oGen.pageItems(p) {
			if aIt[1] = 1 and len(aIt[7]) > 0 and left(aIt[7][1], len(cPrefix)) = cPrefix { aOut + aIt[7][1] }
		}
	}
	return aOut

func nPagesWithoutA oRep
	# pages that hold no row of group A (none here : A starts on page 1 and spans pages)
	nCount = 0
	for p = 1 to oRep.pageCount() {
		lA = false
		for aIt in oRep.oGen.pageItems(p) {
			if aIt[1] = 1 and len(aIt[7]) > 0 and left(aIt[7][1], 4) = "row " and number(substr(aIt[7][1], 5)) <= 30 { lA = true exit }
		}
		if not lA { nCount++ }
	}
	return nCount
