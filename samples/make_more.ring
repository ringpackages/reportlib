# Builds more sample templates : sales matrix, gradebook, stock report, certificate.
# They use cross-tabs, conditional formatting, page numbering per group, cover page, rich text and QR codes.
# (Normally you design such reports visually with reportdesigner.ring.)
# Run from this folder :  ring make_more.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

makeSalesMatrix()
makeGradebook()
makeStock()
makeCertificate()
see "More templates created." + nl

# Helpers
#------------------------------------------------------------------------------

func newPage cTitle, cDataSet, aFields, cOrient, nMargin
	oTpl = new ReportTemplate()
	oTpl.newReport()
	oTpl.setValue(:title, cTitle)
	oTpl.setValue(:dataset, cDataSet)
	oTpl.setDataSetSchema(cDataSet, aFields)
	oTpl.setPaper("A4", cOrient)
	for cKey in [ "ml", "mt", "mr", "mb" ] { oTpl.setPage(cKey, nMargin) }
	return oTpl

func addParam oTpl, cName, cDefault
	oTpl.aData[:params] + [ [ :name, cName ], [ :default, cDefault ], [ :description, "" ] ]

func ex aList, aMore
	for aItem in aMore { aList + aItem }
	return aList

func txt oTpl, nBand, x, y, w, h, cText, aMore
	return oTpl.addElementTo(nBand, C_EL_TEXT, ex([ [:x,x],[:y,y],[:w,w],[:h,h],[:text,cText] ], aMore))

func shp oTpl, nBand, x, y, w, h, aMore
	return oTpl.addElementTo(nBand, C_EL_SHAPE, ex([ [:x,x],[:y,y],[:w,w],[:h,h] ], aMore))

func lin oTpl, nBand, x, y, w, aMore
	return oTpl.addElementTo(nBand, C_EL_LINE, ex([ [:x,x],[:y,y],[:w,w],[:h,0] ], aMore))

func rule cWhen, cSet
	return [ [ "when", cWhen ], [ "set", cSet ] ]

# Sales matrix : cross-tabs with heat maps and a chart
#------------------------------------------------------------------------------

func makeSalesMatrix
	oTpl = newPage("Sales Matrix", "sales", [ "month", "region", "category", "product", "sales", "cost" ], "landscape", 12)
	nHead = oTpl.addBand(C_BAND_REPORTHEADER, 0, 160)
	nFoot = oTpl.addBand(C_BAND_PAGEFOOTER, 0, 10)
	shp(oTpl, nHead, 0, 0, 273, 20, [ [:fill,"#0d47a1"],[:fill2,"#1976d2"],[:gradient,"horizontal"],[:bordercolor,""],[:radius,2],[:shape,"rounded"] ])
	txt(oTpl, nHead, 6, 2.5, 200, 10, "Sales Matrix 2026", [ [:fontsize,20],[:bold,1],[:color,"#ffffff"] ])
	txt(oTpl, nHead, 6, 12, 200, 6, "Region, category and product pivots - every cell adds the sales of its records", [ [:fontsize,9],[:color,"#bbdefb"] ])
	txt(oTpl, nHead, 213, 6, 54, 8, "{count()} records", [ [:align,"right"],[:color,"#ffffff"],[:fontsize,10],[:bold,1] ])
	txt(oTpl, nHead, 0, 24, 132, 5, "Sales by region and category", [ [:bold,1],[:fontsize,9],[:color,"#37474f"] ])
	oTpl.addElementTo(nHead, C_EL_CROSSTAB, [ [:x,0],[:y,30],[:w,132],[:h,30],[:rows,"region"],[:cols,"category"],[:value,"sales"],
		[:cornertext,"Region"],[:format,"#,##0"],[:heat,1],[:heatcolor,"#1976d2"],[:rowsort,"totaldesc"],[:labelw,26],[:rowh,7],[:headfill,"#0d47a1"] ])
	txt(oTpl, nHead, 140, 24, 133, 5, "Share of every category", [ [:bold,1],[:fontsize,9],[:color,"#37474f"] ])
	oTpl.addElementTo(nHead, C_EL_CHART, [ [:x,140],[:y,30],[:w,133],[:h,58],[:kind,"donut"],[:title,"Sales by category"],
		[:label,"category"],[:values,"sales"],[:aggregate,"sum"],[:format,"#,##0"],[:legend,"right"],[:showvalues,0] ])
	txt(oTpl, nHead, 0, 92, 273, 5, "Units sold per product and month", [ [:bold,1],[:fontsize,9],[:color,"#37474f"] ])
	oTpl.addElementTo(nHead, C_EL_CROSSTAB, [ [:x,0],[:y,98],[:w,273],[:h,56],[:rows,"product"],[:cols,"month"],[:value,"sales"],
		[:cornertext,"Product"],[:format,"#,##0"],[:heat,1],[:heatcolor,"#2e7d32"],[:rowsort,"totaldesc"],[:colsort,"none"],
		[:labelw,38],[:rowh,7],[:headfill,"#1b5e20"],[:fontsize,7.5] ])
	lin(oTpl, nFoot, 0, 0, 273, [ [:linecolor,"#90a4ae"],[:linewidth,0.3] ])
	txt(oTpl, nFoot, 0, 2.5, 100, 5, "{#date}", [ [:fontsize,8],[:color,"#607d8b"] ])
	txt(oTpl, nFoot, 173, 2.5, 100, 5, "Page {#page} of {#pages}", [ [:fontsize,8],[:align,"right"],[:color,"#607d8b"] ])
	oTpl.saveFile("salesmatrix.rrpt")

