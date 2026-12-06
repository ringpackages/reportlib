# Page numbering : start page, restart per group, #sheet/#sheets, roman/alpha
# Run from this folder :  ring test_pagenum.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
aRowsData = []
for i = 1 to 60 { aRowsData + [ :grp = "G" + (floor((i-1)/20) + 1), :n = i ] }

new qApp {
	oRep = build(false, 1)
	nP = oRep.pageCount()
	see "pages: " + nP + nl
	see footer(oRep, 1) + nl
	check("continuous: last page", substr(footer(oRep, nP), "P" + nP + "/" + nP + " S" + nP + "/" + nP) = 1)
	oRep = build(false, 5)
	check("start page 5", substr(footer(oRep, 1), "P5/") = 1)
	check("roman/alpha", substr(footer(oRep, 1), " V E") > 0)
	oRep = build(true, 1)
	for k = 1 to oRep.pageCount() { see footer(oRep, k) + nl }
	check("restart: page 1 of section", substr(footer(oRep, 1), "P1/") = 1)
	check("restart: sheet continues", substr(footer(oRep, oRep.pageCount()), "S" + oRep.pageCount() + "/") > 0)
	check("restart: last page not numbered by sheet", substr(footer(oRep, oRep.pageCount()), "P" + oRep.pageCount() + "/") = 0)
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func build lRestart, nStart
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "rows")
	oT.setPage(:startpage, nStart)
	oT.setPage(:height, 100)
	oT.addGroup("g", "grp")
	if lRestart { oT.aData[:groups][1][:restart] = 1 }
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,0],[:w,40],[:h,7],[:text,"{n}"] ])
	nFoot = oT.findBand(C_BAND_PAGEFOOTER, 0)
	oT.addElementTo(nFoot, C_EL_TEXT, [ [:x,0],[:y,0],[:w,80],[:h,6],[:text,"P{#page}/{#pages} S{#sheet}/{#sheets} {roman(#page)} {alpha(#page)}"] ])
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("rows", aRowsData, [])
	oRep.generate()
	return oRep

func footer oRep, nPage
	for aIt in oRep.oGen.pageItems(nPage) {
		if aIt[1] = 1 and left(aIt[7][1], 1) = "P" and substr(aIt[7][1], " S") > 0 { return aIt[7][1] }
	}
	return ""
