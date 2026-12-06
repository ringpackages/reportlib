# Builds the advanced sample templates : invoice, product catalog, staff directory.
# They use gradients, shadows, rounded/clipped images, data bars and conditional elements.
# (Normally you design such reports visually with reportdesigner.ring.)
# Run from this folder :  ring make_advanced.ring
load "guilib.ring"
load "reportlib.ring"

makeInvoice()
makeCatalog()
makeDirectory()
makeDashboard()
see "Advanced templates created." + nl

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
	oTpl.aData[:params] + [ :name = cName, :default = cDefault, :description = "" ]

func ex aList, aMore
	for aItem in aMore { aList + aItem }
	return aList

func txt oTpl, nBand, x, y, w, h, cText, aMore
	oTpl.addElementTo(nBand, C_EL_TEXT, ex([ :x = x,:y = y,:w = w,:h = h,:text = cText ], aMore))

func shp oTpl, nBand, x, y, w, h, aMore
	oTpl.addElementTo(nBand, C_EL_SHAPE, ex([ :x = x,:y = y,:w = w,:h = h ], aMore))

func img oTpl, nBand, x, y, w, h, cSource, aMore
	oTpl.addElementTo(nBand, C_EL_IMAGE, ex([ :x = x,:y = y,:w = w,:h = h,:source = cSource ], aMore))

func lin oTpl, nBand, x, y, w, aMore
	oTpl.addElementTo(nBand, C_EL_LINE, ex([ :x = x,:y = y,:w = w,:h = 0 ], aMore))

# Invoice
#------------------------------------------------------------------------------

