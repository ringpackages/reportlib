# The pictures of the chapter "Designer tutorial" (docs/src/designer-tutorial.md).
# The designer opens, the steps of the chapter are done one after another (with the same handlers that the menus,
# the Data panel and the Properties panel call) and the window is saved as a picture after each step.
# It also saves docs/examples/product_list.rrpt, the report that the chapter builds.
# Run from the docs folder :  ring tools/makedesignertut.ring
load "guilib.ring"
load "reportlib.ring"
load "../tools/reportdesigner/designer/dutils.ring"
load "../tools/reportdesigner/designer/dschema.ring"
load "../tools/reportdesigner/designer/dstate.ring"
load "../tools/reportdesigner/designer/dcanvas.ring"
load "../tools/reportdesigner/designer/dprops.ring"
load "../tools/reportdesigner/designer/dactions.ring"
load "../tools/reportdesigner/designer/ddialogs.ring"
load "../tools/reportdesigner/designer/dwindow.ring"

$cTutOut = currentdir() + "/html/img/shots/"
$cTutReport = currentdir() + "/examples/product_list.rrpt"
nTutStep = 0
oTutTimer = NULL
oTutTimer2 = NULL

new qApp {
	styleFusion()
	openWindow(:ReportDesignerController)
	oTutTimer = new qTimer(NULL) {
		setInterval(1000)
		setTimeoutEvent("tutStep()")
		start()
	}
	exec()
}

func tutShot cName
	d = $oRptDesigner
	oRect = new qRect() { setRect(0, 0, d.oWin.width(), d.oWin.height()) }
	d.oWin.grab(oRect).save($cTutOut + "dtut-" + cName + ".png", "PNG", 100)
	see "saved " + cName + nl

func tutCompress
	# the pictures are saved without compression by the library : save them again with the strongest PNG compression
	for cFile in dir("html/img/shots") {
		if cFile[2] = 0 and left(cFile[1], 5) = "dtut-" and right(cFile[1], 4) = ".png" {
			cPath = "html/img/shots/" + cFile[1]
			oPix = new qPixmap(cPath)
			if not oPix.isNull() {
				oPix.save(cPath + ".tmp", "PNG", 0)
				if fexists(cPath + ".tmp") {
					if len(read(cPath + ".tmp")) > 0 {
						remove(cPath)
						rename(cPath + ".tmp", cPath)
					else
						remove(cPath + ".tmp")
					}
				}
			}
		}
	}

func tutGrab oWidget, cName
	oRect = new qRect() { setRect(0, 0, oWidget.width(), oWidget.height()) }
	oWidget.grab(oRect).save($cTutOut + "dtut-" + cName + ".png", "PNG", 100)
	see "saved " + cName + nl

func tutDialogStep
	# runs while the Data Sets dialog is open
	oTutTimer2.stop()
	d = $oRptDesigner
	d.dataAddRow(1)
	d.oDlgTable1.item(0, 0).setText("products")
	d.oDlgTable1.item(0, 1).setText("name, category, price, qty")
	d.oDlgTable1.setCurrentCell(0, 1)
	tutGrab(d.oDlg, "2-dataset-dialog")
	d.oDlg.accept()

func tutViewStep
	# runs while the Sample Data window is open
	oTutTimer2.stop()
	d = $oRptDesigner
	tutGrab(d.oDlg, "12-sampledata")
	d.oDlg.accept()

func tutPickField cField
	# the same call as a double click on a field of the Data panel (fieldDoubleClicked)
	$oRptDesigner.insertTextElement("{" + cField + "}")

func tutSetX nX, nW
	d = $oRptDesigner
	d.applyProperty("x", nX, "num")
	d.applyProperty("w", nW, "num")