# Gradebook : groups with their own page numbers, repeated header, conditional formatting
#------------------------------------------------------------------------------

func scoreRules
	return [ rule("{col} < 50", "color=#b71c1c; bold=1; fill=#ffebee"), rule("{col} >= 90", "color=#1b5e20; bold=1; fill=#e8f5e9") ]

func makeGradebook
	oTpl = newPage("Gradebook", "grades", [ "class", "student", "math", "science", "english", "history" ], "portrait", 12)
	oTpl.addGroup("class", "class")
	oTpl.aData[:groups][1][:restart] = 1
	oTpl.aData[:groups][1][:repeat] = 1
	oTpl.aData[:groups][1][:keep] = 1
	nHead = oTpl.addBand(C_BAND_REPORTHEADER, 0, 24)
	nColH = oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	oTpl.setBandHeight(nGH, 10)
	oTpl.setBandHeight(nGF, 12)
	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 6.5)
	nFoot = oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	nRF = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 14)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)  nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)  nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)  nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)  nRF = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
	oTpl.setBandHeight(nGH, 10)  oTpl.setBandHeight(nGF, 11)
	shp(oTpl, nHead, 0, 0, 186, 20, [ [:fill,"#4a148c"],[:fill2,"#7b1fa2"],[:gradient,"horizontal"],[:bordercolor,""],[:shape,"rounded"],[:radius,2] ])
	txt(oTpl, nHead, 5, 2.5, 140, 9, "Annual Gradebook", [ [:fontsize,18],[:bold,1],[:color,"#ffffff"] ])
	txt(oTpl, nHead, 5, 12, 150, 6, 'Scores below <b>50</b> are marked <font color="#ffcdd2"><b>red</b></font>, above <b>90</b> <font color="#c8e6c9"><b>green</b></font>', [ [:fontsize,9],[:color,"#e1bee7"],[:rich,1] ])
	txt(oTpl, nHead, 145, 5, 36, 8, "{count()} students", [ [:align,"right"],[:color,"#ffffff"],[:bold,1] ])
	aCols = [ [ "Student", 0, 50, "left" ], [ "Math", 52, 16, "right" ], [ "Science", 68, 16, "right" ], [ "English", 84, 16, "right" ], [ "History", 100, 16, "right" ], [ "Average", 118, 18, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ [:bold,1],[:align,aCol[4]],[:fill,"#37474f"],[:color,"#ffffff"],[:fontsize,9] ])
	}
	txt(oTpl, nColH, 138, 0, 48, 8, "Progress", [ [:bold,1],[:fill,"#37474f"],[:color,"#ffffff"],[:fontsize,9],[:align,"center"] ])
	txt(oTpl, nGH, 0, 1, 186, 8, "{class}", [ [:bold,1],[:fontsize,12],[:fill,"#ede7f6"],[:color,"#311b92"],[:padding,2] ])
	txt(oTpl, nGF, 0, 2, 118, 7, "{class} : {count()} students, class average {round(avg((math + science + english + history) / 4), 1)}", [ [:italic,1],[:fontsize,9] ])
	txt(oTpl, nGF, 118, 2, 18, 7, "{round(avg((math + science + english + history) / 4), 1)}", [ [:bold,1],[:align,"right"],[:fill,"#ede7f6"] ])
	lin(oTpl, nGF, 0, 0.5, 186, [ [:linecolor,"#b39ddb"],[:linewidth,0.3] ])
	txt(oTpl, nDet, 0, 0, 50, 6.5, "{student}", [ [:fontsize,9],[:rules, [ rule("#grouprow % 2 = 0", "fill=#f6f3fa") ] ] ])
	for aField in [ [ "math", 52 ], [ "science", 68 ], [ "english", 84 ], [ "history", 100 ] ] {
		aRules = []
		aRules + rule(aField[1] + " < 50", "color=#b71c1c; bold=1; fill=#ffebee")
		aRules + rule(aField[1] + " >= 90", "color=#1b5e20; bold=1; fill=#e8f5e9")
		aRules + rule("#grouprow % 2 = 0", "fill=#f6f3fa")
		txt(oTpl, nDet, aField[2], 0, 16, 6.5, "{" + aField[1] + "}", [ [:align,"right"],[:fontsize,9],[:rules,aRules] ])
	}
	cAvg = "(math + science + english + history) / 4"
	txt(oTpl, nDet, 118, 0, 18, 6.5, "{round(" + cAvg + ", 1)}", [ [:align,"right"],[:bold,1],[:fontsize,9],
		[:rules, [ rule(cAvg + " < 50", "color=#b71c1c"), rule(cAvg + " >= 85", "color=#1b5e20") ] ] ])
	shp(oTpl, nDet, 140, 1.6, 44, 3.4, [ [:shape,"pill"],[:fill,"#7b1fa2"],[:fill2,"#ba68c8"],[:gradient,"horizontal"],[:bordercolor,""],[:trackcolor,"#ede7f6"],[:percent,cAvg] ])
	lin(oTpl, nFoot, 0, 0, 186, [ [:linecolor,"#b39ddb"],[:linewidth,0.3] ])
	txt(oTpl, nFoot, 0, 2, 120, 5, "{class}", [ [:fontsize,8],[:color,"#607d8b"] ])
	txt(oTpl, nFoot, 120, 2, 66, 5, "Page {#page} of {#pages}   (sheet {#sheet}/{#sheets})", [ [:fontsize,8],[:align,"right"],[:color,"#607d8b"] ])
	txt(oTpl, nRF, 0, 3, 118, 8, "All classes : {count()} students", [ [:bold,1],[:fontsize,10] ])
	txt(oTpl, nRF, 118, 3, 18, 8, "{round(avg((math + science + english + history) / 4), 1)}", [ [:bold,1],[:align,"right"],[:fill,"#4a148c"],[:color,"#ffffff"] ])
	oTpl.saveFile("gradebook.rrpt")