func makeInvoice
	oTpl = newPage("Invoice", "items", [ "product", "note", "qty", "price" ], "portrait", 0)
	addParam(oTpl, "company", "Ring Systems Ltd.")
	addParam(oTpl, "invoiceno", "INV-2026-0142")
	addParam(oTpl, "date", "12 March 2026")
	addParam(oTpl, "due", "11 April 2026")
	addParam(oTpl, "customer", "Nile Software Co.")
	addParam(oTpl, "address", "27 Corniche El Nil, Cairo")
	addParam(oTpl, "tax", "14")
	addParam(oTpl, "status", "paid")

	nHead = oTpl.addBand(C_BAND_REPORTHEADER, 0, 84)
	# banner and branding
	img(oTpl, nHead, 0, 0, 210, 50, "images/banner.png", [:fit = "cover"])
	img(oTpl, nHead, 15, 10, 24, 24, "images/logo.png", [:fit = "keep"])
	txt(oTpl, nHead, 43, 11, 100, 10, "{@company}", [:fontname = "Georgia",:fontsize = 20,:bold = 1,:color = "#ffffff"])
	txt(oTpl, nHead, 43, 22, 100, 6, "Software  -  Consulting  -  Support", [:fontsize = 9,:color = "#9fb7c7"])
	shp(oTpl, nHead, 148, 10, 47, 14, [:shape = "pill",:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",
		:bordercolor = "",:shadow = 0.8])
	txt(oTpl, nHead, 148, 10, 47, 14, "INVOICE", [:fontsize = 15,:bold = 1,:color = "#ffffff",:align = "center"])
	txt(oTpl, nHead, 120, 30, 75, 6.5, "{@invoiceno}", [:fontsize = 11,:bold = 1,:color = "#ffffff",:align = "right"])
	# info cards
	shp(oTpl, nHead, 15, 40, 86, 38, [:shape = "rounded",:radius = 3,:fill = "#ffffff",:bordercolor = "#e0e8ef",
		:borderwidth = 0.3,:shadow = 1])
	shp(oTpl, nHead, 15, 40, 3, 38, [:shape = "rect",:fill = "#00c6ff",:fill2 = "#0072ff",:bordercolor = ""])
	txt(oTpl, nHead, 22, 43, 70, 5, "BILLED TO", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nHead, 22, 50, 76, 8, "{@customer}", [:fontsize = 14,:bold = 1,:color = "#1d2b36"])
	txt(oTpl, nHead, 22, 59, 76, 6, "{@address}", [:fontsize = 9.5,:color = "#52606d"])
	txt(oTpl, nHead, 22, 66, 76, 6, "Payment terms : 30 days", [:fontsize = 9.5,:color = "#52606d"])
	shp(oTpl, nHead, 109, 40, 86, 38, [:shape = "rounded",:radius = 3,:fill = "#ffffff",:bordercolor = "#e0e8ef",
		:borderwidth = 0.3,:shadow = 1])
	txt(oTpl, nHead, 115, 43, 35, 5, "ISSUED", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nHead, 115, 49, 40, 7, "{@date}", [:fontsize = 11,:bold = 1,:color = "#1d2b36"])
	txt(oTpl, nHead, 155, 43, 35, 5, "DUE", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nHead, 155, 49, 38, 7, "{@due}", [:fontsize = 11,:bold = 1,:color = "#c0392b"])
	txt(oTpl, nHead, 115, 59, 35, 5, "ITEMS", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nHead, 115, 65, 40, 7, "{#recordcount}", [:fontsize = 11,:bold = 1,:color = "#1d2b36"])
	txt(oTpl, nHead, 155, 59, 35, 5, "CURRENCY", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nHead, 155, 65, 38, 7, "USD", [:fontsize = 11,:bold = 1,:color = "#1d2b36"])

	oTpl.addBand(C_BAND_PAGEHEADER, 0, 3)

	nCol = oTpl.addBand(C_BAND_COLUMNHEADER, 0, 11)
	shp(oTpl, nCol, 15, 1, 180, 9, [:shape = "rounded",:radius = 2,:fill = "#263238",:fill2 = "#455a64",
		:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nCol, 19, 1, 12, 9, "#", [:bold = 1,:color = "#ffffff",:fontsize = 9])
	txt(oTpl, nCol, 29, 1, 80, 9, "DESCRIPTION", [:bold = 1,:color = "#ffffff",:fontsize = 9])
	txt(oTpl, nCol, 110, 1, 18, 9, "QTY", [:bold = 1,:color = "#ffffff",:fontsize = 9,:align = "right"])
	txt(oTpl, nCol, 130, 1, 26, 9, "PRICE", [:bold = 1,:color = "#ffffff",:fontsize = 9,:align = "right"])
	txt(oTpl, nCol, 160, 1, 31, 9, "AMOUNT", [:bold = 1,:color = "#ffffff",:fontsize = 9,:align = "right"])

	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 11)
	shp(oTpl, nDet, 15, 0, 180, 11, [:shape = "rect",:fill = "#f3f7fb",:bordercolor = "",:visible = "#row % 2 = 0"])
	txt(oTpl, nDet, 19, 0, 12, 11, "{#row}", [:color = "#00a0e0",:bold = 1,:fontsize = 10])
	txt(oTpl, nDet, 29, 1, 80, 6, "{product}", [:bold = 1,:fontsize = 10.5,:color = "#1d2b36"])
	txt(oTpl, nDet, 29, 6, 80, 5, "{note}", [:fontsize = 8,:color = "#7b8da0"])
	txt(oTpl, nDet, 110, 0, 18, 11, "{qty}", [:align = "right",:fontsize = 10])
	txt(oTpl, nDet, 130, 0, 26, 11, "{price}", [:align = "right",:format = "#,##0.00",:fontsize = 10])
	txt(oTpl, nDet, 160, 0, 31, 11, "{qty * price}", [:align = "right",:format = "#,##0.00",:bold = 1,:fontsize = 10.5])
	lin(oTpl, nDet, 15, 10.9, 180, [:linecolor = "#e3eaf1",:linewidth = 0.2])

	nFoot = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 78)
	# totals card
	shp(oTpl, nFoot, 115, 6, 80, 44, [:shape = "rounded",:radius = 3,:fill = "#ffffff",:bordercolor = "#e0e8ef",
		:borderwidth = 0.3,:shadow = 1])
	txt(oTpl, nFoot, 120, 9, 38, 6, "Subtotal", [:color = "#52606d",:fontsize = 10])
	txt(oTpl, nFoot, 155, 9, 36, 6, "{sum(qty * price)}", [:align = "right",:format = "#,##0.00",:fontsize = 10,:bold = 1])
	txt(oTpl, nFoot, 120, 17, 38, 6, "Tax ({@tax}%)", [:color = "#52606d",:fontsize = 10])
	txt(oTpl, nFoot, 155, 17, 36, 6, "{sum(qty * price) * @tax / 100}", [:align = "right",:format = "#,##0.00",:fontsize = 10,:bold = 1])
	lin(oTpl, nFoot, 120, 26, 71, [:linecolor = "#dfe7ef"])
	shp(oTpl, nFoot, 119, 29, 72, 17, [:shape = "pill",:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",
		:bordercolor = "",:shadow = 0.8])
	txt(oTpl, nFoot, 126, 29, 28, 17, "TOTAL", [:bold = 1,:color = "#d9f1ff",:fontsize = 10])
	txt(oTpl, nFoot, 150, 29, 36, 17, "{sum(qty * price) * (1 + @tax / 100)}", [:align = "right",:format = "$#,##0.00",
		:bold = 1,:color = "#ffffff",:fontsize = 15])
	# notes
	txt(oTpl, nFoot, 15, 6, 90, 6, "NOTES", [:fontsize = 8,:bold = 1,:color = "#7b8da0"])
	txt(oTpl, nFoot, 15, 12, 90, 22, 'Thank you for your business. Payment is due <b>within 30 days</b>. Bank transfer details are listed on the <i>back of this page</i>. Late payments may incur a <font color="#c62828"><b>1.5% monthly fee</b></font>.', [:fontsize = 9,:color = "#52606d",:valign = "top",:rich = 1])
	oTpl.addElementTo(nFoot, C_EL_BARCODE, [:x = 15,:y = 36,:w = 28,:h = 28,:kind = "qr",:qrlevel = "M",:showtext = 0,
		:data = "https://pay.example.com/invoice/{@invoiceno}",:color = "#1d2b36",:quiet = 1])
	txt(oTpl, nFoot, 15, 64, 30, 4.5, "Scan to pay online", [:fontsize = 6.5,:color = "#7b8da0",:align = "center"])
	oTpl.addElementTo(nFoot, C_EL_BARCODE, [:x = 50,:y = 36,:w = 52,:h = 15,:data = "{@invoiceno}",:kind = "code128",
		:showtext = 1,:fontsize = 7,:color = "#263238"])
	# PAID stamp : text rotated by -12 degrees with a border
	txt(oTpl, nFoot, 56, 57, 30, 12, "PAID", [:bold = 1,:fontsize = 17,:color = "#27ae60",:align = "center",
		:rotate = -12,:border = "LTRB",:bordercolor = "#27ae60",:borderwidth = 0.8,:visible = "@status = 'paid'"])
	# signature
	lin(oTpl, nFoot, 135, 68, 60, [:linecolor = "#9aa8b5",:pen = "dot"])
	txt(oTpl, nFoot, 135, 69, 60, 5, "Authorized signature", [:fontsize = 8,:color = "#7b8da0",:align = "center"])

	nPF = oTpl.addBand(C_BAND_PAGEFOOTER, 0, 14)
	shp(oTpl, nPF, 0, 11, 210, 3, [:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nPF, 15, 3, 120, 6, "{@company}  -  www.ring-lang.net", [:fontsize = 8,:color = "#7b8da0"])
	txt(oTpl, nPF, 135, 3, 60, 6, "Page {#page} of {#pages}", [:fontsize = 8,:color = "#7b8da0",:align = "right"])
	oTpl.saveFile("invoice.rrpt")

# Product catalog (landscape) : groups, cards, data bars, KPI tiles
#------------------------------------------------------------------------------

func makeCatalog
	oTpl = newPage("Product Catalog", "products", [ "name", "category", "description", "price", "stock", "rating", "image" ],
		"landscape", 0)
	oTpl.addGroup("category", "category")
	oTpl.setValue(:sort, "name")
	addParam(oTpl, "season", "Spring 2026")

	oTpl.addBand(C_BAND_REPORTHEADER, 0, 72)
	oTpl.addBand(C_BAND_PAGEHEADER, 0, 4)
	oTpl.addBand(C_BAND_DETAIL, 0, 34)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 12)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	img(oTpl, nHead, 0, 0, 297, 52, "images/banner.png", [:fit = "cover"])
	img(oTpl, nHead, 14, 11, 26, 26, "images/logo.png", [:fit = "keep"])
	txt(oTpl, nHead, 46, 10, 180, 14, "Product Catalog", [:fontname = "Georgia",:fontsize = 28,:bold = 1,:color = "#ffffff"])
	txt(oTpl, nHead, 46, 26, 180, 8, "{@season}  -  {#recordcount} products", [:fontsize = 12,:color = "#9fb7c7"])
	# corner ribbon : a shape and a text rotated by 45 degrees
	shp(oTpl, nHead, 244, 14.5, 70, 9, [:shape = "rect",:fill = "#ff5f6d",:fill2 = "#ffc371",:gradient = "horizontal",
		:bordercolor = "",:rotate = 45,:shadow = 0.6])
	txt(oTpl, nHead, 244, 14.5, 70, 9, "SPRING SALE", [:bold = 1,:fontsize = 10,:color = "#ffffff",:align = "center",:rotate = 45])
	# tilted product photo
	img(oTpl, nHead, 196, 6, 22, 22, "images/product3.png", [:fit = "cover",:clip = "rounded",:radius = 2,:border = "LTRB",
		:bordercolor = "#ffffff",:borderwidth = 1,:rotate = -8])
	# KPI tiles overlapping the banner
	aTiles = [ [ "PRODUCTS", "{count()}", "#00c6ff", "#0072ff", "" ],
		   [ "INVENTORY VALUE", "{sum(price * stock)}", "#f7971e", "#ffd200", "$#,##0" ],
		   [ "AVERAGE PRICE", "{avg(price)}", "#11998e", "#38ef7d", "$#,##0.00" ],
		   [ "AVERAGE RATING", "{avg(rating)}", "#ee0979", "#ff6a00", "0.0" ] ]
	nLenTiles = len(aTiles)
	for i = 1 to nLenTiles {
		nX = 14 + (i - 1) * 69
		shp(oTpl, nHead, nX, 38, 63, 28, [:shape = "rounded",:radius = 4,:fill = aTiles[i][3],:fill2 = aTiles[i][4],
			:gradient = "horizontal",:bordercolor = "",:shadow = 1.2])
		txt(oTpl, nHead, nX + 5, 41, 53, 6, aTiles[i][1], [:fontsize = 8,:bold = 1,:color = "#e6f3ff"])
		txt(oTpl, nHead, nX + 5, 48, 53, 14, aTiles[i][2], [:fontsize = 22,:bold = 1,:color = "#ffffff",
			:format = aTiles[i][5]])
	}

	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	oTpl.setBandHeight(nGH, 16)
	shp(oTpl, nGH, 14, 3, 269, 10, [:shape = "pill",:fill = "#243b55",:fill2 = "#141e30",:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nGH, 22, 3, 150, 10, "{upper(category)}", [:bold = 1,:color = "#ffffff",:fontsize = 11])
	txt(oTpl, nGH, 190, 3, 85, 10, "{@season}", [:color = "#9fb7c7",:fontsize = 9,:align = "right"])

	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	shp(oTpl, nDet, 14, 2, 269, 30, [:shape = "rounded",:radius = 3,:fill = "#ffffff",:fill2 = "#f4f7fb",:gradient = "horizontal",
		:bordercolor = "#e0e8ef",:borderwidth = 0.3,:shadow = 0.8])
	img(oTpl, nDet, 18, 5, 24, 24, "{image}", [:fit = "cover",:clip = "rounded",:radius = 3,:border = "LTRB",
		:bordercolor = "#ffffff",:borderwidth = 0.6])
	txt(oTpl, nDet, 48, 5, 110, 7.5, "{name}", [:fontname = "Georgia",:bold = 1,:fontsize = 14,:color = "#1d2b36"])
	txt(oTpl, nDet, 48, 12.5, 110, 12, "{description}", [:fontsize = 9,:color = "#52606d",:valign = "top"])
	# stock bar
	txt(oTpl, nDet, 165, 6, 40, 5, "STOCK  {stock}", [:fontsize = 7.5,:bold = 1,:color = "#7b8da0"])
	shp(oTpl, nDet, 165, 11, 45, 4, [:shape = "pill",:fill = "#38ef7d",:fill2 = "#11998e",:gradient = "horizontal",
		:bordercolor = "",:percent = "iif(stock > 100, 100, stock)"])
	# rating bar
	txt(oTpl, nDet, 165, 17, 40, 5, "RATING  {rating}", [:fontsize = 7.5,:bold = 1,:color = "#7b8da0"])
	shp(oTpl, nDet, 165, 22, 45, 4, [:shape = "pill",:fill = "#ffd200",:fill2 = "#f7971e",:gradient = "horizontal",
		:bordercolor = "",:percent = "rating * 20"])
	# price tag
	shp(oTpl, nDet, 222, 8, 54, 18, [:shape = "pill",:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",
		:bordercolor = "",:shadow = 0.7])
	txt(oTpl, nDet, 222, 8, 54, 18, "{price}", [:format = "$#,##0.00",:bold = 1,:fontsize = 17,:color = "#ffffff",:align = "center"])
	# low stock badge
	shp(oTpl, nDet, 262, 3, 19, 6, [:shape = "pill",:fill = "#ff5f6d",:fill2 = "#ffc371",:gradient = "horizontal",
		:bordercolor = "",:visible = "stock < 10"])
	txt(oTpl, nDet, 262, 3, 19, 6, "LOW", [:fontsize = 7,:bold = 1,:color = "#ffffff",:align = "center",:visible = "stock < 10"])

	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	oTpl.setBandHeight(nGF, 12)
	lin(oTpl, nGF, 14, 1, 269, [:linecolor = "#cfd9e3",:pen = "dash"])
	txt(oTpl, nGF, 14, 2, 180, 7, "{category}  -  {count()} products  -  stock value {format(sum(price * stock), '$#,##0')}", [:fontsize = 9,:italic = 1,:color = "#52606d"])

	nPF = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nPF, 0, 9, 297, 3, [:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nPF, 14, 2, 150, 6, "{@season} catalog", [:fontsize = 8,:color = "#7b8da0"])
	txt(oTpl, nPF, 223, 2, 60, 6, "Page {#page} of {#pages}", [:fontsize = 8,:color = "#7b8da0",:align = "right"])
	oTpl.saveFile("catalog.rrpt")

# Staff directory : circular avatars, department badges, salary bars
#------------------------------------------------------------------------------

func makeDirectory
	oTpl = newPage("Staff Directory", "staff", [ "name", "position", "department", "email", "phone", "salary", "avatar" ],
		"portrait", 0)
	oTpl.setValue(:sort, "name")

	oTpl.addBand(C_BAND_REPORTHEADER, 0, 62)
	oTpl.addBand(C_BAND_PAGEHEADER, 0, 4)
	oTpl.addBand(C_BAND_DETAIL, 0, 33)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 12)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	shp(oTpl, nHead, 0, 0, 210, 58, [:fill = "#614385",:fill2 = "#516395",:gradient = "vertical",:bordercolor = ""])
	shp(oTpl, nHead, 150, -22, 90, 90, [:shape = "ellipse",:fill = "#ffffff",:bordercolor = "",:opacity = 10])
	shp(oTpl, nHead, 125, 20, 60, 60, [:shape = "ellipse",:fill = "#ffffff",:bordercolor = "",:opacity = 8])
	shp(oTpl, nHead, -15, 30, 55, 55, [:shape = "ellipse",:fill = "#ffffff",:bordercolor = "",:opacity = 7])
	txt(oTpl, nHead, 18, 14, 150, 18, "Staff Directory", [:fontname = "Georgia",:fontsize = 32,:bold = 1,:color = "#ffffff"])
	txt(oTpl, nHead, 18, 33, 150, 8, "Ring Systems Ltd.  -  {#recordcount} people  -  {#date}", [:fontsize = 11,:color = "#e2d9f3"])
	txt(oTpl, nHead, 183, 4, 20, 50, "CONFIDENTIAL", [:fontsize = 10,:bold = 1,:color = "#e2d9f3",:align = "center",:rotate = 90])
	txt(oTpl, nHead, 100, 8, 100, 40, "TEAM", [:fontname = "Georgia",:fontsize = 70,:bold = 1,:color = "#ffffff",
		:align = "center",:rotate = -8,:opacity = 10])
	shp(oTpl, nHead, 18, 44, 40, 1.2, [:fill = "#ffd200",:fill2 = "#f7971e",:gradient = "horizontal",:bordercolor = ""])

	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	shp(oTpl, nDet, 14, 2, 182, 29, [:shape = "rounded",:radius = 4,:fill = "#ffffff",:fill2 = "#f6f3fb",:gradient = "horizontal",
		:bordercolor = "#e6dff2",:borderwidth = 0.3,:shadow = 0.9])
	img(oTpl, nDet, 19, 5, 23, 23, "{avatar}", [:fit = "cover",:clip = "ellipse",:border = "LTRB",
		:bordercolor = "#ffffff",:borderwidth = 1.2])
	txt(oTpl, nDet, 48, 5, 85, 7.5, "{name}", [:fontname = "Georgia",:bold = 1,:fontsize = 13,:color = "#2d2250"])
	txt(oTpl, nDet, 48, 12, 85, 5.5, "{position}", [:fontsize = 9.5,:color = "#6d6485"])
	txt(oTpl, nDet, 48, 18, 85, 5.5, "{email}", [:fontsize = 8.5,:color = "#516395"])
	txt(oTpl, nDet, 48, 23, 85, 5.5, "{phone}", [:fontsize = 8.5,:color = "#8a8499"])
	# department badge : one colour per department
	aDeps = [ [ "Sales", "#ff9a44", "#fc6076" ], [ "Support", "#43e97b", "#38f9d7" ],
		  [ "Development", "#4facfe", "#00f2fe" ], [ "Finance", "#a18cd1", "#fbc2eb" ] ]
	for aDep in aDeps {
		cVis = "department = '" + aDep[1] + "'"
		shp(oTpl, nDet, 140, 6, 50, 7, [:shape = "pill",:fill = aDep[2],:fill2 = aDep[3],:gradient = "horizontal",
			:bordercolor = "",:visible = cVis])
		txt(oTpl, nDet, 140, 6, 50, 7, "{department}", [:bold = 1,:fontsize = 8.5,:color = "#ffffff",:align = "center",:visible = cVis])
	}
	txt(oTpl, nDet, 140, 15, 50, 5, "SALARY  {salary}", [:fontsize = 7.5,:bold = 1,:color = "#8a8499",:format = ""])
	shp(oTpl, nDet, 140, 20, 50, 4, [:shape = "pill",:fill = "#614385",:fill2 = "#516395",:gradient = "horizontal",
		:trackcolor = "#ece7f5",:bordercolor = "",:percent = "salary / 90"])

	nPF = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nPF, 0, 9, 210, 3, [:fill = "#614385",:fill2 = "#516395",:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nPF, 14, 2, 100, 6, "Confidential - internal use only", [:fontsize = 8,:color = "#8a8499"])
	txt(oTpl, nPF, 136, 2, 60, 6, "Page {#page} of {#pages}", [:fontsize = 8,:color = "#8a8499",:align = "right"])
	oTpl.saveFile("directory.rrpt")

