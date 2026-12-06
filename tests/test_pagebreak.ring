# Page break controls : break after / break when / cover page / keep group together / widow rows
# Run from this folder :  ring test_pagebreak.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
aRowsData = []
for i = 1 to 5 { aRowsData + [ :g = "A", :n = i ] }
for i = 1 to 8 { aRowsData + [ :g = "B", :n = 100 + i ] }
aThree = []
for i = 1 to 9 { aThree + [ :g = "G" + (floor((i-1)/3) + 1), :n = i ] }

new qApp {
	# break after every group footer : 3 groups -> 3 pages
	oRep = build(aThree, "", 0, "break")
	check("break after group footer : 3 pages", oRep.pageCount() = 3)
	# break before every 4th detail row : rows 1..10 -> 3 pages
	oRep = build(aThree, "", 0, "when")
	check("break when : 3 pages", oRep.pageCount() = 3)
	# cover page : report header alone on page 1
	oRep = build(aThree, "", 0, "cover")
	nCover = oRep.pageCount()
	oRep = build(aThree, "", 0, "none")
	check("cover adds one page", nCover = oRep.pageCount() + 1)
	oRep = build(aThree, "", 0, "cover")
	check("cover : page 1 has no detail rows", countDetail(oRep, 1) = 0 and countDetail(oRep, 2) > 0)
	# keep together : group B starts on a new page only when keep is on
	oRep = build(aRowsData, "grp", 0, "none")
	nPageB1 = pageOfHeader(oRep, "B")
	oRep = build(aRowsData, "grp", 1, "none")
	nPageB2 = pageOfHeader(oRep, "B")
	see "header B without keep on page " + nPageB1 + ", with keep on page " + nPageB2 + nl
	check("without keep : B header shares page 1", nPageB1 = 1)
	check("with keep : B moves to the next page", nPageB2 = 2)
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func build aRows, cGroup, nKeep, cMode
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "rows")
	oT.setPage(:height, 150)
	oT.addGroup("g", "g")
	oT.aData[:groups][1][:keep] = nKeep
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.addElementTo(nDet, C_EL_TEXT, [ :x = 0,:y = 0,:w = 40,:h = 7,:text = "row {n}" ])
	nGH = oT.findBand(C_BAND_GROUPHEADER, 1)
	oT.addElementTo(nGH, C_EL_TEXT, [ :x = 0,:y = 0,:w = 40,:h = 7,:text = "HEAD {g}" ])
	if cMode = "break" {
		oT.setBandProp(oT.findBand(C_BAND_GROUPFOOTER, 1), "breakafter", 1)
	elseif cMode = "when"
		oT.setBandProp(nDet, "breakwhen", "#row > 1 and (#row - 1) % 4 = 0")
	elseif cMode = "cover"
		oT.setBandProp(oT.findBand(C_BAND_REPORTHEADER, 0), "breakafter", 1)
	}
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("rows", aRows, [])
	oRep.generate()
	return oRep

func countDetail oRep, nPage
	nCount = 0
	for aIt in oRep.oGen.pageItems(nPage) {
		if aIt[1] = 1 and left(aIt[7][1], 4) = "row " { nCount++ }
	}
	return nCount

func pageOfHeader oRep, cGroup
	for p = 1 to oRep.pageCount() {
		for aIt in oRep.oGen.pageItems(p) {
			if aIt[1] = 1 and aIt[7][1] = "HEAD " + cGroup { return p }
		}
	}
	return 0
