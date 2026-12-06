# Builds the Arabic sample templates (ar_*.rrpt) : right to left reports.
# Every template is written in the natural left to right way (the first column at the left,
# text aligned to the start) and ends with oTpl.mirrorLayout(), which moves everything to
# the opposite side and marks the report as right to left.
# (Normally you design such reports visually with reportdesigner.ring : Report > Mirror Layout)
# Run from this folder :  ring make_arabic.ring
load "guilib.ring"
load "reportlib.ring"

$cArFont = "Tahoma"		# a font with Arabic letters

makeEmployees()
makeInvoice()
makeStudents()
makeInventory()
makeSales()
makeCertificate()
makePriceList()
makeContacts()
see "Arabic templates created." + nl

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
	return oTpl.addElementTo(nBand, C_EL_TEXT, ex([ :x = x,:y = y,:w = w,:h = h,:text = cText,:fontname = $cArFont ], aMore))

func shp oTpl, nBand, x, y, w, h, aMore
	return oTpl.addElementTo(nBand, C_EL_SHAPE, ex([ :x = x,:y = y,:w = w,:h = h ], aMore))

func img oTpl, nBand, x, y, w, h, cSource, aMore
	return oTpl.addElementTo(nBand, C_EL_IMAGE, ex([ :x = x,:y = y,:w = w,:h = h,:source = cSource ], aMore))

func lin oTpl, nBand, x, y, w, aMore
	return oTpl.addElementTo(nBand, C_EL_LINE, ex([ :x = x,:y = y,:w = w,:h = 0 ], aMore))

func rule cWhen, cSet
	return [ [ "when", cWhen ], [ "set", cSet ] ]

func pageFooter oTpl, nFoot, nW, cColor
	# the line, the date and "page n of m"
	lin(oTpl, nFoot, 0, 0, nW, [ :linecolor = cColor,:linewidth = 0.3 ])
	txt(oTpl, nFoot, 0, 2.5, 80, 5, "{#date}", [ :fontsize = 8,:color = "#607d8b" ])
	txt(oTpl, nFoot, nW - 80, 2.5, 80, 5, "صفحة {#page} من {#pages}", [ :fontsize = 8,:align = "right",:color = "#607d8b" ])

# 1. Employees : groups, zebra rows, conditional colors
#------------------------------------------------------------------------------

