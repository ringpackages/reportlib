# A template built in code: title, column headers, a group by city with a subtotal, a grand total and page numbers.
# The report is then given to Report with setTemplate, no file is needed.
load "guilib.ring"
load "../../reportlib/reportlib.ring"

oTpl = new ReportTemplate()
oTpl.newReport()
oTpl.setValue(:title, "Salaries by city")
oTpl.setValue(:dataset, "staff")
oTpl.setDataSetSchema("staff", [ "name", "city", "salary" ])
oTpl.setPaper("A4", "portrait")
oTpl.addGroup("city", "city")

# add all the bands first: the band numbers change when a band is added, so look them up after
oTpl.addBand(C_BAND_REPORTHEADER, 0, 16)
oTpl.addBand(C_BAND_COLUMNHEADER, 0, 8)
oTpl.addBand(C_BAND_DETAIL, 0, 6)
oTpl.addBand(C_BAND_REPORTFOOTER, 0, 10)
oTpl.addBand(C_BAND_PAGEFOOTER, 0, 8)
nHead   = oTpl.findBand(C_BAND_REPORTHEADER, 0)
nCols   = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
nGroupH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
nGroupF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
nTotal  = oTpl.findBand(C_BAND_REPORTFOOTER, 0)
nFoot   = oTpl.findBand(C_BAND_PAGEFOOTER, 0)

oTpl.addElementTo(nHead, C_EL_TEXT, [ [:x,0],[:y,2],[:w,180],[:h,10],[:text,"Salaries by city"],[:fontsize,18],[:bold,1] ])
oTpl.addElementTo(nCols, C_EL_TEXT, [ [:x,0],[:y,0],[:w,90],[:h,7],[:text,"Name"],[:bold,1],[:fill,"#37474f"],[:color,"#ffffff"] ])
oTpl.addElementTo(nCols, C_EL_TEXT, [ [:x,90],[:y,0],[:w,90],[:h,7],[:text,"Salary"],[:bold,1],[:align,"right"],[:fill,"#37474f"],[:color,"#ffffff"] ])
oTpl.addElementTo(nGroupH, C_EL_TEXT, [ [:x,0],[:y,1],[:w,180],[:h,6],[:text,"{city}"],[:bold,1],[:fill,"#eceff1"] ])
oTpl.addElementTo(nDetail, C_EL_TEXT, [ [:x,0],[:y,0],[:w,90],[:h,6],[:text,"{name}"] ])
oTpl.addElementTo(nDetail, C_EL_TEXT, [ [:x,90],[:y,0],[:w,90],[:h,6],[:text,"{salary}"],[:align,"right"],[:format,"#,##0.00"],
	[:rules, [ [ [ "when", "salary >= 5000" ], [ "set", "color=#1b5e20; bold=1" ] ] ]] ])
oTpl.addElementTo(nGroupF, C_EL_TEXT, [ [:x,0],[:y,1],[:w,90],[:h,6],[:text,"{city}: {count()} people"],[:italic,1] ])
oTpl.addElementTo(nGroupF, C_EL_TEXT, [ [:x,90],[:y,1],[:w,90],[:h,6],[:text,"{sum(salary)}"],[:align,"right"],[:bold,1],[:format,"#,##0.00"] ])
oTpl.addElementTo(nTotal, C_EL_TEXT, [ [:x,0],[:y,2],[:w,90],[:h,6],[:text,"All cities"],[:bold,1] ])
oTpl.addElementTo(nTotal, C_EL_TEXT, [ [:x,90],[:y,2],[:w,90],[:h,6],[:text,"{sum(salary)}"],[:align,"right"],[:bold,1],[:format,"#,##0.00"] ])
oTpl.addElementTo(nFoot, C_EL_TEXT, [ [:x,0],[:y,1],[:w,180],[:h,5],[:text,"Page {#page} of {#pages}"],[:align,"right"],[:fontsize,8] ])

aStaff = [
	[ "Ali", "Cairo", 4100 ], [ "Mona", "Cairo", 5300 ], [ "Omar", "Giza", 3900 ],
	[ "Hana", "Giza", 6100 ], [ "Sami", "Luxor", 3500 ]
]

new qApp {
	oReport = new Report("")
	oReport.setTemplate(oTpl.aData)
	oReport.setData("staff", aStaff, [ "name", "city", "salary" ])
	? "pages : " + oReport.generate()
	if len(sysargv) >= 3 and sysargv[3] = "--shot" { oReport.exportImages(sysargv[4], 90) }
	oReport.exportCSV("build_template.csv")
	? read("build_template.csv")
	remove("build_template.csv")
}
