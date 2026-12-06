# Sub-report sample : every order prints its own list of items with a total
# Run from this folder :  ring subreport_report.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("orders_sub.rrpt")
	oReport.setData("orders", sampleOrders(), [])
	oReport.setParam("currency", "EUR")
	oReport.preview()
	exec()
}