func makeEmployees
	oTpl = newPage("قائمة الموظفين", "employees", [ "id", "name", "job", "city", "hired", "salary", "department" ], "portrait", 12)
	oTpl.addGroup("department", "department")
	oTpl.aData[:groups][1][:repeat] = 1
	oTpl.aData[:groups][1][:keep] = 1
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 28)
	oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	oTpl.addBand(C_BAND_DETAIL, 0, 6.5)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	oTpl.addBand(C_BAND_REPORTFOOTER, 0, 14)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	nRF = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
	oTpl.setBandHeight(nGH, 10)
	oTpl.setBandHeight(nGF, 11)
	shp(oTpl, nHead, 0, 0, 186, 22, [ :shape = "rounded",:radius = 2,:fill = "#004d40",:fill2 = "#26a69a",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 6, 3, 130, 10.5, "قائمة الموظفين", [ :fontsize = 20,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 6, 13, 140, 6, "الموظفون موزعون على الأقسام، مع إجمالي الرواتب لكل قسم", [ :fontsize = 9,:color = "#b2dfdb" ])
	txt(oTpl, nHead, 134, 6, 46, 10, "{count()} موظفاً", [ :fontsize = 12,:bold = 1,:color = "#ffffff",:align = "right" ])
	aCols = [ [ "الرقم", 0, 14, "left" ], [ "الاسم", 14, 50, "left" ], [ "الوظيفة", 64, 40, "left" ], [ "المدينة", 104, 26, "left" ],
		  [ "تاريخ التعيين", 130, 24, "left" ], [ "الراتب", 154, 32, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ :bold = 1,:align = aCol[4],:fill = "#37474f",:color = "#ffffff",:fontsize = 9 ])
	}
	txt(oTpl, nGH, 0, 1, 186, 9.5, "القسم : {department}", [ :bold = 1,:fontsize = 12,:fill = "#e0f2f1",:color = "#004d40",:padding = 2 ])
	txt(oTpl, nGF, 0, 2, 140, 7, "{department} : {count()} موظفين، متوسط الراتب {round(avg(salary), 0)}", [ :italic = 1,:fontsize = 9 ])
	txt(oTpl, nGF, 154, 2, 32, 7, "{sum(salary)}", [ :format = "#,##0",:bold = 1,:align = "right",:fill = "#e0f2f1" ])
	lin(oTpl, nGF, 0, 0.5, 186, [ :linecolor = "#80cbc4",:linewidth = 0.3 ])
	cZebra = rule("#grouprow % 2 = 0", "fill=#f1f8f7")
	txt(oTpl, nDet, 0, 0, 14, 6.5, "{id}", [ :fontsize = 9,:color = "#607d8b",:rules = [ cZebra ] ])
	txt(oTpl, nDet, 14, 0, 50, 6.5, "{name}", [ :fontsize = 9,:bold = 1,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 64, 0, 40, 6.5, "{job}", [ :fontsize = 9,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 104, 0, 26, 6.5, "{city}", [ :fontsize = 9,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 130, 0, 24, 6.5, "{hired}", [ :fontsize = 9,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 154, 0, 32, 6.5, "{salary}", [ :format = "#,##0",:align = "right",:fontsize = 9,
		:rules = [ rule("salary >= 8000", "color=#1b5e20; bold=1; fill=#e8f5e9"), rule("salary < 4000", "color=#b71c1c; fill=#ffebee"), cZebra ] ])
	pageFooter(oTpl, nFoot, 186, "#80cbc4")
	txt(oTpl, nRF, 0, 3, 140, 8, "إجمالي الرواتب لجميع الأقسام", [ :bold = 1,:fontsize = 11 ])
	txt(oTpl, nRF, 134, 3, 52, 8, "{sum(salary)}", [ :format = "#,##0",:bold = 1,:align = "right",:fill = "#004d40",:color = "#ffffff",:fontsize = 11 ])
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_employees.rrpt")

# 2. Invoice : cards, items table, totals with Arabic-Indic digits, QR code
#------------------------------------------------------------------------------

func makeInvoice
	oTpl = newPage("فاتورة مبيعات", "items", [ "product", "note", "qty", "price" ], "portrait", 12)
	addParam(oTpl, "company", "شركة النيل للحلول التقنية")
	addParam(oTpl, "invoiceno", "INV-2026-0142")
	addParam(oTpl, "date", "12/03/2026")
	addParam(oTpl, "due", "11/04/2026")
	addParam(oTpl, "customer", "مؤسسة الأفق للتجارة")
	addParam(oTpl, "address", "شارع التحرير، وسط البلد، القاهرة")
	addParam(oTpl, "tax", "14")
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 72)
	oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	oTpl.addBand(C_BAND_DETAIL, 0, 7)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	oTpl.addBand(C_BAND_REPORTFOOTER, 0, 64)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	nRF = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
	shp(oTpl, nHead, 0, 0, 186, 36, [ :shape = "rounded",:radius = 3,:fill = "#1a237e",:fill2 = "#3949ab",:gradient = "horizontal",:bordercolor = "" ])
	img(oTpl, nHead, 6, 6, 24, 24, "images/logo.png", [ :fit = "keep" ])
	txt(oTpl, nHead, 36, 7, 100, 9, "{@company}", [ :fontsize = 16,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 36, 17, 100, 6, "برمجيات  -  استشارات  -  دعم فني", [ :fontsize = 9,:color = "#c5cae9" ])
	shp(oTpl, nHead, 134, 6, 46, 12, [ :shape = "pill",:fill = "#00c6ff",:fill2 = "#0072ff",:gradient = "horizontal",:bordercolor = "",:shadow = 0.6 ])
	txt(oTpl, nHead, 134, 6, 46, 12, "فاتورة ضريبية", [ :fontsize = 13,:bold = 1,:color = "#ffffff",:align = "center" ])
	txt(oTpl, nHead, 110, 24, 70, 6, "رقم الفاتورة : {@invoiceno}", [ :fontsize = 10,:bold = 1,:color = "#ffffff",:align = "right" ])
	shp(oTpl, nHead, 0, 42, 90, 28, [ :shape = "rounded",:radius = 3,:fill = "#ffffff",:bordercolor = "#d6dbe8",:borderwidth = 0.3,:shadow = 1 ])
	shp(oTpl, nHead, 0, 42, 3, 28, [ :fill = "#3949ab",:bordercolor = "" ])
	txt(oTpl, nHead, 7, 44, 80, 5, "فاتورة إلى", [ :fontsize = 8,:bold = 1,:color = "#7b8da0" ])
	txt(oTpl, nHead, 7, 50, 80, 8, "{@customer}", [ :fontsize = 13,:bold = 1,:color = "#1d2b36" ])
	txt(oTpl, nHead, 7, 59, 80, 6, "{@address}", [ :fontsize = 9,:color = "#52606d" ])
	shp(oTpl, nHead, 96, 42, 90, 28, [ :shape = "rounded",:radius = 3,:fill = "#ffffff",:bordercolor = "#d6dbe8",:borderwidth = 0.3,:shadow = 1 ])
	txt(oTpl, nHead, 100, 44, 40, 5, "تاريخ الإصدار", [ :fontsize = 8,:bold = 1,:color = "#7b8da0" ])
	txt(oTpl, nHead, 100, 50, 40, 7, "{arabicdigits(@date)}", [ :fontsize = 11,:bold = 1,:color = "#1d2b36" ])
	txt(oTpl, nHead, 142, 44, 40, 5, "تاريخ الاستحقاق", [ :fontsize = 8,:bold = 1,:color = "#7b8da0" ])
	txt(oTpl, nHead, 142, 50, 40, 7, "{arabicdigits(@due)}", [ :fontsize = 11,:bold = 1,:color = "#c0392b" ])
	txt(oTpl, nHead, 100, 60.5, 16, 5.5, "عدد البنود", [ :fontsize = 8,:bold = 1,:color = "#7b8da0" ])
	txt(oTpl, nHead, 117, 59.5, 18, 6.5, "{arabicdigits(#recordcount)}", [ :fontsize = 11,:bold = 1,:color = "#1d2b36" ])
	aCols = [ [ "م", 0, 10, "center" ], [ "الصنف", 10, 66, "left" ], [ "ملاحظات", 76, 38, "left" ], [ "الكمية", 114, 16, "right" ],
		  [ "السعر", 130, 26, "right" ], [ "الإجمالي", 156, 30, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ :bold = 1,:align = aCol[4],:fill = "#3949ab",:color = "#ffffff",:fontsize = 9 ])
	}
	cZebra = rule("#row % 2 = 0", "fill=#f3f4fb")
	txt(oTpl, nDet, 0, 0, 10, 7, "{arabicdigits(#row)}", [ :align = "center",:fontsize = 9,:color = "#7b8da0",:rules = [ cZebra ] ])
	txt(oTpl, nDet, 10, 0, 66, 7, "{product}", [ :fontsize = 9.5,:bold = 1,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 76, 0, 38, 7, "{note}", [ :fontsize = 8.5,:color = "#607d8b",:rules = [ cZebra ] ])
	txt(oTpl, nDet, 114, 0, 16, 7, "{arabicdigits(qty)}", [ :align = "right",:fontsize = 9.5,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 130, 0, 26, 7, "{arabicdigits(format(price, '#,##0.00'))}", [ :align = "right",:fontsize = 9.5,:rules = [ cZebra ] ])
	txt(oTpl, nDet, 156, 0, 30, 7, "{arabicdigits(format(qty * price, '#,##0.00'))}", [ :align = "right",:fontsize = 9.5,:bold = 1,:rules = [ cZebra ] ])
	lin(oTpl, nRF, 0, 0.5, 186, [ :linecolor = "#3949ab",:linewidth = 0.5 ])
	cSub = "sum(qty * price)"
	cTax = "sum(qty * price) * number(@tax) / 100"
	txt(oTpl, nRF, 100, 3, 50, 7, "المجموع الفرعي", [ :fontsize = 10,:color = "#52606d" ])
	txt(oTpl, nRF, 150, 3, 36, 7, "{arabicdigits(format(" + cSub + ", '#,##0.00'))}", [ :fontsize = 10,:align = "right" ])
	txt(oTpl, nRF, 100, 11, 50, 7, "ضريبة القيمة المضافة ({arabicdigits(@tax)}٪)", [ :fontsize = 10,:color = "#52606d" ])
	txt(oTpl, nRF, 150, 11, 36, 7, "{arabicdigits(format(" + cTax + ", '#,##0.00'))}", [ :fontsize = 10,:align = "right" ])
	shp(oTpl, nRF, 100, 21, 86, 13, [ :shape = "rounded",:radius = 2,:fill = "#1a237e",:fill2 = "#3949ab",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nRF, 104, 21, 40, 13, "الإجمالي المستحق", [ :fontsize = 11,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nRF, 140, 21, 42, 13, "{arabicdigits(format(" + cSub + " + " + cTax + ", '#,##0.00'))}", [ :fontsize = 13,:bold = 1,:color = "#ffffff",:align = "right" ])
	oTpl.addElementTo(nRF, C_EL_BARCODE, [ :x = 0,:y = 4,:w = 28,:h = 28,:kind = "qr",:qrlevel = "M",:showtext = 0,
		:data = "https://pay.example.com/invoice/{@invoiceno}",:color = "#1d2b36",:quiet = 1 ])
	txt(oTpl, nRF, 0, 33, 28, 4.5, "امسح للدفع الإلكتروني", [ :fontsize = 6.5,:color = "#7b8da0",:align = "center" ])
	txt(oTpl, nRF, 34, 4, 60, 24,
		'شكراً لتعاملكم معنا. الدفع خلال <b>30 يوماً</b> من تاريخ الفاتورة، وأي تأخير قد يترتب عليه <font color="#c62828"><b>غرامة شهرية 1.5٪</b></font>.',
		[ :fontsize = 9,:color = "#52606d",:valign = "top",:rich = 1 ])
	lin(oTpl, nRF, 0, 54, 60, [ :linecolor = "#90a4ae",:linewidth = 0.3 ])
	txt(oTpl, nRF, 0, 55, 60, 5, "توقيع المحاسب", [ :fontsize = 8,:color = "#607d8b",:align = "center" ])
	lin(oTpl, nRF, 126, 54, 60, [ :linecolor = "#90a4ae",:linewidth = 0.3 ])
	txt(oTpl, nRF, 126, 55, 60, 5, "توقيع المستلم", [ :fontsize = 8,:color = "#607d8b",:align = "center" ])
	pageFooter(oTpl, nFoot, 186, "#9fa8da")
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_invoice.rrpt")

# 3. Student grades : groups with their own page numbers, color rules, progress bars
#------------------------------------------------------------------------------

func makeStudents
	oTpl = newPage("كشف درجات الطلاب", "grades", [ "class", "student", "arabic", "math", "science", "english" ], "portrait", 12)
	oTpl.addGroup("class", "class")
	oTpl.aData[:groups][1][:restart] = 1
	oTpl.aData[:groups][1][:repeat] = 1
	oTpl.aData[:groups][1][:keep] = 1
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 24)
	oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	oTpl.addBand(C_BAND_DETAIL, 0, 6.5)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	oTpl.addBand(C_BAND_REPORTFOOTER, 0, 14)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	nRF = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
	oTpl.setBandHeight(nGH, 10)
	oTpl.setBandHeight(nGF, 11)
	cAvg = "(arabic + math + science + english) / 4"
	shp(oTpl, nHead, 0, 0, 186, 20, [ :shape = "rounded",:radius = 2,:fill = "#4a148c",:fill2 = "#8e24aa",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 5, 2.5, 140, 9.5, "كشف درجات الطلاب", [ :fontsize = 18,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 5, 12, 150, 6, 'الدرجات الأقل من <b>50</b> باللون <font color="#ffcdd2"><b>الأحمر</b></font>، وما فوق <b>90</b> باللون <font color="#c8e6c9"><b>الأخضر</b></font>', [ :fontsize = 9,:color = "#e1bee7",:rich = 1 ])
	txt(oTpl, nHead, 140, 5, 40, 8, "{count()} طالباً", [ :align = "right",:color = "#ffffff",:bold = 1 ])
	aCols = [ [ "الطالب", 0, 50, "left" ], [ "العربية", 52, 16, "right" ], [ "الرياضيات", 68, 16, "right" ], [ "العلوم", 84, 16, "right" ],
		  [ "الإنجليزية", 100, 18, "right" ], [ "المعدل", 120, 16, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ :bold = 1,:align = aCol[4],:fill = "#37474f",:color = "#ffffff",:fontsize = 9 ])
	}
	txt(oTpl, nColH, 138, 0, 48, 8, "مستوى التحصيل", [ :bold = 1,:fill = "#37474f",:color = "#ffffff",:fontsize = 9,:align = "center" ])
	txt(oTpl, nGH, 0, 1, 186, 9.5, "{class}", [ :bold = 1,:fontsize = 12,:fill = "#ede7f6",:color = "#311b92",:padding = 2 ])
	txt(oTpl, nGF, 0, 2, 118, 7, "{class} : {count()} طالباً، معدل الصف {round(avg(" + cAvg + "), 1)}", [ :italic = 1,:fontsize = 9 ])
	txt(oTpl, nGF, 120, 2, 16, 7, "{round(avg(" + cAvg + "), 1)}", [ :bold = 1,:align = "right",:fill = "#ede7f6" ])
	lin(oTpl, nGF, 0, 0.5, 186, [ :linecolor = "#b39ddb",:linewidth = 0.3 ])
	cZebra = rule("#grouprow % 2 = 0", "fill=#f6f3fa")
	txt(oTpl, nDet, 0, 0, 50, 6.5, "{student}", [ :fontsize = 9,:rules = [ cZebra ] ])
	for aField in [ [ "arabic", 52, 16 ], [ "math", 68, 16 ], [ "science", 84, 16 ], [ "english", 100, 18 ] ] {
		aRules = []
		aRules + rule(aField[1] + " < 50", "color=#b71c1c; bold=1; fill=#ffebee")
		aRules + rule(aField[1] + " >= 90", "color=#1b5e20; bold=1; fill=#e8f5e9")
		aRules + cZebra
		txt(oTpl, nDet, aField[2], 0, aField[3], 6.5, "{" + aField[1] + "}", [ :align = "right",:fontsize = 9,:rules = aRules ])
	}
	txt(oTpl, nDet, 120, 0, 16, 6.5, "{round(" + cAvg + ", 1)}", [ :align = "right",:bold = 1,:fontsize = 9,
		:rules = [ rule(cAvg + " < 50", "color=#b71c1c"), rule(cAvg + " >= 85", "color=#1b5e20") ] ])
	shp(oTpl, nDet, 140, 1.6, 44, 3.4, [ :shape = "pill",:fill = "#8e24aa",:fill2 = "#ce93d8",:gradient = "horizontal",:bordercolor = "",:trackcolor = "#ede7f6",:percent = cAvg ])
	lin(oTpl, nFoot, 0, 0, 186, [ :linecolor = "#b39ddb",:linewidth = 0.3 ])
	txt(oTpl, nFoot, 0, 2, 100, 5, "{class}", [ :fontsize = 8,:color = "#607d8b" ])
	txt(oTpl, nFoot, 100, 2, 86, 5, "صفحة {#page} من {#pages}   (الورقة {#sheet} من {#sheets})", [ :fontsize = 8,:align = "right",:color = "#607d8b" ])
	txt(oTpl, nRF, 0, 3, 118, 8, "جميع الصفوف : {count()} طالباً", [ :bold = 1,:fontsize = 10 ])
	txt(oTpl, nRF, 120, 3, 16, 8, "{round(avg(" + cAvg + "), 1)}", [ :bold = 1,:align = "right",:fill = "#4a148c",:color = "#ffffff" ])
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_students.rrpt")

# 4. Inventory : landscape, summary cards, low stock rules, status text from iif()
#------------------------------------------------------------------------------

func makeInventory
	oTpl = newPage("تقرير المخزون", "stock", [ "warehouse", "category", "item", "qty", "minqty", "price" ], "landscape", 12)
	oTpl.addGroup("warehouse", "warehouse")
	oTpl.aData[:groups][1][:repeat] = 1
	oTpl.aData[:groups][1][:keep] = 1
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 42)
	oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
	oTpl.addBand(C_BAND_DETAIL, 0, 6.5)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	oTpl.setBandHeight(nGH, 10)
	oTpl.setBandHeight(nGF, 10)
	shp(oTpl, nHead, 0, 0, 273, 18, [ :shape = "rounded",:radius = 2,:fill = "#e65100",:fill2 = "#fb8c00",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 6, 2, 160, 10, "تقرير المخزون", [ :fontsize = 19,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 6, 11, 200, 5.5, "الكميات الحالية في المستودعات، والأصناف التي تحتاج إلى إعادة طلب", [ :fontsize = 9,:color = "#ffe0b2" ])
	aCards = [ [ "عدد الأصناف", "{count()}", "#ffffff" ], [ "قيمة المخزون", "{format(sum(qty * price), '$ #,##0')}", "#ffffff" ],
		   [ "تحتاج إعادة طلب", "{sum(iif(qty < minqty and qty > 0, 1, 0))}", "#fff3e0" ], [ "نفد المخزون", "{sum(iif(qty = 0, 1, 0))}", "#ffebee" ] ]
	nLenCards = len(aCards)
	for i = 1 to nLenCards {
		nX = (i - 1) * 69
		shp(oTpl, nHead, nX, 22, 66, 18, [ :shape = "rounded",:radius = 2,:fill = aCards[i][3],:bordercolor = "#ffcc80",:borderwidth = 0.3 ])
		txt(oTpl, nHead, nX + 3, 23.5, 60, 5.5, aCards[i][1], [ :fontsize = 8.5,:color = "#8d6e63" ])
		txt(oTpl, nHead, nX + 3, 29, 60, 9, aCards[i][2], [ :fontsize = 16,:bold = 1,:color = "#bf360c" ])
	}
	aCols = [ [ "الصنف", 0, 60, "left" ], [ "الفئة", 60, 40, "left" ], [ "الكمية", 100, 22, "right" ], [ "الحد الأدنى", 122, 28, "right" ],
		  [ "السعر", 150, 30, "right" ], [ "القيمة", 180, 36, "right" ], [ "الحالة", 216, 57, "center" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 8, aCol[1], [ :bold = 1,:align = aCol[4],:fill = "#37474f",:color = "#ffffff",:fontsize = 9 ])
	}
	txt(oTpl, nGH, 0, 1, 273, 9.5, "{warehouse}", [ :bold = 1,:fontsize = 12,:fill = "#fff3e0",:color = "#bf360c",:padding = 2 ])
	txt(oTpl, nGF, 0, 1.5, 180, 7, "{warehouse} : {count()} صنفاً", [ :italic = 1,:fontsize = 9 ])
	txt(oTpl, nGF, 180, 1.5, 36, 7, "{sum(qty * price)}", [ :format = "#,##0",:bold = 1,:align = "right",:fill = "#fff3e0" ])
	lin(oTpl, nGF, 0, 0.5, 273, [ :linecolor = "#ffcc80",:linewidth = 0.3 ])
	aRules = [ rule("qty = 0", "color=#b71c1c; bold=1; fill=#ffebee"), rule("qty < minqty", "color=#e65100; bold=1; fill=#fff3e0"), rule("#grouprow % 2 = 0", "fill=#fafafa") ]
	txt(oTpl, nDet, 0, 0, 60, 6.5, "{item}", [ :fontsize = 9,:bold = 1,:rules = aRules ])
	txt(oTpl, nDet, 60, 0, 40, 6.5, "{category}", [ :fontsize = 9,:rules = aRules ])
	txt(oTpl, nDet, 100, 0, 22, 6.5, "{qty}", [ :fontsize = 9,:align = "right",:rules = aRules ])
	txt(oTpl, nDet, 122, 0, 28, 6.5, "{minqty}", [ :fontsize = 9,:align = "right",:rules = aRules ])
	txt(oTpl, nDet, 150, 0, 30, 6.5, "{price}", [ :format = "#,##0.00",:fontsize = 9,:align = "right",:rules = aRules ])
	txt(oTpl, nDet, 180, 0, 36, 6.5, "{qty * price}", [ :format = "#,##0.00",:fontsize = 9,:align = "right",:rules = aRules ])
	txt(oTpl, nDet, 216, 0, 57, 6.5, "{iif(qty = 0, 'نفد المخزون', iif(qty < minqty, 'يحتاج إعادة طلب', 'متوفر'))}", [ :fontsize = 9,:align = "center",:rules = aRules ])
	pageFooter(oTpl, nFoot, 273, "#ffcc80")
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_inventory.rrpt")

# 5. Sales matrix : a cross-tab (the first column on the right) and a chart
#------------------------------------------------------------------------------

func makeSales
	oTpl = newPage("مصفوفة المبيعات", "sales", [ "month", "region", "category", "sales" ], "landscape", 12)
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 160)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 10)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nHead, 0, 0, 273, 20, [ :shape = "rounded",:radius = 2,:fill = "#0d47a1",:fill2 = "#1976d2",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 6, 2.5, 200, 10.5, "مصفوفة المبيعات - النصف الأول 2026", [ :fontsize = 20,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 6, 12, 200, 6, "المبيعات حسب المنطقة والفئة والشهر، كل خلية تجمع مبيعات سجلاتها", [ :fontsize = 9,:color = "#bbdefb" ])
	txt(oTpl, nHead, 213, 6, 54, 8, "{count()} سجلاً", [ :align = "right",:color = "#ffffff",:fontsize = 10,:bold = 1 ])
	txt(oTpl, nHead, 0, 24, 132, 5.5, "المبيعات حسب المنطقة والفئة", [ :bold = 1,:fontsize = 9,:color = "#37474f" ])
	oTpl.addElementTo(nHead, C_EL_CROSSTAB, [ :x = 0,:y = 30,:w = 132,:h = 56,:rows = "region",:cols = "category",:value = "sales",
		:cornertext = "المنطقة",:totallabel = "الإجمالي",:format = "#,##0",:heat = 1,:heatcolor = "#1976d2",:rowsort = "totaldesc",
		:labelw = 28,:rowh = 7,:headfill = "#0d47a1",:fontname = $cArFont ])
	txt(oTpl, nHead, 140, 24, 133, 5.5, "حصة كل فئة من المبيعات", [ :bold = 1,:fontsize = 9,:color = "#37474f" ])
	oTpl.addElementTo(nHead, C_EL_CHART, [ :x = 140,:y = 30,:w = 133,:h = 58,:kind = "donut",:title = "المبيعات حسب الفئة",
		:label = "category",:values = "sales",:aggregate = "sum",:format = "#,##0",:legend = "right",:showvalues = 0,:fontname = $cArFont ])
	txt(oTpl, nHead, 0, 92, 273, 5.5, "مبيعات كل منطقة في الأشهر الستة", [ :bold = 1,:fontsize = 9,:color = "#37474f" ])
	oTpl.addElementTo(nHead, C_EL_CROSSTAB, [ :x = 0,:y = 98,:w = 273,:h = 56,:rows = "region",:cols = "month",:value = "sales",
		:cornertext = "المنطقة",:totallabel = "الإجمالي",:format = "#,##0",:heat = 1,:heatcolor = "#2e7d32",:rowsort = "totaldesc",:colsort = "none",
		:labelw = 38,:rowh = 7,:headfill = "#1b5e20",:fontsize = 8,:fontname = $cArFont ])
	pageFooter(oTpl, nFoot, 273, "#90a4ae")
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_sales.rrpt")

# 6. Certificate : a landscape page for every record, rich text, QR code
#------------------------------------------------------------------------------

func makeCertificate
	oTpl = newPage("شهادة تقدير", "awards", [ "name", "course", "grade", "date", "id" ], "landscape", 0)
	addParam(oTpl, "issuer", "أكاديمية رنج للتدريب")
	nDet = oTpl.addBand(C_BAND_DETAIL, 0, 210)
	oTpl.setBandProp(nDet, "newpage", 1)
	shp(oTpl, nDet, 0, 0, 297, 210, [ :fill = "#fffdf5",:fill2 = "#f7efd6",:gradient = "vertical",:bordercolor = "" ])
	shp(oTpl, nDet, 8, 8, 281, 194, [ :fill = "",:bordercolor = "#b8860b",:borderwidth = 1.4 ])
	shp(oTpl, nDet, 12, 12, 273, 186, [ :fill = "",:bordercolor = "#d4af37",:borderwidth = 0.4 ])
	for aPos in [ [ 4, 4 ], [ 267, 4 ], [ 4, 180 ], [ 267, 180 ] ] {
		shp(oTpl, nDet, aPos[1], aPos[2], 26, 26, [ :shape = "ellipse",:fill = "#d4af37",:fill2 = "#8a6d1d",:gradient = "vertical",:bordercolor = "#8a6d1d",:borderwidth = 0.5,:opacity = 85 ])
	}
	txt(oTpl, nDet, 0, 24, 297, 24, "شهادة تقدير", [ :fontsize = 46,:bold = 1,:align = "center",:color = "#8a6d1d" ])
	txt(oTpl, nDet, 0, 49, 297, 8, "تُمنح هذه الشهادة تقديراً للجهد والتميّز", [ :fontsize = 13,:align = "center",:color = "#a0813a" ])
	lin(oTpl, nDet, 98, 60, 100, [ :linecolor = "#d4af37",:linewidth = 0.6 ])
	txt(oTpl, nDet, 30, 66, 237, 72,
		'تشهد {@issuer} بأن<br><font size="32" color="#1a237e"><b>{name}</b></font><br>' +
		'قد أتمّ بنجاح دورة<br><font size="19"><b>{course}</b></font><br>' +
		'وحصل على تقدير <font size="19" color="#2e7d32"><b>{grade}</b></font>',
		[ :fontsize = 14,:align = "center",:valign = "middle",:rich = 1,:color = "#4a4a4a" ])
	shp(oTpl, nDet, 124, 146, 50, 50, [ :shape = "ellipse",:fill = "#e6c35c",:fill2 = "#9c7a1c",:gradient = "vertical",:bordercolor = "#7a5c10",:borderwidth = 0.8,:shadow = 1.2 ])
	shp(oTpl, nDet, 129, 151, 40, 40, [ :shape = "ellipse",:fill = "",:bordercolor = "#fff3c4",:borderwidth = 0.5 ])
	txt(oTpl, nDet, 124, 163, 50, 12, "الختم الرسمي", [ :fontsize = 10,:bold = 1,:align = "center",:color = "#5c4408",:rotate = -14 ])
	oTpl.addElementTo(nDet, C_EL_BARCODE, [ :x = 26,:y = 150,:w = 32,:h = 32,:kind = "qr",:showtext = 0,:data = "https://ring-lang.github.io/verify/{id}" ])
	txt(oTpl, nDet, 20, 183, 44, 5, "{id}", [ :fontsize = 8,:align = "center",:color = "#7a6a3a",:rtl = "ltr" ])
	lin(oTpl, nDet, 200, 178, 70, [ :linecolor = "#4a4a4a",:linewidth = 0.3 ])
	txt(oTpl, nDet, 200, 180, 70, 6, "{@issuer}", [ :fontsize = 10,:align = "center",:color = "#4a4a4a" ])
	txt(oTpl, nDet, 200, 164, 70, 8, "التاريخ : {arabicdigits(date)}", [ :fontsize = 11,:align = "center",:color = "#4a4a4a" ])
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_certificate.rrpt")

# 7. Bilingual price list : Arabic and English side by side, images
#------------------------------------------------------------------------------

func makePriceList
	oTpl = newPage("قائمة الأسعار", "products", [ "code", "ar", "en", "unit", "price", "image" ], "portrait", 12)
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 30)
	oTpl.addBand(C_BAND_COLUMNHEADER, 0, 9)
	oTpl.addBand(C_BAND_DETAIL, 0, 16)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nColH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nHead, 0, 0, 186, 26, [ :shape = "rounded",:radius = 3,:fill = "#5d4037",:fill2 = "#a1887f",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 6, 3, 174, 12, "قائمة الأسعار  -  Price List", [ :fontsize = 22,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 6, 15, 174, 7, "منتجات المطبخ العربي : أسماء عربية وإنجليزية في تقرير واحد", [ :fontsize = 10,:color = "#efebe9" ])
	aCols = [ [ "الصورة", 0, 16, "center" ], [ "الرمز", 16, 20, "left" ], [ "الاسم", 36, 56, "left" ], [ "Name", 92, 56, "right" ],
		  [ "الوحدة", 148, 16, "center" ], [ "السعر", 164, 22, "right" ] ]
	for aCol in aCols {
		txt(oTpl, nColH, aCol[2], 0, aCol[3], 9, aCol[1], [ :bold = 1,:align = aCol[4],:fill = "#4e342e",:color = "#ffffff",:fontsize = 10 ])
	}
	cZebra = rule("#row % 2 = 0", "fill=#faf6f4")
	txt(oTpl, nDet, 0, 0, 186, 16, "", [ :fill = "#ffffff",:rules = [ cZebra ] ])
	img(oTpl, nDet, 1.5, 1.5, 13, 13, "{image}", [ :fit = "cover",:clip = "rounded",:radius = 2 ])
	txt(oTpl, nDet, 16, 0, 20, 16, "{code}", [ :fontsize = 9,:color = "#795548",:rtl = "ltr" ])
	txt(oTpl, nDet, 36, 0, 56, 16, "{ar}", [ :fontsize = 12,:bold = 1,:color = "#3e2723" ])
	txt(oTpl, nDet, 92, 0, 56, 16, "{en}", [ :fontsize = 10,:align = "right",:rtl = "ltr",:color = "#5d4037",:fontname = "Georgia" ])
	txt(oTpl, nDet, 148, 0, 16, 16, "{unit}", [ :fontsize = 9,:align = "center",:color = "#795548" ])
	txt(oTpl, nDet, 164, 0, 22, 16, "{price}", [ :format = "#,##0.00",:fontsize = 12,:bold = 1,:align = "right",:color = "#bf360c" ])
	lin(oTpl, nDet, 0, 16, 186, [ :linecolor = "#d7ccc8",:linewidth = 0.25 ])
	pageFooter(oTpl, nFoot, 186, "#bcaaa4")
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_pricelist.rrpt")

# 8. Contacts : a card for every person, Latin text inside an Arabic report
#------------------------------------------------------------------------------

func makeContacts
	oTpl = newPage("دليل الاتصال", "contacts", [ "name", "title", "phone", "email", "city", "avatar" ], "portrait", 12)
	oTpl.addBand(C_BAND_REPORTHEADER, 0, 28)
	oTpl.addBand(C_BAND_DETAIL, 0, 25)
	oTpl.addBand(C_BAND_PAGEFOOTER, 0, 9)
	nHead = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	nFoot = oTpl.findBand(C_BAND_PAGEFOOTER, 0)
	shp(oTpl, nHead, 0, 0, 186, 24, [ :shape = "rounded",:radius = 3,:fill = "#006064",:fill2 = "#00acc1",:gradient = "horizontal",:bordercolor = "" ])
	txt(oTpl, nHead, 6, 3, 130, 11, "دليل الاتصال", [ :fontsize = 22,:bold = 1,:color = "#ffffff" ])
	txt(oTpl, nHead, 6, 14, 150, 6, "الاسم والوظيفة والمدينة، وأرقام الهاتف والبريد الإلكتروني بالأحرف اللاتينية", [ :fontsize = 9,:color = "#b2ebf2" ])
	txt(oTpl, nHead, 140, 6, 40, 10, "{count()} جهات", [ :fontsize = 12,:bold = 1,:color = "#ffffff",:align = "right" ])
	shp(oTpl, nDet, 0, 1, 186, 22, [ :shape = "rounded",:radius = 3,:fill = "#f7fbfc",:bordercolor = "#cfe8ec",:borderwidth = 0.3 ])
	shp(oTpl, nDet, 0, 1, 3, 22, [ :fill = "#00acc1",:bordercolor = "" ])
	img(oTpl, nDet, 6, 3, 18, 18, "{avatar}", [ :fit = "cover",:clip = "ellipse" ])
	txt(oTpl, nDet, 28, 4, 80, 8, "{name}", [ :fontsize = 13,:bold = 1,:color = "#004d57" ])
	txt(oTpl, nDet, 28, 12, 80, 6, "{title}", [ :fontsize = 9.5,:color = "#52606d" ])
	txt(oTpl, nDet, 28, 17, 80, 5.5, "{city}", [ :fontsize = 8.5,:color = "#00838f" ])
	txt(oTpl, nDet, 110, 5, 70, 6, "{phone}", [ :fontsize = 10,:bold = 1,:align = "right",:rtl = "ltr",:color = "#1d2b36" ])
	txt(oTpl, nDet, 110, 12, 70, 6, "{email}", [ :fontsize = 9,:align = "right",:rtl = "ltr",:color = "#00838f" ])
	pageFooter(oTpl, nFoot, 186, "#80deea")
	oTpl.mirrorLayout()
	oTpl.saveFile("ar_contacts.rrpt")
