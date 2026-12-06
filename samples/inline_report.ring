# Sample app : a report written as a Ring list inside the program, no .rrpt file (Report.setTemplate)
# Run from this folder :  ring inline_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"

aReport = [
	:title = "Price list",
	:dataset = "products",
	:page = [
		:size = "A4",
		:orientation = "portrait",
		:width = 210,
		:height = 297,
		:ml = 15,
		:mt = 15,
		:mr = 15,
		:mb = 15
	],
	:datasets = [
		[
			:name = "products",
			:fields = [ "name", "category", "price" ]
		]
	],
	:groups = [
		[
			:name = "category",
			:expr = "category"
		]
	],
	:bands = [
		[
			:type = "reportheader",
			:level = 0,
			:height = 16,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 2,
					:w = 180,
					:h = 10,
					:text = "Price list - {#recordcount} products",
					:fontsize = 18,
					:bold = 1
				]
			]
		],
		[
			:type = "columnheader",
			:level = 0,
			:height = 7,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 120,
					:h = 7,
					:text = "Product",
					:bold = 1,
					:fill = "#37474f",
					:color = "#ffffff"
				],
				[
					:type = "text",
					:x = 120,
					:y = 0,
					:w = 60,
					:h = 7,
					:text = "Price",
					:bold = 1,
					:align = "right",
					:fill = "#37474f",
					:color = "#ffffff"
				]
			]
		],
		[
			:type = "groupheader",
			:level = 1,
			:height = 7,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 1,
					:w = 180,
					:h = 6,
					:text = "{category}",
					:bold = 1,
					:fill = "#eceff1"
				]
			]
		],
		[
			:type = "detail",
			:level = 0,
			:height = 6,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 120,
					:h = 6,
					:text = "{name}"
				],
				[
					:type = "text",
					:x = 120,
					:y = 0,
					:w = 60,
					:h = 6,
					:text = "{price}",
					:align = "right",
					:format = "#,##0.00",
					:rules = [
						[
							:when = "price >= 100",
							:set = "color=#b71c1c; bold=1"
						]
					]
				]
			]
		],
		[
			:type = "groupfooter",
			:level = 1,
			:height = 7,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 1,
					:w = 120,
					:h = 6,
					:text = "{count()} in {category}",
					:italic = 1
				],
				[
					:type = "text",
					:x = 120,
					:y = 1,
					:w = 60,
					:h = 6,
					:text = "{sum(price)}",
					:align = "right",
					:bold = 1,
					:format = "#,##0.00"
				]
			]
		],
		[
			:type = "pagefooter",
			:level = 0,
			:height = 8,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 1,
					:w = 180,
					:h = 5,
					:text = "Page {#page} of {#pages}",
					:align = "right",
					:fontsize = 8
				]
			]
		]
	]
]

aProducts = [
	[ "Keyboard", "Accessories", 25 ], [ "Mouse", "Accessories", 14 ], [ "USB-C Dock", "Accessories", 95 ],
	[ "Monitor 24", "Displays", 190 ], [ "Monitor 32", "Displays", 340 ],
	[ "Laptop 14", "Computers", 1150 ], [ "Desktop Tower", "Computers", 720 ]
]

new qApp {
	oReport = new Report
	oReport.setTemplate(aReport)
	oReport.setData("products", aProducts, [ "name", "category", "price" ])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("inline.pdf")
		see "inline.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