# Sales dashboard (landscape) : KPI tiles + bar / stacked bar / line / area / pie / donut / hbar charts
#------------------------------------------------------------------------------

func makeDashboard
	oTpl = newPage("Sales Dashboard", "sales", [ "month", "region", "category", "product", "sales", "cost" ], "landscape", 0)
	addParam(oTpl, "year", "2026")
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 192)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 12)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	shp(oTpl, nHead, 0, 0, 297, 192, [:fill = "#f2f5f9",:bordercolor = ""])
	img(oTpl, nHead, 0, 0, 297, 32, "images/banner.png", [:fit = "cover"])
	img(oTpl, nHead, 14, 6, 20, 20, "images/logo.png", [:fit = "keep"])
	txt(oTpl, nHead, 40, 6, 170, 12, "Sales Dashboard {@year}", [:fontname = "Georgia",:fontsize = 24,:bold = 1,:color = "#ffffff"])
	txt(oTpl, nHead, 40, 18, 170, 6, "{#recordcount} transactions  -  printed {#date}", [:fontsize = 10,:color = "#9fb7c7"])
	aTiles = [ [ "TOTAL SALES", "{sum(sales)}", "$#,##0", "#00c6ff", "#0072ff" ],
		   [ "TOTAL COST", "{sum(cost)}", "$#,##0", "#f7971e", "#ffd200" ],
		   [ "PROFIT", "{sum(sales - cost)}", "$#,##0", "#11998e", "#38ef7d" ],
		   [ "MARGIN", "{round(sum(sales - cost) / sum(sales) * 100, 1)}", "", "#ee0979", "#ff6a00" ] ]
	nLenTiles = len(aTiles)
	for i = 1 to nLenTiles {
		nX = 14 + (i - 1) * 68.7
		shp(oTpl, nHead, nX, 24, 62, 22, [:shape = "rounded",:radius = 3.5,:fill = aTiles[i][4],:fill2 = aTiles[i][5],
			:gradient = "horizontal",:bordercolor = "",:shadow = 1])
		txt(oTpl, nHead, nX + 5, 26, 52, 5, aTiles[i][1], [:fontsize = 7.5,:bold = 1,:color = "#e6f3ff"])
		cSuffix = ""
		if i = 4 { cSuffix = "%" }
		txt(oTpl, nHead, nX + 5, 32, 52, 12, aTiles[i][2] + cSuffix, [:fontsize = 20,:bold = 1,:color = "#ffffff",:format = aTiles[i][3]])
	}
	# row 1
	chart(oTpl, nHead, 14, 52, 130, 66, "bar", "Monthly sales vs cost", "month", "sales, cost",
		[:seriesnames = "Sales,Cost",:colors = "#4facfe,#f7971e",:format = "$#,##0"])
	chart(oTpl, nHead, 150, 52, 64, 66, "donut", "Sales by region", "region", "sales", [:legend = "bottom"])
	chart(oTpl, nHead, 220, 52, 63, 66, "pie", "Sales by category", "category", "sales",
		[:legend = "bottom",:colors = "#614385,#00c6ff,#38ef7d,#ffd200,#ee0979"])
	# row 2
	chart(oTpl, nHead, 14, 124, 92, 62, "bar", "Stacked sales by region", "month",
		"iif(region = 'North', sales, 0), iif(region = 'South', sales, 0), iif(region = 'East', sales, 0)",
		[:seriesnames = "North,South,East",:stacked = 1,:showvalues = 0,:colors = "#00c6ff,#0072ff,#614385",:format = "#,##0"])
	chart(oTpl, nHead, 112, 124, 84, 62, "area", "Monthly profit trend", "month", "sales - cost",
		[:seriesnames = "Profit",:colors = "#11998e",:showvalues = 0,:format = "$#,##0"])
	chart(oTpl, nHead, 202, 124, 81, 62, "hbar", "Top 5 products", "product", "sales",
		[:sort = "desc",:top = 5,:colors = "#ee0979",:format = "$#,##0"])

	nPF = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nPF, 0, 9, 297, 3, [:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",:bordercolor = ""])
	txt(oTpl, nPF, 14, 2, 150, 6, "Ring Systems Ltd.  -  Sales Dashboard {@year}", [:fontsize = 8,:color = "#7b8da0"])
	txt(oTpl, nPF, 223, 2, 60, 6, "Page {#page} of {#pages}", [:fontsize = 8,:color = "#7b8da0",:align = "right"])
	oTpl.saveFile("dashboard.rrpt")

func chart oTpl, nBand, x, y, w, h, cKind, cTitle, cLabel, cValues, aMore
	oTpl.addElementTo(nBand, C_EL_CHART, ex([ :x = x,:y = y,:w = w,:h = h,:kind = cKind,:title = cTitle,
		:label = cLabel,:values = cValues,:fill = "#ffffff",:bordercolor = "#e0e8ef" ], aMore))
