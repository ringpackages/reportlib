# The documentation of Ring Report Designer, made with ringdoc :
#
#     cd docs
#     ring C:\ring\tools\ringdoc\ringdoc.ring build [--refresh]      (or: ringdoc build)
#     ring tools/makeshots.ring                                      the pictures (samples and designer window)
#     ringdoc check
#     ringdoc pdf

aDocProject = [
	:name = "ReportLib",
	:tagline = "for Ring",
	:logo = "R",
	:description = "A visual report designer and a report engine for Ring, built with RingQt",
	:footer = "ReportLib - a report engine and a visual designer for Ring. Outputs and pictures on these pages come from the real programs.",
	:source = "src",
	:output = "html",
	:root = "..",
	:galleries = [
		[ :name = "samples", :folder = "samples/UsingReportLib", :prefix = "sample-", :run = "cd samples/UsingReportLib  then  ring {file}",
		  :skip = [ "sampledata.ring", "make_advanced.ring", "make_assets.ring", "make_more.ring", "make_subreport.ring", "make_templates.ring", "convert_rrpt.ring", "ar_employees_report.ring", "ar_invoice_report.ring", "ar_students_report.ring", "ar_inventory_report.ring", "ar_sales_report.ring", "ar_certificate_report.ring", "ar_pricelist_report.ring", "ar_contacts_report.ring", "ar_inline_report.ring", "sampledata_ar.ring", "make_arabic.ring" ] ],
		[ :name = "arabic", :folder = "samples/UsingReportLib", :prefix = "arabic-", :run = "cd samples/UsingReportLib  then  ring {file}",
		  :skip = [ "sampledata.ring", "make_advanced.ring", "make_assets.ring", "make_more.ring", "make_subreport.ring", "make_templates.ring", "convert_rrpt.ring", "employees_report.ring", "orders_report.ring", "invoice_report.ring", "catalog_report.ring", "directory_report.ring", "dashboard_report.ring", "salesmatrix_report.ring", "gradebook_report.ring", "stock_report.ring", "certificate_report.ring", "subreport_report.ring", "inline_report.ring", "sampledata_ar.ring", "make_arabic.ring" ] ]
	],
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["designer","The designer","Start"],
		["designer-tutorial","Designer tutorial: a product list","Start"],
		["tutorial","Your first report","Start"],
		["data","Data","Guide"],
		["elements","Elements","Guide"],
		["expressions","Expressions","Guide"],
		["layout","Bands, groups and pages","Guide"],
		["formatting","Conditional formatting, rich text, rotation","Guide"],
		["crosstabs-subreports","Cross-tabs and sub-reports","Guide"],
		["export","Preview, print and export","Guide"],
		["samples","Samples","Samples"],
		["arabic","Arabic and right-to-left reports","Samples"],
		["api","The Report class","Reference"],
		["template-format","The .rrpt file","Reference"],
		["testing","Tests and architecture","Reference"],
		["troubleshooting","Troubleshooting","Reference"]
	]
]