# Stock report : cover page, groups, low stock rules, summary only option, closing cross-tab
#------------------------------------------------------------------------------

func makeStock
	oTpl = newPage("Inventory Report", "stock", [ "warehouse", "category", "item", "qty", "minqty", "price" ], "portrait", 12)
	addParam(oTpl, "showdetail", "1")
	addParam(oTpl, "company", "Ring Systems Ltd")
	oTpl.setPage(:startpage, 0)
	oTpl.addGroup("warehouse", "warehouse")
	oTpl.aData[:groups][1][:repeat] = 1
	oTpl.aData[:groups][1][:keep] = 1
	nHead = oTpl.addBand(C_BAND_REPORTHEADER, 0, 255)
	nPageH = oTpl.addBand(C_BAND_PAGEHEADER, 0, 8)
	nColH = oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	oTpl.setBandHeight(nGH, 10)
	oTpl.setBandHeight(nGF, 11)
	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 6)
	nFoot = oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	nRF = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 60)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)  nPageH = oTpl.findBand(C_BAND_PAGEHEADER, 0)  nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)  nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)  nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)  nRF = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
	oTpl.setBandHeight(nGH, 10)  oTpl.setBandHeight(nGF, 11)
	oTpl.setBandProp(nHead, "breakafter", 1)
	oTpl.setBandProp(nDet, "visible", "@showdetail = 1")
	# cover
	oTpl.addElementTo(nHead, C_EL_IMAGE, [ [:x,0],[:y,0],[:w,186],[:h,90],[:source,"images/banner.png"],[:fit,"cover"],[:radius,3],[:clip,"rounded"] ])
	shp(oTpl, nHead, 0, 60, 186, 30, [ [:fill,"#000000"],[:fill2,"#102a43"],[:gradient,"vertical"],[:opacity,70],[:bordercolor,""] ])
	txt(oTpl, nHead, 8, 66, 170, 16, "Inventory Report", [ [:fontsize,34],[:bold,1],[:color,"#ffffff"],[:fontname,"Georgia"] ])
	txt(oTpl, nHead, 0, 100, 186, 40,
		'Stock position of <b>{#recordcount}</b> items in three warehouses, prepared for <font color="#0d47a1"><b>{@company}</b></font>.<br><br>' +
		'Items under their <font color="#b71c1c"><b>minimum quantity</b></font> are highlighted, <font color="#b71c1c"><b>out of stock</b></font> items are shown on a red background. ' +
		'Print the report with <i>showdetail = 0</i> to get the warehouse totals only.',
		[ [:fontsize,12],[:rich,1],[:color,"#334e68"],[:valign,"top"] ])
	txt(oTpl, nHead, 0, 150, 90, 22, "{sum(qty * price)}", [ [:fontsize,28],[:bold,1],[:color,"#0d47a1"],[:format,"$ #,##0"] ])
	txt(oTpl, nHead, 0, 166, 90, 6, "total stock value", [ [:fontsize,10],[:color,"#607d8b"] ])
	txt(oTpl, nHead, 95, 150, 90, 22, "{sum(iif(qty < minqty, 1, 0))}", [ [:fontsize,28],[:bold,1],[:color,"#c62828"],[:align,"right"] ])
	txt(oTpl, nHead, 95, 166, 91, 6, "items below their minimum", [ [:fontsize,10],[:color,"#607d8b"],[:align,"right"] ])
	# page header and columns
	txt(oTpl, nPageH, 0, 1, 120, 6, "{@company} - Inventory", [ [:fontsize,8],[:color,"#607d8b"] ])
	txt(oTpl, nPageH, 120, 1, 66, 6, "{#date}", [ [:fontsize,8],[:color,"#607d8b"],[:align,"right"] ])
	aCols = [ [ "Item", 0, 56, "left" ], [ "Category", 56, 40, "left" ], [ "Qty", 96, 18, "right" ], [ "Min", 114, 18, "right" ], [ "Price", 132, 24, "right" ], [ "Value", 156, 30, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ [:bold,1],[:align,aCol[4]],[:fill,"#243b53"],[:color,"#ffffff"],[:fontsize,9],[:padding,1.5] ])
	}
	txt(oTpl, nGH, 0, 1, 186, 8, "{warehouse}", [ [:bold,1],[:fontsize,12],[:fill,"#d9e2ec"],[:color,"#102a43"],[:padding,2] ])
	txt(oTpl, nGF, 0, 2, 114, 7, "{warehouse} : {count()} items, {sum(iif(qty < minqty, 1, 0))} below minimum", [ [:italic,1],[:fontsize,9] ])
	txt(oTpl, nGF, 114, 2, 72, 7, "{sum(qty * price)}", [ [:bold,1],[:align,"right"],[:format,"$ #,##0"],[:fill,"#d9e2ec"] ])
	lin(oTpl, nGF, 0, 0.5, 186, [ [:linecolor,"#9fb3c8"],[:linewidth,0.3] ])
	aLow = [ rule("qty = 0", "color=#ffffff; fill=#c62828; bold=1"), rule("qty < minqty", "color=#b71c1c; fill=#ffebee; bold=1"), rule("#grouprow % 2 = 0", "fill=#f0f4f8") ]
	txt(oTpl, nDet, 0, 0, 56, 6, "{item}", [ [:fontsize,9],[:padding,1.5],[:rules,aLow] ])
	txt(oTpl, nDet, 56, 0, 40, 6, "{category}", [ [:fontsize,9],[:color,"#52606d"],[:rules,aLow] ])
	txt(oTpl, nDet, 96, 0, 18, 6, "{qty}", [ [:fontsize,9],[:align,"right"],[:rules,aLow] ])
	txt(oTpl, nDet, 114, 0, 18, 6, "{minqty}", [ [:fontsize,9],[:align,"right"],[:color,"#7b8794"],[:rules,aLow] ])
	txt(oTpl, nDet, 132, 0, 24, 6, "{price}", [ [:fontsize,9],[:align,"right"],[:format,"#,##0.00"],[:rules,aLow] ])
	txt(oTpl, nDet, 156, 0, 30, 6, "{qty * price}", [ [:fontsize,9],[:align,"right"],[:format,"#,##0"],[:bold,1],[:rules,aLow] ])
	lin(oTpl, nFoot, 0, 0, 186, [ [:linecolor,"#9fb3c8"],[:linewidth,0.3] ])
	txt(oTpl, nFoot, 0, 2, 100, 5, "{@company}", [ [:fontsize,8],[:color,"#607d8b"] ])
	txt(oTpl, nFoot, 100, 2, 86, 5, "Page {#page} of {#pages}", [ [:fontsize,8],[:align,"right"],[:color,"#607d8b"],[:visible,"#page > 0"] ])
	# closing summary
	txt(oTpl, nRF, 0, 2, 186, 6, "Quantity per warehouse and category", [ [:bold,1],[:fontsize,10],[:color,"#102a43"] ])
	oTpl.addElementTo(nRF, C_EL_CROSSTAB, [ [:x,0],[:y,10],[:w,186],[:h,40],[:rows,"warehouse"],[:cols,"category"],[:value,"qty"],
		[:cornertext,"Warehouse"],[:format,"#,##0"],[:heat,1],[:heatcolor,"#d84315"],[:labelw,40],[:rowh,7],[:headfill,"#243b53"] ])
	oTpl.saveFile("stock.rrpt")

