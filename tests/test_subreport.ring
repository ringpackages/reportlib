# Sub-reports : a report inside a band, fed by a list of the parent row
# Run from this folder :  ring test_subreport.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
aOrders = [
	[ [:number, 1001], [:customer, "Delta"], [:items, [
		[ [:product, "Keyboard"], [:qty, 5], [:price, 20] ],
		[ [:product, "Monitor"], [:qty, 2], [:price, 100] ] ] ] ],
	[ [:number, 1002], [:customer, "Nile"], [:items, [
		[ [:product, "Laptop"], [:qty, 1], [:price, 900] ],
		[ [:product, "Mouse"], [:qty, 3], [:price, 10] ],
		[ [:product, "Cable"], [:qty, 4], [:price, 5] ] ] ] ]
]

new qApp {
	makeSub("tmp_sub_items.rrpt")
	oRep = buildParent(true)
	check("generated", oRep.pageCount() >= 1)
	aTexts = allTexts(oRep)
	check("orders printed", find(aTexts, "Order 1001 - Delta") > 0 and find(aTexts, "Order 1002 - Nile") > 0)
	check("items of order 1001", find(aTexts, "Keyboard") > 0 and find(aTexts, "Monitor") > 0)
	check("items of order 1002", find(aTexts, "Laptop") > 0 and find(aTexts, "Cable") > 0)
	check("sub-report total of order 1001 (300)", find(aTexts, "Total 300") > 0)
	check("sub-report total of order 1002 (950)", find(aTexts, "Total 950") > 0)
	check("sub-report parameter from the parent", find(aTexts, "Currency USD") > 0)
	check("one table of items per order", countSub(oRep) = 2)
	# the band grows : the second order (3 rows) is taller than the first (2 rows)
	aH = subHeights(oRep)
	see "sub-report heights : " + aH[1] + " " + aH[2] + nl
	check("band grows with the rows", aH[2] > aH[1])
	oRep.exportPDF("tmp_sub.pdf")
	check("pdf written", fexists("tmp_sub.pdf"))
	remove("tmp_sub.pdf")
	oRep.exportImages("shot_subreport", 110)
	remove("tmp_sub_items.rrpt")
	see nl + "Failures: " + nFail + nl
}

func check cName, lOk
	if lOk { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }

func makeSub cFile
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "")
	oT.aData[:params] + [ [ :name, "currency" ], [ :default, "EUR" ] ]
	# no report header / page bands content : a column header, the detail and a report footer
	oT.removeBand(oT.findBand(C_BAND_REPORTHEADER, 0))
	nCH = oT.findBand(C_BAND_COLUMNHEADER, 0)
	oT.addElementTo(nCH, C_EL_TEXT, [ [:x,0],[:y,0],[:w,60],[:h,6],[:text,"Product"],[:bold,1],[:fill,"#dde6f0"] ])
	oT.addElementTo(nCH, C_EL_TEXT, [ [:x,60],[:y,0],[:w,30],[:h,6],[:text,"Amount"],[:bold,1],[:align,"right"],[:fill,"#dde6f0"] ])
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.setBandHeight(nDet, 6)
	oT.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,0],[:w,60],[:h,6],[:text,"{product}"] ])
	oT.addElementTo(nDet, C_EL_TEXT, [ [:x,60],[:y,0],[:w,30],[:h,6],[:text,"{qty * price}"],[:align,"right"] ])
	nRF = oT.addBand(C_BAND_REPORTFOOTER, 0, 7)
	oT.addElementTo(nRF, C_EL_TEXT, [ [:x,0],[:y,0],[:w,90],[:h,6],[:text,"Total {sum(qty * price)}"],[:bold,1],[:align,"right"] ])
	oT.addElementTo(nRF, C_EL_TEXT, [ [:x,0],[:y,0],[:w,30],[:h,6],[:text,"Currency {@currency}"] ])
	oT.saveFile(cFile)

func buildParent lShared
	oT = new ReportTemplate()
	oT.newDefaultReport()
	oT.setValue("dataset", "orders")
	oT.aData[:params] + [ [ :name, "currency" ], [ :default, "USD" ] ]
	nDet = oT.findBand(C_BAND_DETAIL, 0)
	oT.setBandHeight(nDet, 8)
	oT.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,0],[:w,120],[:h,8],[:text,"Order {number} - {customer}"],[:bold,1] ])
	oT.addElementTo(nDet, C_EL_SUBREPORT, [ [:x,10],[:y,8],[:w,90],[:h,10],[:file,"tmp_sub_items.rrpt"],[:source,"items"] ])
	oRep = new Report("")
	oRep.setTemplate(oT.aData)
	oRep.setBaseDir(currentdir())
	oRep.setData("orders", aOrders, [])
	oRep.setParam("currency", "USD")
	oRep.generate()
	return oRep

func allTexts oRep
	aOut = []
	for p = 1 to oRep.pageCount() {
		for aIt in oRep.oGen.pageItems(p) {
			if aIt[1] = C_IT_SUBREPORT {
				for aSub in aIt[7][1] {
					if aSub[1] = C_IT_TEXT and len(aSub[7]) > 0 { aOut + aSub[7][1] }
				}
			elseif aIt[1] = C_IT_TEXT and len(aIt[7]) > 0
				aOut + aIt[7][1]
			}
		}
	}
	return aOut

func countSub oRep
	nCount = 0
	for aIt in oRep.oGen.pageItems(1) { if aIt[1] = C_IT_SUBREPORT { nCount++ } }
	return nCount

func subHeights oRep
	aOut = []
	for aIt in oRep.oGen.pageItems(1) { if aIt[1] = C_IT_SUBREPORT { aOut + aIt[5] } }
	return aOut
