# Opens the preview window of a sample report and saves a screenshot
load "guilib.ring"
load "reportlib.ring"
load "../../../samples/UsingReportLib/sampledata.ring"

new qApp {
	oReport = new Report("../../../samples/UsingReportLib/orders.rrpt")
	oReport.setData("orders", sampleOrders(), [])
	oReport.setParam("company", "Ring Systems")
	oReport.preview()
	oTimer = new qTimer(NULL) {
		setInterval(2500)
		setTimeoutEvent("shot()")
		start()
	}
	exec()
}

func shot
	oW = $oRptPreviewWin.oWin
	oRect = new qRect() { setRect(0, 0, oW.width(), oW.height()) }
	oW.grab(oRect).save("shot_preview.png", "PNG", 100)
	oW.close()
