# The documentation of Ring Report Designer, made with ringdoc :
#
#     cd docs
#     ring C:\ring\tools\ringdoc\ringdoc.ring build [--refresh]      (or: ringdoc build)
#     ring tools/makeshots.ring                                      the pictures (samples and designer window)
#     ringdoc check
#     ringdoc pdf

aDocProject = [
	:name = "Report Designer",
	:tagline = "for Ring",
	:logo = "R",
	:description = "A visual report designer and a report engine for Ring, built with RingQt",
	:footer = "Ring Report Designer - a visual designer and report engine for Ring. Outputs and pictures on these pages come from the real programs.",
	:source = "src",
	:output = "html",
	:root = "..",
	:galleries = [
		[ :name = "samples", :folder = "samples", :prefix = "sample-", :run = "cd samples  then  ring {file}",
		  :skip = [ "sampledata.ring", "make_advanced.ring", "make_assets.ring", "make_more.ring", "make_subreport.ring", "make_templates.ring", "convert_rrpt.ring" ] ]
	],
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["designer","The designer","Start"],
		["tutorial","Your first report","Start"],
		["data","Data","Guide"],
		["elements","Elements","Guide"],
		["expressions","Expressions","Guide"],
		["layout","Bands, groups and pages","Guide"],
		["formatting","Conditional formatting, rich text, rotation","Guide"],
		["crosstabs-subreports","Cross-tabs and sub-reports","Guide"],
		["export","Preview, print and export","Guide"],
		["samples","Samples","Samples"],
		["api","The Report class","Reference"],
		["template-format","The .rrpt file","Reference"],
		["testing","Tests and architecture","Reference"],
		["troubleshooting","Troubleshooting","Reference"]
	]
]
