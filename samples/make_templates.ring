# Builds the sample report templates (.rrpt) using the ReportTemplate API.
# Run from this folder :  ring make_templates.ring
# (Normally you would design them visually with reportdesigner.ring)
load "guilib.ring"
load "../reportlib/reportlib.ring"

makeSales()
makeOrders()
see "Templates created." + nl

# Employees grouped by city - data is a 2D list
func makeSales
	oTpl = new ReportTemplate()
	oTpl.newDefaultReport()
	oTpl.setValue(:title, "Employees by City")
	oTpl.setValue(:dataset, "employees")
	oTpl.setDataSetSchema("employees", [ "name", "department", "age", "salary", "city" ])
	oTpl.addGroup("city", "city")
	nW = oTpl.contentWidth()
	nRH = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	oTpl.setElementProp(oTpl.elementIDs(nRH)[1], :text, "Employees by City")
	oTpl.addElementTo(nRH, C_EL_TEXT, [[:x,0],[:y,12],[:w,nW],[:h,6],[:text,"Printed on {#date} - {#recordcount} employees"],
		[:align,"center"],[:color,"#607d8b"]])
	oTpl.setBandHeight(nRH, 22)
	nCH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	aCols = [ [ "Name", 0, 60, "left" ], [ "Department", 60, 45, "left" ], [ "Age", 105, 20, "right" ], [ "Salary", 125, 45, "right" ] ]
	for aCol in aCols {
		oTpl.addElementTo(nCH, C_EL_TEXT, [[:x,aCol[2]],[:y,0],[:w,aCol[3]],[:h,7],[:text,aCol[1]],[:bold,1],
			[:align,aCol[4]],[:fill,"#37474f"],[:color,"#ffffff"]])
	}
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	oTpl.addElementTo(nGH, C_EL_TEXT, [[:x,0],[:y,1],[:w,170],[:h,7],[:text,"City : {city}"],[:bold,1],[:fill,"#dde6f0"]])
	nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,0],[:y,0],[:w,60],[:h,6],[:text,"{name}"]])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,60],[:y,0],[:w,45],[:h,6],[:text,"{department}"]])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,105],[:y,0],[:w,20],[:h,6],[:text,"{age}"],[:align,"right"]])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,125],[:y,0],[:w,45],[:h,6],[:text,"{salary}"],[:format,"#,##0.00"],[:align,"right"],
		[:rules, [
			[ [ "when", "salary >= 5000" ], [ "set", "color=#1b5e20; bold=1; fill=#e8f5e9" ] ],
			[ [ "when", "salary < 3000" ], [ "set", "color=#b71c1c; fill=#ffebee" ] ]
		] ] ])
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	oTpl.addElementTo(nGF, C_EL_LINE, [[:x,60],[:y,0],[:w,110],[:h,0]])
	oTpl.addElementTo(nGF, C_EL_TEXT, [[:x,0],[:y,1],[:w,125],[:h,6],[:text,"{city} : {count()} employees, average age {round(avg(age),1)}"],[:italic,1]])
	oTpl.addElementTo(nGF, C_EL_TEXT, [[:x,125],[:y,1],[:w,45],[:h,6],[:text,"{sum(salary)}"],[:format,"#,##0.00"],[:align,"right"],[:bold,1]])
	nRF = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 12)
	oTpl.addElementTo(nRF, C_EL_TEXT, [[:x,0],[:y,3],[:w,125],[:h,7],[:text,"Grand total"],[:bold,1],[:size,12]])
	oTpl.addElementTo(nRF, C_EL_TEXT, [[:x,125],[:y,3],[:w,45],[:h,7],[:text,"{sum(salary)}"],[:format,"#,##0.00"],[:align,"right"],[:bold,1],[:size,12]])
	oTpl.saveFile("employees.rrpt")

# Orders with nested item lists - master/detail, data is a list of hash tables
func makeOrders
	oTpl = new ReportTemplate()
	oTpl.newDefaultReport()
	oTpl.setValue(:title, "Orders")
	oTpl.setValue(:dataset, "orders")
	oTpl.setDataSetSchema("orders", [ "number", "customer", "date", "items" ])
	oTpl.setPaper("A4", "portrait")
	nW = oTpl.contentWidth()
	nRH = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	oTpl.setElementProp(oTpl.elementIDs(nRH)[1], :text, "{@company} - Orders")
	nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
	oTpl.setBandHeight(nDetail, 9)
	oTpl.setBandProp(nDetail, :keeptogether, 1)
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,0],[:y,2],[:w,40],[:h,6],[:text,"Order # {number}"],[:bold,1],[:fill,"#e3f2fd"]])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,40],[:y,2],[:w,80],[:h,6],[:text,"{customer}"],[:fill,"#e3f2fd"]])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [[:x,120],[:y,2],[:w,50],[:h,6],[:text,"{date}"],[:format,"dd MMM yyyy"],[:align,"right"],[:fill,"#e3f2fd"]])
	nItems = oTpl.addBand(C_BAND_DETAIL, 0, 6)
	oTpl.setBandProp(nItems, :source, "items")
	oTpl.addElementTo(nItems, C_EL_TEXT, [[:x,5],[:y,0],[:w,85],[:h,5.5],[:text,"{product}"]])
	oTpl.addElementTo(nItems, C_EL_TEXT, [[:x,90],[:y,0],[:w,20],[:h,5.5],[:text,"{qty}"],[:align,"right"]])
	oTpl.addElementTo(nItems, C_EL_TEXT, [[:x,110],[:y,0],[:w,25],[:h,5.5],[:text,"{price}"],[:format,"#,##0.00"],[:align,"right"]])
	oTpl.addElementTo(nItems, C_EL_TEXT, [[:x,135],[:y,0],[:w,35],[:h,5.5],[:text,"{qty * price}"],[:format,"#,##0.00"],[:align,"right"]])
	oTpl.saveFile("orders.rrpt")
