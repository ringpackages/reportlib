# A report file (made in the designer) used from Ring code
load "guilib.ring"
load "../../reportlib/reportlib.ring"

aProducts = [
	[ "Laptop 14", "Computers", 12, 1150 ],     [ "Desktop Tower", "Computers", 25, 720 ],
	[ "Monitor 27", "Displays", 40, 290 ],      [ "Monitor 32", "Displays", 18, 410 ],
	[ "Mechanical Keyboard", "Accessories", 85, 95 ], [ "Wireless Mouse", "Accessories", 120, 28 ],
	[ "USB-C Dock", "Accessories", 33, 140 ],   [ "Router AX", "Network", 47, 130 ],
	[ "Switch 24 ports", "Network", 15, 260 ],  [ "Webcam HD", "Accessories", 64, 55 ]
]

new qApp {
	oReport = new Report("code_report.rrpt")           # the report file, saved by the designer
	oReport.setData("products", aProducts, [ "name", "category", "qty", "price" ])
	oReport.preview()
	exec()
}
