/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/report.ring
**	Purpose : Report - the class used by Ring applications
**
**	Example
**		load "reportlib.ring"
**		new qApp {
**			oReport = new Report("customers.rrpt")
**			oReport.setData("customers", aRows, [ "name", "city", "balance" ])
**			oReport.setParam("title", "Customers")
**			oReport.preview()			# or print() / exportPDF("out.pdf")
**			exec()
**		}
*/

class Report
	oTemplate  = new ReportTemplate()		# created with the object, so "new Report" works without a file
	oFonts     = new ReportFonts
	oGen       = NULL
	oRenderer  = NULL
	aDataSets  = []
	aParams    = []
	cBaseDir   = ""
	oPrinter   = NULL
	nPages     = 0
	lGenerated = false
	cError     = ""
	aOptions   = [ [ "htmlembed", 1 ], [ "htmldpi", 150 ], [ "csvseparator", "," ], [ "csvmode", "detail" ], [ "csvbom", 0 ] ]

	func init cFile
		if isstring(cFile) and cFile != "" { loadFile(cFile) }

	# Template
	#--------------------------------------------------------------------------

	func loadFile cFile
		# Load the report template, returns true/false (see lastError())
		lGenerated = false
		if not oTemplate.loadFile(cFile) {
			cError = rptLastError()
			return false
		}
		cBaseDir = rptFileDir(cFile)
		# Default parameter values
		for aParam in oTemplate.defaultParams() {
			if find(aParams, lower(aParam[1]), 1) = 0 { aParams + [ lower(aParam[1]), aParam[2] ] }
		}
		return true

	func loadFromString cText
		lGenerated = false
		if not oTemplate.fromCode(cText) {
			cError = rptLastError()
			return false
		}
		return true

	func setTemplate aTemplateData
		oTemplate.aData = aTemplateData
		oTemplate.normalize()
		lGenerated = false

	func setBaseDir cDir
		cBaseDir = cDir

	func lastError
		return cError

	func title
		return oTemplate.getValue(:title)

	# Data
	#--------------------------------------------------------------------------

	func setData cName, aRows, aColumns
		# aRows : 2D list or list of hash tables
		lGenerated = false
		aDS = rptMakeDataSet(cName, aRows, aColumns)
		nPos = findDataSet(cName)
		if nPos > 0 { aDataSets[nPos] = aDS else aDataSets + aDS }

	func setRecord cName, aHash
		# A single record (hash table)
		setData(cName, [ aHash ], [])

	func setParam cName, value
		lGenerated = false
		nPos = find(aParams, lower(cName), 1)
		if nPos > 0 { aParams[nPos][2] = value else aParams + [ lower(cName), value ] }

	func clearData
		aDataSets = []
		lGenerated = false

	func findDataSet cName
		nLenDataSets = len(aDataSets)
		for i = 1 to nLenDataSets {
			if lower(aDataSets[i][:name]) = lower(cName) { return i }
		}
		return 0

	# Generation
	#--------------------------------------------------------------------------

	func generate
		# Build the pages, returns the number of pages
		oGen = new ReportGenerator(ref(oFonts))
		oGen.setTemplate(oTemplate.aData, cBaseDir)
		oGen.setData(aDataSets, aParams)
		nPages = oGen.generate()
		oRenderer = new ReportRenderer(ref(oFonts))
		oRenderer.setElements(oGen.aElDefs)
		lGenerated = true
		return nPages

	func pageCount
		if not lGenerated { generate() }
		return nPages

	# Drawing pages
	#--------------------------------------------------------------------------

	func paperWidth
		return oTemplate.pageWidth()

	func paperHeight
		return oTemplate.pageHeight()

	func drawPage oPainter, nPage, nScale
		# Draw one page on the painter. nScale = device pixels per layout unit (1/10 mm)
		if not lGenerated { generate() }
		oPainter.save()
		oPainter.scale(nScale, nScale)
		oPainter.translate(rptU(oTemplate.page(:ml)), rptU(oTemplate.page(:mt)))
		oPainter.setRenderHint(1, true)
		oPainter.setRenderHint(2, true)
		oPainter.setRenderHint(4, true)
		oRenderer.drawItems(oPainter, oGen.pageItems(nPage))
		oPainter.restore()

	func drawAllPages oPainter, oDevicePrinter
		# Draw all pages on a printer device (preview, print, PDF)
		if not lGenerated { generate() }
		nDeviceW = oDevicePrinter.pageRect(6).width()
		nScale = nDeviceW / rptU(oTemplate.pageWidth())
		for i = 1 to nPages {
			if i > 1 { oDevicePrinter.newPage() }
			drawPage(oPainter, i, nScale)
		}

	func configurePrinter oDevicePrinter
		nPaperW = oTemplate.pageWidth()
		nPaperH = oTemplate.pageHeight()
		oDevicePrinter.setFullPage(true)
		if isMethod(oDevicePrinter,:setPageSizeMM) {
			oDevicePrinter.setPageSizeMM(new qSizeF() {
				setWidth(nPaperW)
				setHeight(nPaperH)
			})
		else
			oDevicePrinter.setPageSize(new QPageSize2(new qSizeF() {
				setWidth(nPaperW)
				setHeight(nPaperH)
			},0))
		}
		oDevicePrinter.setDocName(oTemplate.getValue(:title))

	# Output
	#--------------------------------------------------------------------------

	func exportPDF cFile
		if not lGenerated { generate() }
		oPdf = new qPrinter(2) {
			setOutputFormat(1)
			setOutputFileName(cFile)
		}
		configurePrinter(oPdf)
		oPainter = new qPainter()
		oPainter.begin(oPdf)
		drawAllPages(oPainter, oPdf)
		oPainter.endPaint()
		return fexists(cFile)

	func setOption cName, value
		# Export options : htmlembed (1/0), htmldpi (picture quality), csvseparator, csvmode (detail/all), csvbom (1/0)
		nPos = find(aOptions, lower(cName), 1)
		if nPos > 0 { aOptions[nPos][2] = value else aOptions + [ lower(cName), value ] }

	func option cName
		nPos = find(aOptions, lower(cName), 1)
		if nPos > 0 { return aOptions[nPos][2] }
		return ""

	func exportHTML cFile
		# One self contained HTML file (all the pages), returns true when written
		if not lGenerated { generate() }
		oExporter = new ReportHtmlExporter(ref(oGen), ref(oRenderer), ref(oTemplate), ref(oFonts))
		return oExporter.export(cFile, nPages, option("htmlembed") != 0, option("htmldpi"))

	func exportCSV cFile
		# The table of the report : the column header texts then one line per detail record
		# (csvmode "all" : every printed band, the band name is the first cell)
		oCsvGen = new ReportGenerator(ref(oFonts))
		oCsvGen.setTemplate(oTemplate.aData, cBaseDir)
		oCsvGen.setData(aDataSets, aParams)
		oCsvGen.setCollect(option("csvmode"))
		oCsvGen.generate()
		cSep = option("csvseparator")
		cText = ""
		if option("csvbom") != 0 { cText += char(239) + char(187) + char(191) }
		if len(oCsvGen.aCsvHead) > 0 and option("csvmode") != "all" {
			cText += rptCsvLine(oCsvGen.aCsvHead, cSep) + char(13) + char(10)
		elseif len(oCsvGen.aCsvHead) > 0
			cText += rptCsvLine(rptCsvPrefix("band", oCsvGen.aCsvHead), cSep) + char(13) + char(10)
		}
		for aRow in oCsvGen.aCsvRows { cText += rptCsvLine(aRow, cSep) + char(13) + char(10) }
		rptWriteText(cFile, cText)
		return fexists(cFile)

	func exportImages cFolderAndPrefix, nDPI
		# Save every page as PNG : prefix + page number + ".png" (returns the number of files)
		if not lGenerated { generate() }
		if nDPI <= 0 { nDPI = 96 }
		nScale = nDPI / 254
		nW = floor( rptU(oTemplate.pageWidth()) * nScale )
		nH = floor( rptU(oTemplate.pageHeight()) * nScale )
		for i = 1 to nPages {
			oPix = new qPixmap2(nW, nH)
			oPix.fill(rptQColor("#FFFFFF"))
			oPainter = new qPainter()
			oPainter.begin(oPix)
			drawPage(oPainter, i, nScale)
			oPainter.endPaint()
			oPix.save(cFolderAndPrefix + i + ".png", "PNG", 100)
		}
		return nPages

	func preview
		# Open the preview window (needs a running QApp)
		if not lGenerated { generate() }
		$oRptPreviewReport = ref(self)
		OpenWindow(:ReportPreviewWindow)

	func printReport
		# Show the print dialog and print
		if not lGenerated { generate() }
		oPrinter = new qPrinter(1)
		configurePrinter(oPrinter)
		oDialog = new qPrintDialog(oPrinter, NULL)
		if oDialog.exec() = 1 {
			oPainter = new qPainter()
			oPainter.begin(oPrinter)
			drawAllPages(oPainter, oPrinter)
			oPainter.endPaint()
			return true
		}
		return false

	func printDirect
		# Print to the default printer without a dialog
		if not lGenerated { generate() }
		oPrinter = new qPrinter(1)
		configurePrinter(oPrinter)
		oPainter = new qPainter()
		oPainter.begin(oPrinter)
		drawAllPages(oPainter, oPrinter)
		oPainter.endPaint()
		return true
