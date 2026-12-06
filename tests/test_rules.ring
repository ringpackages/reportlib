# Conditional formatting : rules on an element (first true rule wins)
# Run from this folder :  ring test_rules.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
oTplJson = ""
nTextID = 0
aRowsData = []
for i = 1 to 10 { aRowsData + [ :n = i, :name = "Item" + i ] }

new qApp {
	oRep = build()
	nPages = oRep.pageCount()
	check("generated", nPages >= 1)
	aColors = []
	aBold = []
	aTexts = []
	for aIt in oRep.oGen.pageItems(1) {
		if aIt[1] = 1 and left(aIt[7][1], 4) = "Item" {
			aDef = oRep.oGen.aElDefs[aIt[6]]
			aColors + aDef[:color]
			aBold + aDef[:bold]
			aTexts + aIt[7][1]
		}
	}
	check("10 rows", len(aTexts) = 10)
	check("row 1 default color", aColors[1] = "#000000" and aBold[1] = 0)
	check("row 4 matches 2nd rule", aColors[4] = "#1565c0")
	check("row 4 bold from rule 2", aBold[4] = 1)
	check("row 8 matches first rule", aColors[8] = "#c62828" and aBold[8] = 1)
	check("row 10 first rule wins over second", aColors[10] = "#c62828")
	# round trip through JSON
	oT = new ReportTemplate()
	oT.fromJson(oTplJson)
	aRules = oT.elementProp(nTextID, "rules")
	check("rules saved in json", islist(aRules) and len(aRules) = 2 and rptGet(aRules[1], "when", "") = "n >= 8")
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func build
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "rows")
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	nTextID = oT.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,0],[:w,40],[:h,7],[:text,"{name}"],
		[:rules, [
			[ [ "when", "n >= 8" ], [ "set", "color=#c62828; bold=1" ] ],
			[ [ "when", "n >= 4" ], [ "set", "color=#1565c0; bold=1; fill=#e3f2fd" ] ]
		] ] ])
	oTplJson = oT.toJson()
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("rows", aRowsData, [])
	oRep.generate()
	return oRep