func tutStep
	nTutStep++
	d = $oRptDesigner
	nContent = d.oTpl.contentWidth()
	switch nTutStep {
		case 1
			# step 1 : a new report
			d.newReport()
			d.refreshAll()
		case 2
			tutShot("1-new")
		case 3
			# step 2 : the data set
			oTutTimer2 = new qTimer(NULL) {
				setInterval(600)
				setSingleShot(true)
				setTimeoutEvent("tutDialogStep()")
				start()
			}
			d.dataDialog()
		case 4
			tutShot("3-dataset-added")
		case 5
			# step 3 : the main data set
			d.clearSelection()
			d.nBand = 0
			d.applyProperty("title", "Product List", "str")
			d.applyProperty("dataset", "products", "combo-edit")
			d.refreshAll()
		case 6
			tutShot("4-main-dataset")
		case 7
			# step 4 : the title
			nTitle = d.oTpl.elementIDs(d.oTpl.findBand(C_BAND_REPORTHEADER, 0))[1]
			d.selectOnly(nTitle)
			d.refreshAll()
			d.applyProperty("text", "Product List", "str")
			d.applyProperty("color", "#1a237e", "color")
			d.refreshAll()
		case 8
			tutShot("5-title")
		case 9
			# step 5 : the captions in the Column Header band
			nHeader = d.oTpl.findBand(C_BAND_COLUMNHEADER, 0)
			d.nBand = nHeader
			d.clearSelection()
			aCaps = [ [ "Product", 0, 75 ], [ "Category", 77, 45 ], [ "Price", 124, 28 ], [ "Qty", 154, nContent - 154 ] ]
			for aCap in aCaps {
				d.insertTextElement(aCap[1])
				tutSetX(aCap[2], aCap[3])
				d.applyProperty("bold", 1, "bool")
				d.applyProperty("fill", "#e3eaf2", "color")
				d.applyProperty("border", "B", "combo-edit")
				if aCap[1] = "Price" or aCap[1] = "Qty" { d.applyProperty("align", "right", "combo") }
			}
			d.clearSelection()
			d.refreshAll()
		case 10
			tutShot("6-captions")
		case 11
			# step 6 : the fields in the Detail band
			nDetail = d.oTpl.findBand(C_BAND_DETAIL, 0)
			d.nBand = nDetail
			d.clearSelection()
			d.refreshAll()
		case 12
			tutShot("7-detail-band")
		case 13
			aCols = [ [ "name", 0, 75 ], [ "category", 77, 45 ], [ "price", 124, 28 ], [ "qty", 154, nContent - 154 ] ]
			for aCol in aCols {
				tutPickField(aCol[1])
				tutSetX(aCol[2], aCol[3])
			}
			d.clearSelection()
			d.refreshAll()
		case 14
			tutShot("8-fields")
		case 15
			# step 7 : align and format the price (the Price element is the 3rd of the Detail band)
			nDetail = d.oTpl.findBand(C_BAND_DETAIL, 0)
			aIDs = d.oTpl.elementIDs(nDetail)
			d.selectOnly(aIDs[3])
			d.refreshAll()
			d.applyProperty("align", "right", "combo")
			d.applyProperty("format", "#,##0.00", "str")
			d.selectOnly(aIDs[4])
			d.applyProperty("align", "right", "combo")
			d.selectOnly(aIDs[3])
			d.refreshAll()
		case 16
			tutShot("9-format")
		case 17
			# step 8 : save, load the sample data, preview
			d.clearSelection()
			d.refreshAll()
			d.saveToFile($cTutReport)
			d.oTpl.setValue(:sampledata, "products_data.ring")
			d.loadSampleDataFile("products_data.ring", true)
			d.saveToFile($cTutReport)
			d.refreshFields()
			d.showStatus("Sample data loaded : products_data.ring")
		case 18
			tutShot("10-saved")
			d.previewAction()
		case 19
			tutGrab($oRptPreviewWin.oWin, "11-preview")
			$oRptPreviewWin.oWin.close()
		case 20
			oTutTimer2 = new qTimer(NULL) {
				setInterval(600)
				setSingleShot(true)
				setTimeoutEvent("tutViewStep()")
				start()
			}
			d.sampleDataDialog()
		case 21
			tutCompress()
			d.oWin.close()
			bye
	}
