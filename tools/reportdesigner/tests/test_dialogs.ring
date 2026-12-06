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

new qApp {
	openWindow(:ReportDesignerController)
	oStart = new qTimer(NULL) { setInterval(600) setTimeoutEvent("runDialogs()") start() }
	oCloser = new qTimer(NULL) { setInterval(350) setTimeoutEvent("closeDialog()") start() }
	exec()
}

func closeDialog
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
	see "DONE" + nl
	d.oTpl.lModified = false
	d.oWin.close()
