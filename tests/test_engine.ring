# Headless test of the report engine (data -> pages -> PNG/PDF)
load "../reportlib/reportlib.ring"

new qApp {
	oTpl = new ReportTemplate
	oTpl.newDefaultReport()
	oTpl.setValue(:dataset, "people")
	oTpl.setValue(:title, "People Report")
	# Add a group and detail fields
	oTpl.addGroup("g1", "city")
	nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
	nW = oTpl.contentWidth()
	oTpl.addElementTo(nDetail, C_EL_TEXT, [:x = 0,:y = 0,:w = 60,:h = 7,:text = "{name}"])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [:x = 60,:y = 0,:w = 30,:h = 7,:text = "{age}",:align = "right"])
	oTpl.addElementTo(nDetail, C_EL_TEXT, [:x = 95,:y = 0,:w = 40,:h = 7,:text = "{salary}",:format = "#,##0.00",:align = "right"])
	nGH = oTpl.findBand(C_BAND_GROUPHEADER, 1)
	oTpl.addElementTo(nGH, C_EL_TEXT, [:x = 0,:y = 0,:w = 100,:h = 7,:text = "City : {city}",:bold = 1,:fill = "#dde6f0"])
	nGF = oTpl.findBand(C_BAND_GROUPFOOTER, 1)
	oTpl.addElementTo(nGF, C_EL_TEXT, [:x = 0,:y = 0,:w = 100,:h = 7,:text = "Total {city} : {sum(salary)} count={count()}",:italic = 1])
	nRF = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 10)
	oTpl.addElementTo(nRF, C_EL_TEXT, [:x = 0,:y = 2,:w = 150,:h = 7,:text = "Grand total {sum(salary)} avg={round(avg(age),1)}",:bold = 1])
	oTpl.saveFile("test1.rrpt")

	oReport = new Report("test1.rrpt")
	aRows = []
	aCities = ["Cairo","Alexandria","Giza"]
	for i = 1 to 60 {
		aRows + [ "Person " + i, 20 + i % 30, 1000 + i * 37.5, aCities[i % 3 + 1] ]
	}
	oReport.setData("people", aRows, ["name","age","salary","city"])
	n = oReport.generate()
	see "pages: " + n + nl
	oReport.exportImages("test1_p", 60)
	see "pdf: " + oReport.exportPDF("test1.pdf") + nl
}
