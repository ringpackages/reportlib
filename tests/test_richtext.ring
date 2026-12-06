# Rich text : markup parsing, layout and generation
# Run from this folder :  ring test_richtext.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0

new qApp {
	oRtFonts = new ReportFonts
	aDef = [ [ "fontname", "Arial" ], [ "fontsize", 10 ], [ "bold", 0 ], [ "italic", 0 ], [ "underline", 0 ], [ "color", "#000000" ],
		 [ "wrap", 1 ], [ "font", oRtFonts.fontIndex("Arial", rptFontPx(10), 0, 0, 0) ] ]
	# tokens and styles
	aTok = rptRichTokens(oRtFonts, "Hello <b>bold</b> and <i>italic</i>", aDef)
	check("tokens : words and spaces", len(aTok) = 7)
	check("plain word keeps the base style", aTok[1][1] = "Hello" and aTok[1][5][3] = 0)
	check("bold word", aTok[3][1] = "bold" and aTok[3][5][3] = 1 and aTok[3][2] != aTok[1][2])
	check("italic word", aTok[7][1] = "italic" and aTok[7][5][4] = 1)
	aTok = rptRichTokens(oRtFonts, 'a <font color="#ff0000" size="20">big red</font> b', aDef)
	check("font color", aTok[3][3] = "#ff0000" and aTok[5][3] = "#ff0000" and aTok[1][3] = "#000000")
	check("font size", aTok[3][5][2] = 20 and aTok[7][5][2] = 10)
	aTok = rptRichTokens(oRtFonts, "<b>one<i>two</i></b>three", aDef)
	check("nested tags", aTok[1][5][3] = 1 and aTok[2][5][3] = 1 and aTok[2][5][4] = 1 and aTok[3][5][3] = 0)
	aTok = rptRichTokens(oRtFonts, "a &lt;b&gt; &amp; c<br>d", aDef)
	check("entities and br", aTok[3][1] = "<b>" and aTok[5][1] = "&" and aTok[8][4] = 2)
	# layout
	aLines = rptRichLayout(oRtFonts, "one<br>two<br>three", aDef, 100000)
	check("br makes lines", len(aLines) = 3)
	aLines = rptRichLayout(oRtFonts, "alpha beta gamma delta epsilon zeta eta theta", aDef, 400)
	check("long text wraps", len(aLines) > 1)
	aWide = rptRichLayout(oRtFonts, "alpha beta gamma delta epsilon zeta eta theta", aDef, 100000)
	check("wide text stays on one line", len(aWide) = 1)
	aLines = rptRichLayout(oRtFonts, "x <b>bold</b> y", aDef, 100000)
	check("segments merge by style", len(aLines[1][1]) = 3)
	aBig = rptRichLayout(oRtFonts, 'small <font size="30">BIG</font>', aDef, 100000)
	aPlain = rptRichLayout(oRtFonts, "small BIG", aDef, 100000)
	check("line height follows the biggest font", aBig[1][3] > aPlain[1][3])
	check("escape", rptRichEscape("a<b & c>") = "a&lt;b &amp; c&gt;")
	# a report
	aRows = [ [ [ "name", "Ann <Admin>" ], [ "qty", 5 ] ], [ [ "name", "Bob" ], [ "qty", 12 ] ] ]
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "rows")
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.setBandHeight(nDet, 8)
	oT.addElementTo(nDet, C_EL_TEXT, [ :x = 0,:y = 0,:w = 120,:h = 8,:rich = 1,
		:text = 'Name: <b>{name}</b> - qty <font color="#c62828" size="12">{qty}</font>' ])
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setData("rows", aRows, [])
	check("generated", oRep.pageCount() >= 1)
	cSegs = ""
	for aIt in oRep.oGen.pageItems(1) {
		if aIt[1] = C_IT_TEXT and len(aIt[7]) > 0 and islist(aIt[7][1]) {
			for aSeg in aIt[7][1][1] { cSegs += aSeg[1] + "|" }
		}
	}
	see "segments : " + cSegs + nl
	check("expression values are escaped", substr(cSegs, "Ann <Admin>") > 0)
	check("bold segment for the field", substr(cSegs, "Bob|") > 0)
	oRep.exportPDF("tmp_rich.pdf")
	check("pdf written", fexists("tmp_rich.pdf"))
	remove("tmp_rich.pdf")
	oRep.exportHTML("tmp_rich.html")
	cHtml = read("tmp_rich.html")
	check("html spans", substr(cHtml, "font-weight:bold") > 0 and substr(cHtml, "#c62828") > 0 and substr(cHtml, "Ann &lt;Admin&gt;") > 0)
	remove("tmp_rich.html")
	oRep.exportCSV("tmp_rich.csv")
	check("csv text", substr(read("tmp_rich.csv"), "Name: Ann <Admin> - qty 5") > 0)
	remove("tmp_rich.csv")
	oRep.exportImages("shot_rich", 110)
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }
