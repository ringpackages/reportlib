# The report file is a Ring list : writing, reading, the security check, JSON files of older versions
# Run from this folder :  ring test_ringlist.ring
load "guilib.ring"
load "reportlib.ring"

nFail = 0

new qApp {
	# 1. strings with every kind of quote, new lines, tabs and backslashes survive a round trip
	cNasty = 'He said "hi" and ' + char(39) + "bye" + char(39) + " `x`" + nl + "line2" + char(9) + "tab\path {x}"
	aList = [ [ "title", cNasty ], [ "if", 1 ], [ "n", -3.25 ], [ "big", 123456789012 ], [ "empty", [] ],
		  [ "items", [ [ [ "a", 1 ], [ "load", "v" ] ], [ [ "a", 2 ] ] ] ], [ "tags", [ "x", "y z", 3 ] ] ]
	cCode = rptListToCode(aList)
	aBack = rptCodeToList(cCode)
	check("round trip title", islist(aBack) and len(aBack) = 7 and aBack[1][2] = cNasty)
	check("round trip number", aBack[3][2] = -3.25 and aBack[4][2] = 123456789012)
	check("round trip nested", aBack[6][2][1][2][2] = "v" and aBack[6][2][2][1][2] = 2 and len(aBack[5][2]) = 0)
	check("round trip flat list", aBack[7][2][2] = "y z" and aBack[7][2][3] = 3)
	check("keyword keys are strings", substr(cCode, '"if", 1') > 0 and substr(cCode, ":title = ") > 0)
	check("file has the header", left(cCode, 27) = "# Ring Report Designer File")

	# 2. a template saved and loaded again is the same report
	oTpl = new ReportTemplate()
	oTpl.newDefaultReport()
	oTpl.setValue(:title, 'A "quoted" title')
	oTpl.saveFile("tmp_list.rrpt")
	oBack = new ReportTemplate()
	check("load saved file", oBack.loadFile("tmp_list.rrpt"))
	check("title kept", oBack.aData[:title] = 'A "quoted" title' and len(oBack.aData[:bands]) = len(oTpl.aData[:bands]))
	cFile = read("tmp_list.rrpt")
	check("file is a Ring list, not JSON", left(cFile, 1) = "#" and substr(cFile, "aReport = [") > 0 and substr(cFile, '"bands"') = 0)
	remove("tmp_list.rrpt")

	# 3. JSON files of the older versions are read
	cJson = '{ "version": 1, "title": "Old", "dataset": "", "bands": [ { "type": "detail", "level": 0, "height": 7, "elements": [] } ] }'
	oOld = new ReportTemplate()
	check("json report loads", oOld.fromCode(cJson) and oOld.aData[:title] = "Old")

	# 4. the security check : a file cannot run code
	aBad = [
		[ "a call", 'aReport = [ :bands = [] ]' + nl + 'system("echo hacked > tmp_hacked.txt")' ],
		[ "a call in a value", 'aReport = [ :bands = system("echo hacked > tmp_hacked.txt") ]' ],
		[ "load", 'load "guilib.ring"' + nl + 'aReport = [ :bands = [] ]' ],
		[ "new", 'aReport = [ :bands = [] ]' + nl + 'o = new qApp' ],
		[ "see", 'aReport = [ :bands = [] ]' + nl + 'see "hi"' ],
		[ "print", 'aReport = [ :bands = [] ]' + nl + '? "hi"' ],
		[ "a block", 'aReport = [ :bands = [] ]' + nl + '{ x = 1 }' ],
		[ "a method call", 'aReport = [ :bands = [] ]' + nl + 'x = a.b' ],
		[ "a loop", 'for x = 1 to 3 aReport = [ :bands = [] ] next' ]
	]
	for aItem in aBad {
		oBad = new ReportTemplate()
		check("refused : " + aItem[1], not oBad.fromCode(aItem[2]))
	}
	check("nothing was run", not fexists("tmp_hacked.txt"))
	remove("tmp_hacked.txt")
	oBad = new ReportTemplate()
	check("a refused file gives an error", not oBad.fromCode(aBad[1][2]) and substr(rptLastError(), "security") > 0)
	check("a file that is not a report", not oBad.fromCode("aReport = [ 1, 2 ]"))
	check("garbage", not oBad.fromCode("this is not a report"))
	check("empty", not oBad.fromCode(""))

	# 5. Report.loadFromString and the sample files
	oRep = new Report("")
	check("loadFromString (list)", oRep.loadFromString(rptListToCode(oTpl.aData)))
	check("loadFromString (json)", oRep.loadFromString(cJson))
	check("loadFromString (refused)", not oRep.loadFromString('aReport = [ :bands = [] ]' + nl + '? 1'))
	oSample = new Report("../../../samples/UsingReportLib/employees.rrpt")
	check("sample file loads", oSample.lastError() = "" and oSample.title() = "Employees by City")

	# 5b. sample data files : a Ring list or JSON, with the same security check
	aData1 = rptDataToList("aSampleData = [ :products = [ [ " + '"A", 1.5' + " ], [ " + '"B", 2' + " ] ] ]")
	check("data file : Ring list", islist(aData1) and len(aData1) = 1 and aData1[1][1] = "products" and len(aData1[1][2]) = 2 and aData1[1][2][1][2] = 1.5)
	aData2 = rptDataToList(read("../../../docs/examples/products_data.ring"))
	check("data file : the tutorial file", len(aData2) = 1 and len(aData2[1][2]) = 12 and aData2[1][2][1][1] = "Espresso Machine")
	aData3 = rptDataToList('{ "staff": [ { "name": "Ali" } ] }')
	check("data file : JSON", islist(aData3) and len(aData3) = 1 and aData3[1][1] = "staff")
	check("data file : refused", len(rptDataToList("aSampleData = [ 1 ]" + nl + "see 1")) = 0 and substr(rptLastError(), "security") > 0)
	check("data file : not a list", len(rptDataToList("this is not data")) = 0)

	# 6. undo / redo use snapshots of the list
	oTpl2 = new ReportTemplate()
	oTpl2.newDefaultReport()
	aSnap = oTpl2.snapshot()
	oTpl2.setValue(:title, "Changed")
	oTpl2.restoreSnapshot(aSnap)
	check("snapshot restore", oTpl2.aData[:title] = "Untitled Report")

	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }
