# A report defined in the code: no .rrpt file and no designer
load "guilib.ring"
load "../../reportlib/reportlib.ring"

aReport = [
	:title = "Price list",
	:dataset = "products",
	:datasets = [ [ :name = "products", :fields = [ "name", "price" ] ] ],
	:bands = [
		[ :type = "detail", :level = 0, :height = 6, :elements = [
			[ :type = "text", :x = 0, :y = 0, :w = 120, :h = 6, :text = "{name}" ],
			[ :type = "text", :x = 120, :y = 0, :w = 60, :h = 6, :text = "{price}", :align = "right" ]
		] ]
	]
]

new qApp {
	oReport = new Report
	oReport.setTemplate(aReport)                       # no .rrpt file, no designer
	oReport.setData("products", [ [ "Mouse", 14 ], [ "Keyboard", 25 ] ], [ "name", "price" ])
	oReport.preview()
	exec()
}
