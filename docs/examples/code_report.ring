# A report defined in the code: no .rrpt file and no designer
load "guilib.ring"
load "../../reportlib/reportlib.ring"

aReport = [
	:title = "Product Stock",
	:dataset = "products",
	:datasets = [
		[
			:name = "products",
			:fields = [ "name", "category", "qty", "price" ]
		]
	],
	:bands = [
		[
			:type = "reportheader",
			:level = 0,
			:height = 28,
			:elements = [
				[
					:type = "shape",
					:x = 0,
					:y = 0,
					:w = 180,
					:h = 22,
					:shape = "rounded",
					:radius = 3,
					:bordercolor = "",
					:fill = "#1a237e",
					:fill2 = "#5c6bc0",
					:gradient = "horizontal"
				],
				[
					:type = "text",
					:x = 6,
					:y = 3,
					:w = 88,
					:h = 10,
					:text = "Product Stock",
					:fontname = "Georgia",
					:fontsize = 22,
					:bold = 1,
					:color = "#ffffff"
				],
				[
					:type = "text",
					:x = 6,
					:y = 13,
					:w = 88,
					:h = 6,
					:text = "{#recordcount} products - {#date}",
					:fontsize = 10,
					:color = "#c5cae9"
				],
				[
					:type = "text",
					:x = 96,
					:y = 5,
					:w = 78,
					:h = 12,
					:text = "{sum(qty * price)}",
					:format = "$ #,##0",
					:fontsize = 18,
					:bold = 1,
					:color = "#ffffff",
					:align = "right"
				]
			]
		],
		[
			:type = "columnheader",
			:level = 0,
			:height = 8,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 60,
					:h = 8,
					:text = "Product",
					:bold = 1,
					:fill = "#283593",
					:color = "#ffffff",
					:padding = 2
				],
				[
					:type = "text",
					:x = 60,
					:y = 0,
					:w = 45,
					:h = 8,
					:text = "Category",
					:bold = 1,
					:fill = "#283593",
					:color = "#ffffff"
				],
				[
					:type = "text",
					:x = 105,
					:y = 0,
					:w = 20,
					:h = 8,
					:text = "Qty",
					:bold = 1,
					:fill = "#283593",
					:color = "#ffffff",
					:align = "right"
				],
				[
					:type = "text",
					:x = 125,
					:y = 0,
					:w = 25,
					:h = 8,
					:text = "Price",
					:bold = 1,
					:fill = "#283593",
					:color = "#ffffff",
					:align = "right"
				],
				[
					:type = "text",
					:x = 150,
					:y = 0,
					:w = 30,
					:h = 8,
					:text = "Total",
					:bold = 1,
					:fill = "#283593",
					:color = "#ffffff",
					:align = "right",
					:padding = 2
				]
			]
		],
		[
			:type = "detail",
			:level = 0,
			:height = 7,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 60,
					:h = 7,
					:text = "{name}",
					:padding = 2,
					:bold = 1,
					:color = "#283593",
					:rules = [
						[
							:when = "#row % 2 = 0",
							:set = "fill=#eef0fb"
						]
					]
				],
				[
					:type = "text",
					:x = 60,
					:y = 0,
					:w = 45,
					:h = 7,
					:text = "{category}",
					:color = "#546e7a",
					:rules = [
						[
							:when = "#row % 2 = 0",
							:set = "fill=#eef0fb"
						]
					]
				],
				[
					:type = "text",
					:x = 105,
					:y = 0,
					:w = 20,
					:h = 7,
					:text = "{qty}",
					:align = "right",
					:rules = [
						[
							:when = "qty < 20",
							:set = "color=#c62828; bold=1; fill=#ffebee"
						],
						[
							:when = "#row % 2 = 0",
							:set = "fill=#eef0fb"
						]
					]
				],
				[
					:type = "text",
					:x = 125,
					:y = 0,
					:w = 25,
					:h = 7,
					:text = "{price}",
					:format = "#,##0.00",
					:align = "right",
					:rules = [
						[
							:when = "#row % 2 = 0",
							:set = "fill=#eef0fb"
						]
					]
				],
				[
					:type = "text",
					:x = 150,
					:y = 0,
					:w = 30,
					:h = 7,
					:text = "{qty * price}",
					:format = "#,##0",
					:align = "right",
					:bold = 1,
					:padding = 2,
					:rules = [
						[
							:when = "#row % 2 = 0",
							:set = "fill=#eef0fb"
						]
					]
				]
			]
		],
		[
			:type = "reportfooter",
			:level = 0,
			:height = 12,
			:elements = [
				[
					:type = "line",
					:x = 0,
					:y = 1,
					:w = 180,
					:h = 0,
					:linecolor = "#283593",
					:linewidth = 0.6
				],
				[
					:type = "text",
					:x = 0,
					:y = 3,
					:w = 100,
					:h = 7,
					:text = "{count()} products, {sum(qty)} items in stock",
					:italic = 1,
					:color = "#546e7a"
				],
				[
					:type = "text",
					:x = 120,
					:y = 3,
					:w = 60,
					:h = 7,
					:text = "{sum(qty * price)}",
					:format = "$ #,##0",
					:bold = 1,
					:fontsize = 12,
					:align = "right",
					:color = "#1a237e"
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
					:y = 2,
					:w = 180,
					:h = 5,
					:text = "Page {#page} of {#pages}",
					:fontsize = 8,
					:align = "right",
					:color = "#90a4ae"
				]
			]
		]
	]
]

aProducts = [
	[ "Laptop 14", "Computers", 12, 1150 ],     [ "Desktop Tower", "Computers", 25, 720 ],
	[ "Monitor 27", "Displays", 40, 290 ],      [ "Monitor 32", "Displays", 18, 410 ],
	[ "Mechanical Keyboard", "Accessories", 85, 95 ], [ "Wireless Mouse", "Accessories", 120, 28 ],
	[ "USB-C Dock", "Accessories", 33, 140 ],   [ "Router AX", "Network", 47, 130 ],
	[ "Switch 24 ports", "Network", 15, 260 ],  [ "Webcam HD", "Accessories", 64, 55 ]
]

new qApp {
	oReport = new Report
	oReport.setTemplate(aReport)                       # no .rrpt file, no designer
	oReport.setData("products", aProducts, [ "name", "category", "qty", "price" ])
	oReport.preview()
	exec()
}
