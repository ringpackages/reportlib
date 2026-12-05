# Sample app : master/detail report fed by a list of hash tables
# (each order contains a nested list of items)
# Run from this folder :  ring orders_report.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"
load "sampledata.ring"

new qApp {
	oReport = new Report("orders.rrpt")
	oReport.setData("orders", sampleOrders(), [])
	oReport.setParam("company", "Ring Systems")
	if len(sysargv) >= 3 and sysargv[3] = "--pdf" {
		oReport.exportPDF("orders.pdf")
		see "orders.pdf created" + nl
	else
		oReport.preview()
		exec()
	}
}
