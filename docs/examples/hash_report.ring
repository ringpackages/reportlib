# The same kind of data as a list of hash tables, exported as CSV with a semicolon
load "guilib.ring"
load "../../reportlib/reportlib.ring"

aRows = [
	[ [:name, "Ali"],  [:department, "Sales"],   [:age, 31], [:salary, 4100], [:city, "Cairo"] ],
	[ [:name, "Mona"], [:department, "Support"], [:age, 28], [:salary, 3900], [:city, "Cairo"] ],
	[ [:name, "Omar"], [:department, "Sales"],   [:age, 45], [:salary, 5200], [:city, "Giza"] ]
]

new qApp {
	oReport = new Report("../../samples/employees.rrpt")
	oReport.setData("employees", aRows, [])		# columns are only needed for 2D lists
	oReport.setOption("csvseparator", ";")
	oReport.exportCSV("hash_report.csv")
	for cLine in str2list(substr(read("hash_report.csv"), char(13), "")) { ? cLine }
	remove("hash_report.csv")
}