# Certificate : one page per record, rich text, rotated seal, QR code
#------------------------------------------------------------------------------

func makeCertificate
	oTpl = newPage("Certificate", "awards", [ "name", "course", "grade", "date", "id" ], "landscape", 0)
	addParam(oTpl, "issuer", "Ring Academy")
	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 210)
	oTpl.setBandProp(nDet, "newpage", 1)
	shp(oTpl, nDet, 0, 0, 297, 210, [ [:fill,"#fffdf5"],[:fill2,"#f7efd6"],[:gradient,"vertical"],[:bordercolor,""] ])
	shp(oTpl, nDet, 8, 8, 281, 194, [ [:fill,""],[:bordercolor,"#b8860b"],[:borderwidth,1.4] ])
	shp(oTpl, nDet, 12, 12, 273, 186, [ [:fill,""],[:bordercolor,"#d4af37"],[:borderwidth,0.4] ])
	for aPos in [ [ 4, 4 ], [ 267, 4 ], [ 4, 180 ], [ 267, 180 ] ] {
		shp(oTpl, nDet, aPos[1], aPos[2], 26, 26, [ [:shape,"ellipse"],[:fill,"#d4af37"],[:fill2,"#8a6d1d"],[:gradient,"vertical"],[:bordercolor,"#8a6d1d"],[:borderwidth,0.5],[:opacity,85] ])
	}
	txt(oTpl, nDet, 0, 24, 297, 22, "CERTIFICATE", [ [:fontsize,48],[:bold,1],[:align,"center"],[:color,"#8a6d1d"],[:fontname,"Georgia"] ])
	txt(oTpl, nDet, 0, 46, 297, 8, "OF ACHIEVEMENT", [ [:fontsize,14],[:align,"center"],[:color,"#a0813a"],[:fontname,"Georgia"] ])
	lin(oTpl, nDet, 98, 58, 100, [ [:linecolor,"#d4af37"],[:linewidth,0.6] ])
	txt(oTpl, nDet, 30, 66, 237, 72,
		'This is to certify that<br><font size="34" face="Georgia" color="#1a237e"><b><i>{name}</i></b></font><br>' +
		'has successfully completed the course<br><font size="20" face="Georgia"><b>{course}</b></font><br>' +
		'with the grade <font size="20" color="#2e7d32"><b>{grade}</b></font>',
		[ [:fontsize,14],[:align,"center"],[:valign,"middle"],[:rich,1],[:color,"#4a4a4a"],[:fontname,"Georgia"] ])
	# seal
	shp(oTpl, nDet, 124, 146, 50, 50, [ [:shape,"ellipse"],[:fill,"#e6c35c"],[:fill2,"#9c7a1c"],[:gradient,"vertical"],[:bordercolor,"#7a5c10"],[:borderwidth,0.8],[:shadow,1.2] ])
	shp(oTpl, nDet, 129, 151, 40, 40, [ [:shape,"ellipse"],[:fill,""],[:bordercolor,"#fff3c4"],[:borderwidth,0.5] ])
	txt(oTpl, nDet, 124, 163, 50, 12, "OFFICIAL SEAL", [ [:fontsize,9],[:bold,1],[:align,"center"],[:color,"#5c4408"],[:rotate,-14] ])
	# QR and signatures
	oTpl.addElementTo(nDet, C_EL_BARCODE, [ [:x,26],[:y,150],[:w,32],[:h,32],[:kind,"qr"],[:showtext,0],[:data,"https://ring-lang.github.io/verify/{id}"] ])
	txt(oTpl, nDet, 20, 183, 44, 5, "{id}", [ [:fontsize,8],[:align,"center"],[:color,"#7a6a3a"] ])
	lin(oTpl, nDet, 200, 178, 70, [ [:linecolor,"#4a4a4a"],[:linewidth,0.3] ])
	txt(oTpl, nDet, 200, 180, 70, 6, "{@issuer}", [ [:fontsize,10],[:align,"center"],[:color,"#4a4a4a"] ])
	txt(oTpl, nDet, 200, 166, 70, 8, "{date}", [ [:fontsize,11],[:align,"center"],[:color,"#4a4a4a"] ])
	oTpl.saveFile("certificate.rrpt")
