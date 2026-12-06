# Opens every designer dialog and closes it automatically (catches missing Qt methods).
# Run from this folder :  ring test_dialogs.ring
load "guilib.ring"
load "reportlib.ring"
load "../designer/dutils.ring"
load "../designer/dschema.ring"
load "../designer/dstate.ring"
load "../designer/dcanvas.ring"
load "../designer/dprops.ring"
load "../designer/dactions.ring"
load "../designer/ddialogs.ring"
load "../designer/dwindow.ring"

$nViewRows = -1
$cViewText = ""
$cViewInfo = ""
$cViewCell = ""
nFail = 0

new qApp {
	openWindow(:ReportDesignerController)
	oStart = new qTimer(NULL) { setInterval(600) setTimeoutEvent("runDialogs()") start() }
	oCloser = new qTimer(NULL) { setInterval(350) setTimeoutEvent("closeDialog()") start() }
	exec()
}

func closeDialog
	if $oRptDesigner != NULL and not isstring($oRptDesigner.oDlgTable3) and $nViewRows = -1 and $oRptDesigner.oDlgTable3.rowCount() > 0 {
		# the sample data window is open : keep what it shows
		$nViewRows = $oRptDesigner.oDlgTable3.rowCount()
		$cViewText = $oRptDesigner.oDlgText.toPlainText()
		$cViewInfo = $oRptDesigner.oDlgInfo.text()
		$cViewCell = $oRptDesigner.oDlgTable3.item(0, 0).text()
	}
	if $oRptDesigner != NULL and $oRptDesigner.oDlg != NULL {
		$oRptDesigner.oDlg.accept()
	}

func runDialogs
	oStart.stop()
	d = $oRptDesigner
	d.openReportFile("../../../samples/UsingReportLib/employees.rrpt")
	see "groups dialog..." + nl
	d.groupsDialog()
	see "data dialog..." + nl
	d.dataDialog()
	see "quick report dialog..." + nl
	d.quickReportDialog()
	see "memo dialog..." + nl
	aRes = d.memoDialog("Text", "Hello {name}")
	see "list dialog..." + nl
	aRes = d.listChoiceDialog("Pick", "Choose", [ "a", "b" ])
	see "sample data window (generated rows)..." + nl
	d.sampleDataDialog()
	check("sample data window : generated rows are labelled", $nViewRows = 40 and substr($cViewInfo, "generated") > 0)
	$nViewRows = -1
	d.oTpl.lModified = false
	d.newReport()
	d.aSampleDS = []
	d.oTpl.setValue(:dataset, "products")
	d.oTpl.setDataSetSchema("products", [ "name", "category", "price", "qty" ])
	d.loadSampleDataFile("../../../docs/examples/products_data.ring", true)
	see "sample data window (loaded rows)..." + nl
	d.sampleDataDialog()
	check("sample data window : loaded rows", $nViewRows = 12 and $cViewCell = "Espresso Machine" and substr($cViewInfo, "generated") = 0)
	check("sample data window : Ring list text", substr($cViewText, "aSampleData = [") > 0 and substr($cViewText, ":products = [") > 0 and substr($cViewText, "Espresso Machine") > 0)
	see "DONE" + nl
	see "Failures: " + nFail + nl
	d.oTpl.lModified = false
	d.oWin.close()

func check cName, lOK
	if lOK { see "PASS  " + cName + nl else see "FAIL  " + cName + nl nFail++ }
