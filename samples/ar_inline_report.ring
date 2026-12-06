# Sample app (Arabic, right to left) : a report written as a Ring list inside the program, no .rrpt file
# Run from this folder :  ring ar_inline_report.ring [--pdf]
load "guilib.ring"
load "../reportlib/reportlib.ring"

aReport = [
	:title = "قائمة الكتب",
	:dataset = "books",
	:page = [
		:size = "A4",
		:orientation = "portrait",
		:width = 210,
		:height = 297,
		:ml = 15,
		:mt = 15,
		:mr = 15,
		:mb = 15,
		:rtl = 1
	],
	:datasets = [
		[
			:name = "books",
			:fields = [ "title", "author", "year", "price" ]
		]
	],
	:bands = [
		[
			:type = "reportheader",
			:level = 0,
			:height = 26,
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
					:fill = "#004d40",
					:fill2 = "#26a69a",
					:gradient = "horizontal"
				],
				[
					:type = "text",
					:x = 6,
					:y = 3,
					:w = 168,
					:h = 10,
					:text = "قائمة الكتب",
					:fontname = "Tahoma",
					:fontsize = 20,
					:bold = 1,
					:color = "#ffffff",
					:align = "right"
				],
				[
					:type = "text",
					:x = 6,
					:y = 13,
					:w = 168,
					:h = 6,
					:text = "عنوان الكتاب والمؤلف وسنة النشر والسعر، من تقرير مكتوب بالكامل في الشيفرة",
					:fontname = "Tahoma",
					:fontsize = 9,
					:color = "#b2dfdb",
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
					:x = 80,
					:y = 0,
					:w = 100,
					:h = 8,
					:text = "الكتاب",
					:fontname = "Tahoma",
					:bold = 1,
					:color = "#ffffff",
					:fill = "#37474f",
					:align = "right"
				],
				[
					:type = "text",
					:x = 40,
					:y = 0,
					:w = 40,
					:h = 8,
					:text = "سنة النشر",
					:fontname = "Tahoma",
					:bold = 1,
					:color = "#ffffff",
					:fill = "#37474f",
					:align = "right"
				],
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 40,
					:h = 8,
					:text = "السعر",
					:fontname = "Tahoma",
					:bold = 1,
					:color = "#ffffff",
					:fill = "#37474f",
					:align = "left"
				]
			]
		],
		[
			:type = "detail",
			:level = 0,
			:height = 11,
			:elements = [
				[
					:type = "text",
					:x = 80,
					:y = 0,
					:w = 100,
					:h = 6,
					:text = "{title}",
					:fontname = "Tahoma",
					:bold = 1,
					:align = "right",
					:rules = [
						[
							:when = "#row % 2 = 0",
							:set = "fill=#f1f8f7"
						]
					]
				],
				[
					:type = "text",
					:x = 80,
					:y = 5,
					:w = 100,
					:h = 5,
					:text = "{author}",
					:fontname = "Tahoma",
					:fontsize = 8,
					:color = "#607d8b",
					:align = "right"
				],
				[
					:type = "text",
					:x = 40,
					:y = 0,
					:w = 40,
					:h = 10,
					:text = "{year}",
					:fontname = "Tahoma",
					:align = "right"
				],
				[
					:type = "text",
					:x = 0,
					:y = 0,
					:w = 40,
					:h = 10,
					:text = "{price}",
					:fontname = "Tahoma",
					:format = "#,##0.00",
					:bold = 1,
					:align = "left"
				]
			]
		],
		[
			:type = "pagefooter",
			:level = 0,
			:height = 9,
			:elements = [
				[
					:type = "text",
					:x = 0,
					:y = 2,
					:w = 180,
					:h = 5,
					:text = "صفحة {#page} من {#pages}",
					:fontname = "Tahoma",
					:fontsize = 8,
					:color = "#607d8b",
					:align = "center"
				]
			]
		]
	]
]

aBooks = [
	[ :title = "ألف ليلة وليلة", :author = "مجهول", :year = 1450, :price = 85 ],
	[ :title = "مقدمة ابن خلدون", :author = "عبد الرحمن بن خلدون", :year = 1377, :price = 120.5 ],
	[ :title = "الأيام", :author = "طه حسين", :year = 1929, :price = 45 ],
	[ :title = "ثلاثية القاهرة", :author = "نجيب محفوظ", :year = 1957, :price = 150 ],
	[ :title = "كليلة ودمنة", :author = "ابن المقفع", :year = 750, :price = 60 ],
	[ :title = "رسالة الغفران", :author = "أبو العلاء المعري", :year = 1033, :price = 72.25 ]
]

new qApp {
	oReport = new Report
	oReport.setTemplate(aReport)
	oReport.setData("books", aBooks, [])
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("ar_inline.pdf")
		see "ar_inline.pdf created" + nl
	else
		oReport.preview()		# preview window with print / PDF / image export
		exec()
	}
}
