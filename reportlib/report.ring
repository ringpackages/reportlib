/*
**	Project : Ring Report Designer
**	File    : reportlib/report.ring
**	Purpose : Report - the class used by Ring applications
**
**	Example
**		load "reportlib/reportlib.ring"
**		new qApp {
**			oReport = new Report("customers.rrpt")
**			oReport.setData("customers", aRows, [ "name", "city", "balance" ])
**			oReport.setParam("title", "Customers")
**			oReport.preview()			# or print() / exportPDF("out.pdf")
**			exec()
**		}
*/

class Report

	oTemplate  = NULL		# ReportTemplate
	oFonts     = NULL
	oGen       = NULL
	oRenderer  = NULL
	aDataSets  = []
	aParams    = []
	cBaseDir   = ""
	oPrinter   = NULL
	nPages     = 0
	lGenerated = false
	cError     = ""

	func init cFile
		oTemplate = new ReportTemplate()
		oFonts = new ReportFonts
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

	func loadFromString cJson
		lGenerated = false
		if not oTemplate.fromJson(cJson) {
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
		for i = 1 to len(aDataSets) {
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
		oDevicePrinter.setPageSizeMM(new qSizeF() {
			setWidth(nPaperW)
			setHeight(nPaperH)
		})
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
